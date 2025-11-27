-- Game State Management
local constants = require("src.constants")
local settings = require("src.settings")
local Player = require("src.entities.player")
local Dungeon = require("src.world.dungeon")
local Message = require("src.systems.message")
local FOV = require("src.systems.fov")
local Input = require("src.systems.input")
local XPSystem = require("src.systems.xp_system")
local FloorSystem = require("src.systems.floor_system")
local EntityManager = require("src.managers.entity_manager")
local TurnManager = require("src.managers.turn_manager")
local ActionHandler = require("src.managers.action_handler")

local Game = {}
Game.__index = Game

function Game.new()
    local self = setmetatable({}, Game)
    self.player = nil
    self.dungeon = nil
    self.entityManager = EntityManager.new()
    self.messageSystem = Message.new(5)
    self.fov = nil
    self.input = Input.new()
    self.xpSystem = nil
    self.floorSystem = FloorSystem.new()
    self.turnManager = nil
    self.actionHandler = nil
    self.gameOver = false
    self.victory = false
    
    math.randomseed(os.time())
    self:reset()
    
    return self
end

function Game:reset()
    -- Reset floor system
    self.floorSystem:reset()
    
    -- Initialize FOV
    self.fov = FOV.new(constants.DUNGEON_WIDTH, constants.DUNGEON_HEIGHT)
    
    -- Create player
    self.player = Player.new(0, 0)
    self.xpSystem = XPSystem.new(self.player)
    
    -- Load first floor
    self:loadFloor()
    
    -- Place player in first room on floor 1
    local firstRoom = self.dungeon:getFirstRoom()
    self.player.x = math.floor(firstRoom.x + firstRoom.w / 2)
    self.player.y = math.floor(firstRoom.y + firstRoom.h / 2)
    
    -- Initialize managers
    self.turnManager = TurnManager.new(self.player, self.entityManager, self.dungeon, self.messageSystem)
    self.actionHandler = ActionHandler.new(self)
    
    -- Reset state
    self.gameOver = false
    self.victory = false
    self.messageSystem:clear()
    self.messageSystem:add("Welcome to the dungeon! Descend and become stronger.")
    
    -- Compute initial FOV
    self.fov:compute(self.player.x, self.player.y, settings.FOV_RADIUS, self.dungeon)
end

function Game:loadFloor()
    -- Get dungeon for current floor
    self.dungeon = self.floorSystem:getCurrentDungeon()
    
    -- Check if we have stored enemies for this floor
    if self.floorSystem:hasStoredEnemies() then
        -- Restore enemies from saved state
        local Enemy = require("src.entities.enemy")
        local storedEnemies = self.floorSystem:getStoredEnemies()
        self.entityManager:clear()
        
        for _, enemyData in ipairs(storedEnemies) do
            local enemy = setmetatable(enemyData, {__index = Enemy})
            table.insert(self.entityManager:getEnemies(), enemy)
        end
    else
        -- First time on this floor - spawn new enemies
        local enemyCount = self.floorSystem:getEnemyCountForFloor()
        local enemyTypes = self.floorSystem:getEnemyTypesForFloor()
        self.entityManager:spawnEnemies(self.dungeon, self.player.x, self.player.y, enemyCount, enemyTypes)
    end
    
    -- Update FOV
    if self.fov then
        self.fov:compute(self.player.x, self.player.y, settings.FOV_RADIUS, self.dungeon)
    end
end

function Game:onPlayerDeath()
    self.gameOver = true
    self.messageSystem:add("You died! Press R to restart.")
end

function Game:onVictory()
    self.victory = true
    self.messageSystem:add("Victory! You defeated all enemies!")
end

