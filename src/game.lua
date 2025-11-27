-- Game State Management
local constants = require("src.constants")
local settings = require("src.settings")
local Player = require("src.entities.player")
local Dungeon = require("src.world.dungeon")
local Message = require("src.systems.message")
local FOV = require("src.systems.fov")
local Input = require("src.systems.input")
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
    self.turnManager = nil
    self.actionHandler = nil
    self.gameOver = false
    self.victory = false
    
    math.randomseed(os.time())
    self:reset()
    
    return self
end

function Game:reset()
    -- Generate new dungeon
    self.dungeon = Dungeon.new()
    
    -- Initialize FOV
    self.fov = FOV.new(constants.DUNGEON_WIDTH, constants.DUNGEON_HEIGHT)
    
    -- Place player in first room
    local firstRoom = self.dungeon:getFirstRoom()
    local playerX = math.floor(firstRoom.x + firstRoom.w / 2)
    local playerY = math.floor(firstRoom.y + firstRoom.h / 2)
    self.player = Player.new(playerX, playerY)
    
    -- Spawn enemies
    self.entityManager:spawnEnemies(self.dungeon, playerX, playerY)
    
    -- Initialize managers
    self.turnManager = TurnManager.new(self.player, self.entityManager, self.dungeon, self.messageSystem)
    self.actionHandler = ActionHandler.new(self)
    
    -- Reset state
    self.gameOver = false
    self.victory = false
    self.messageSystem:clear()
    self.messageSystem:add("Welcome to the dungeon! Defeat all enemies to win.")
    
    -- Compute initial FOV
    self.fov:compute(self.player.x, self.player.y, settings.FOV_RADIUS, self.dungeon)
end

function Game:onPlayerDeath()
    self.gameOver = true
    self.messageSystem:add("You died! Press R to restart.")
end

function Game:onVictory()
    self.victory = true
    self.messageSystem:add("Victory! You defeated all enemies!")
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
