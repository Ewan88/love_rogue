-- Floor Transition Handler
local settings = require("src.settings")
local FOV = require("src.systems.fov")
local TurnManager = require("src.managers.turn_manager")

local FloorTransition = {}

function FloorTransition.descendStairs(game)
    if not game.dungeon.stairsDown then
        game.messageSystem:add("There are no stairs down here.")
        return false
    end
    
    if game.player.x ~= game.dungeon.stairsDown.x or game.player.y ~= game.dungeon.stairsDown.y then
        game.messageSystem:add("You need to stand on the stairs.")
        return false
    end
    
    -- Find enemies that will follow player through stairs
    local followingEnemies = FloorTransition.getNearbyEnemies(game.entityManager:getEnemies(), game.dungeon.stairsDown, 5)
    
    -- Save current floor state (without following enemies)
    local remainingEnemies = FloorTransition.excludeEnemies(game.entityManager:getEnemies(), followingEnemies)
    game.floorSystem:saveFloorEnemies(remainingEnemies)
    game.floorSystem:saveFOVState(game.fov)
    
    if not game.floorSystem:goDown() then
        return false
    end
    
    if #followingEnemies > 0 then
        game.messageSystem:add("You descend to floor " .. game.floorSystem:getFloorNumber() .. ". Enemies follow!")
    else
        game.messageSystem:add("You descend to floor " .. game.floorSystem:getFloorNumber() .. ".")
    end
    
    -- Setup new floor
    FloorTransition.setupFloor(game, true, followingEnemies)
    return true
end

function FloorTransition.ascendStairs(game)
    if not game.dungeon.stairsUp then
        game.messageSystem:add("There are no stairs up here.")
        return false
    end
    
    if game.player.x ~= game.dungeon.stairsUp.x or game.player.y ~= game.dungeon.stairsUp.y then
        game.messageSystem:add("You need to stand on the stairs.")
        return false
    end
    
    -- Find enemies that will follow player through stairs
    local followingEnemies = FloorTransition.getNearbyEnemies(game.entityManager:getEnemies(), game.dungeon.stairsUp, 5)
    
    -- Save current floor state (without following enemies)
    local remainingEnemies = FloorTransition.excludeEnemies(game.entityManager:getEnemies(), followingEnemies)
    game.floorSystem:saveFloorEnemies(remainingEnemies)
    game.floorSystem:saveFOVState(game.fov)
    
    if not game.floorSystem:goUp() then
        return false
    end
    
    if #followingEnemies > 0 then
        game.messageSystem:add("You ascend to floor " .. game.floorSystem:getFloorNumber() .. ". Enemies follow!")
    else
        game.messageSystem:add("You ascend to floor " .. game.floorSystem:getFloorNumber() .. ".")
    end
    
    -- Setup new floor
    FloorTransition.setupFloor(game, false, followingEnemies)
    return true
end

function FloorTransition.setupFloor(game, descending, followingEnemies)
    followingEnemies = followingEnemies or {}
    
    -- Reset FOV for new floor
    game.fov = FOV.new(require("src.constants").DUNGEON_WIDTH, require("src.constants").DUNGEON_HEIGHT)
    
    -- Get new dungeon
    game.dungeon = game.floorSystem:getCurrentDungeon()
    
    -- Set player position based on direction
    local stairLocation
    if descending then
        if game.dungeon.stairsUp then
            game.player.x = game.dungeon.stairsUp.x
            game.player.y = game.dungeon.stairsUp.y
            stairLocation = game.dungeon.stairsUp
        else
            local firstRoom = game.dungeon:getFirstRoom()
            game.player.x = math.floor(firstRoom.x + firstRoom.w / 2)
            game.player.y = math.floor(firstRoom.y + firstRoom.h / 2)
        end
    else
        if game.dungeon.stairsDown then
            game.player.x = game.dungeon.stairsDown.x
            game.player.y = game.dungeon.stairsDown.y
            stairLocation = game.dungeon.stairsDown
        else
            local firstRoom = game.dungeon:getFirstRoom()
            game.player.x = math.floor(firstRoom.x + firstRoom.w / 2)
            game.player.y = math.floor(firstRoom.y + firstRoom.h / 2)
        end
    end
    
    -- Load floor (will use player position for enemy spawning)
    game:loadFloor()
    
    -- Place following enemies near the stairs on the new floor
    if #followingEnemies > 0 and stairLocation then
        FloorTransition.placeFollowingEnemies(game, followingEnemies, stairLocation)
    end
    
    -- Restore FOV exploration state for this floor
    game.floorSystem:restoreFOVState(game.fov)
    
    -- Compute FOV after player position is set
    game.fov:compute(game.player.x, game.player.y, settings.FOV_RADIUS, game.dungeon)
    game.turnManager = TurnManager.new(game.player, game.entityManager, game.dungeon, game.messageSystem)