function Game:descendStairs()
    if not self.dungeon.stairsDown then
        self.messageSystem:add("There are no stairs down here.")
        return
    end
    
    if self.player.x == self.dungeon.stairsDown.x and self.player.y == self.dungeon.stairsDown.y then
        -- Save current floor state
        self.floorSystem:saveFloorEnemies(self.entityManager:getEnemies())
        
        if self.floorSystem:goDown() then
            self.messageSystem:add("You descend to floor " .. self.floorSystem:getFloorNumber() .. ".")
            
            -- Reset FOV for new floor
            self.fov = FOV.new(constants.DUNGEON_WIDTH, constants.DUNGEON_HEIGHT)
            
            self:loadFloor()
            
            -- Spawn at stairs up on the new floor
            if self.dungeon.stairsUp then
                self.player.x = self.dungeon.stairsUp.x
                self.player.y = self.dungeon.stairsUp.y
            else
                local firstRoom = self.dungeon:getFirstRoom()
                self.player.x = math.floor(firstRoom.x + firstRoom.w / 2)
                self.player.y = math.floor(firstRoom.y + firstRoom.h / 2)
            end
            
            self.fov:compute(self.player.x, self.player.y, settings.FOV_RADIUS, self.dungeon)
            self.turnManager = TurnManager.new(self.player, self.entityManager, self.dungeon, self.messageSystem)
        end
    else
        self.messageSystem:add("You need to stand on the stairs.")
    end
end

function Game:ascendStairs()
    if not self.dungeon.stairsUp then
        self.messageSystem:add("There are no stairs up here.")
        return
    end
    
    if self.player.x == self.dungeon.stairsUp.x and self.player.y == self.dungeon.stairsUp.y then
        -- Save current floor state
        self.floorSystem:saveFloorEnemies(self.entityManager:getEnemies())
        
        if self.floorSystem:goUp() then
            self.messageSystem:add("You ascend to floor " .. self.floorSystem:getFloorNumber() .. ".")
            
            -- Reset FOV for new floor
            self.fov = FOV.new(constants.DUNGEON_WIDTH, constants.DUNGEON_HEIGHT)
            
            self:loadFloor()
            
            -- Spawn at stairs down on the previous floor
            if self.dungeon.stairsDown then
                self.player.x = self.dungeon.stairsDown.x
                self.player.y = self.dungeon.stairsDown.y
            else
                local firstRoom = self.dungeon:getFirstRoom()
                self.player.x = math.floor(firstRoom.x + firstRoom.w / 2)
                self.player.y = math.floor(firstRoom.y + firstRoom.h / 2)
            end
            
            self.fov:compute(self.player.x, self.player.y, settings.FOV_RADIUS, self.dungeon)
            self.turnManager = TurnManager.new(self.player, self.entityManager, self.dungeon, self.messageSystem)
        end
    else
        self.messageSystem:add("You need to stand on the stairs.")
    end
end

function Game:gainXP(amount)
    local leveledUp = self.xpSystem:gainXP(amount)
    if leveledUp then
        self.messageSystem:add("Level up! You are now level " .. self.xpSystem:getLevel() .. "!")
        self.messageSystem:add("HP +5, Attack +1")
    end
end

function Game:handleInput(key)
    if self.gameOver or self.victory then
        if key == "r" then
            self:reset()
            self.messageSystem:add("New game started!")
        end
        return
    end
    
    -- Cancel targeting mode
    if key == "escape" and self.input:isTargeting() then
        self.input:cancelTargeting()
        self.messageSystem:add("Targeting cancelled.")
        return
    end
    
    -- Enter targeting mode for diagonal movement
    if key == "t" or key == "m" then
        self.input:startTargeting()
        self.messageSystem:add("Click a cell to move/attack.")
        return
    end
    
    -- Movement
    if key == "up" or key == "w" then
        self.actionHandler:movePlayer(0, -1)
    elseif key == "down" or key == "s" then
        self.actionHandler:movePlayer(0, 1)
    elseif key == "left" or key == "a" then
        self.actionHandler:movePlayer(-1, 0)
    elseif key == "right" or key == "d" then
        self.actionHandler:movePlayer(1, 0)
    elseif key == "space" then
        self.actionHandler:wait()
    elseif key == settings.FULL_HEAL_KEY then
        self.actionHandler:fullHeal()
    elseif key == ">" or key == "." then
        self:descendStairs()
    elseif key == "<" or key == "," then
        self:ascendStairs()
    end
end

function Game:handleMouseClick()
    if self.input:isTargeting() then
        if self.input:confirmTarget() then
            local targetX, targetY = self.input:getTarget()
            if not self.gameOver and not self.victory then
                self.actionHandler:moveToTarget(targetX, targetY)
            end
            self.input:clearTarget()
        end
    end
end

-- Expose entities for rendering
function Game:getEnemies()
    return self.entityManager:getEnemies()
end

return Game
