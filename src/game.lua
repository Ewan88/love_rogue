-- Game State Management
local constants = require("src.constants")
local settings = require("src.settings")
local Player = require("src.entities.player")
local Dungeon = require("src.world.dungeon")
local Message = require("src.systems.message")
local FOV = require("src.systems.fov")
local Input = require("src.systems.input")
local Camera = require("src.systems.camera")
local XPSystem = require("src.systems.xp_system")
local FloorSystem = require("src.systems.floor_system")
local EntityManager = require("src.managers.entity_manager")
local TurnManager = require("src.managers.turn_manager")
local ActionHandler = require("src.managers.action_handler")
local FloorTransition = require("src.managers.floor_transition")
local AutoAction = require("src.systems.auto_action")

local Game = {}
Game.__index = Game

function Game.new()
    local self = setmetatable({}, Game)
    self.player = nil
    self.dungeon = nil
    self.entityManager = EntityManager.new()
    self.messageSystem = Message.new(5)
    self.fov = nil
    self.camera = Camera.new()
    self.input = Input.new()
    self.xpSystem = nil
    self.floorSystem = FloorSystem.new()
    self.turnManager = nil
    self.actionHandler = nil
    self.autoAction = nil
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
    
    -- Create player with temporary position
    self.player = Player.new(0, 0)
    self.xpSystem = XPSystem.new(self.player)
    
    -- Get first floor dungeon
    self.dungeon = self.floorSystem:getCurrentDungeon()
    
    -- Place player in first room on floor 1
    local firstRoom = self.dungeon:getFirstRoom()
    self.player.x = math.floor(firstRoom.x + firstRoom.w / 2)
    self.player.y = math.floor(firstRoom.y + firstRoom.h / 2)
    
    -- Now spawn enemies (player position is set)
    local enemyCount = self.floorSystem:getEnemyCountForFloor()
    local enemyTypes = self.floorSystem:getEnemyTypesForFloor()
    self.entityManager:spawnEnemies(self.dungeon, self.player.x, self.player.y, enemyCount, enemyTypes)
    
    -- Initialize managers
    self.turnManager = TurnManager.new(self.player, self.entityManager, self.dungeon, self.messageSystem)
    self.actionHandler = ActionHandler.new(self)
    self.autoAction = AutoAction.new(self)
    
    -- Reset state
    self.gameOver = false
    self.victory = false
    self.messageSystem:clear()
    self.messageSystem:add("Welcome to the dungeon! Descend and become stronger.")
    
    -- Compute initial FOV (must be last, after player position is set)
    self.fov:compute(self.player.x, self.player.y, settings.FOV_RADIUS, self.dungeon)
    
    -- Center camera on player
    self.camera:centerOnPlayer(self.player.x, self.player.y)
end

function Game:update(dt)
    if self.autoAction then
        self.autoAction:update(dt)
    end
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
        -- Note: player position must be set before calling this
        local enemyCount = self.floorSystem:getEnemyCountForFloor()
        local enemyTypes = self.floorSystem:getEnemyTypesForFloor()
        self.entityManager:spawnEnemies(self.dungeon, self.player.x, self.player.y, enemyCount, enemyTypes)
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
    FloorTransition.descendStairs(self)
end

function Game:ascendStairs()
    FloorTransition.ascendStairs(self)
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
        self.input:startTargeting(self.player.x, self.player.y)
        self.messageSystem:add("Click a cell to move/attack.")
        return
    end
    
    -- Movement
    if key == "up" or key == "w" then
        if self.autoAction:isActive() then self.autoAction:cancel() end
        self.actionHandler:movePlayer(0, -1)
    elseif key == "down" or key == "s" then
        if self.autoAction:isActive() then self.autoAction:cancel() end
        self.actionHandler:movePlayer(0, 1)
    elseif key == "left" or key == "a" then
        if self.autoAction:isActive() then self.autoAction:cancel() end
        self.actionHandler:movePlayer(-1, 0)
    elseif key == "right" or key == "d" then
        if self.autoAction:isActive() then self.autoAction:cancel() end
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
                -- Check if target is adjacent
                local dx = targetX - self.player.x
                local dy = targetY - self.player.y
                local distance = math.sqrt(dx * dx + dy * dy)
                
                if distance <= 1.5 then
                    -- Adjacent move/attack
                    self.actionHandler:moveToTarget(targetX, targetY)
                else
                    -- Auto-move to distant target
                    self.actionHandler:autoMoveToTarget(targetX, targetY)
                end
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