end

-- Helper function to find enemies near a position
function FloorTransition.getNearbyEnemies(enemies, position, range)
    local nearby = {}
    for _, enemy in ipairs(enemies) do
        local distance = math.abs(enemy.x - position.x) + math.abs(enemy.y - position.y)
        if distance <= range then
            table.insert(nearby, FloorTransition.copyEnemy(enemy))
        end
    end
    return nearby
end

-- Helper function to exclude specific enemies from a list
function FloorTransition.excludeEnemies(allEnemies, enemiesToExclude)
    local remaining = {}
    local excludePositions = {}
    
    -- Build set of positions to exclude
    for _, enemy in ipairs(enemiesToExclude) do
        local key = enemy.x .. "," .. enemy.y
        excludePositions[key] = true
    end
    
    -- Filter out excluded enemies
    for _, enemy in ipairs(allEnemies) do
        local key = enemy.x .. "," .. enemy.y
        if not excludePositions[key] then
            table.insert(remaining, enemy)
        end
    end
    
    return remaining
end

-- Helper function to deep copy an enemy
function FloorTransition.copyEnemy(enemy)
    local copy = {}
    for k, v in pairs(enemy) do
        if type(v) == "table" then
            copy[k] = {}
            for k2, v2 in pairs(v) do
                copy[k][k2] = v2
            end
        else
            copy[k] = v
        end
    end
    return copy
end

-- Helper function to place following enemies near stairs on new floor
function FloorTransition.placeFollowingEnemies(game, enemies, stairLocation)
    local Enemy = require("src.entities.enemy")
    
    -- Find valid positions near the stairs
    local positions = FloorTransition.findNearbyPositions(game.dungeon, stairLocation, #enemies)
    
    for i, enemyData in ipairs(enemies) do
        if positions[i] then
            -- Create enemy template matching the original
            local template = {
                name = enemyData.name,
                char = enemyData.char,
                hp = enemyData.hp,
                attack = enemyData.attack,
                color = enemyData.color,
                xpReward = enemyData.xpReward
            }
            
            -- Create new enemy at position
            local enemy = Enemy.new(positions[i].x, positions[i].y, template)
            
            -- Restore memory state
            if enemyData.memory then
                enemy.memory = enemyData.memory
            end
            
            game.entityManager:addEnemy(enemy)
        end
    end
end

-- Helper function to find nearby walkable positions
function FloorTransition.findNearbyPositions(dungeon, center, count)
    local positions = {}
    local radius = 1
    
    while #positions < count and radius <= 5 do
        for dx = -radius, radius do
            for dy = -radius, radius do
                if #positions >= count then break end
                
                local x = center.x + dx
                local y = center.y + dy
                
                -- Check if position is valid and not already used
                if dungeon:isWalkable(x, y) then
                    local alreadyUsed = false
                    for _, pos in ipairs(positions) do
                        if pos.x == x and pos.y == y then
                            alreadyUsed = true
                            break
                        end
                    end
                    
                    if not alreadyUsed and not (x == center.x and y == center.y) then
                        table.insert(positions, {x = x, y = y})
                    end
                end
            end
        end
        radius = radius + 1
    end
    
    return positions
end

return FloorTransition
