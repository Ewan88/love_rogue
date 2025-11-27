-- Auto-action System
-- Handles automated movement and resting with interruption logic

local AutoAction = {}
AutoAction.__index = AutoAction

function AutoAction.new(game)
    local self = setmetatable({}, AutoAction)
    self.game = game
    self.active = false
    self.type = nil  -- "move", "rest"
    self.path = nil
    self.pathIndex = 1
    self.timeSinceLastAction = 0
    self.actionDelay = 0.12  -- 120ms between actions
    self.previousHP = nil
    self.previousVisibleEnemies = {}
    return self
end

function AutoAction:startAutoMove(path)
    if not path or #path == 0 then
        return false
    end
    
    self.active = true
    self.type = "move"
    self.path = path
    self.pathIndex = 1
    self.timeSinceLastAction = 0
    self.previousHP = self.game.player.hp
    self:updateVisibleEnemies()
    return true
end

function AutoAction:startAutoRest()
    if self.game.player.hp >= self.game.player.maxHp then
        return false
    end
    
    self.active = true
    self.type = "rest"
    self.timeSinceLastAction = 0
    self.previousHP = self.game.player.hp
    self:updateVisibleEnemies()
    return true
end

function AutoAction:cancel()
    self.active = false
    self.type = nil
    self.path = nil
    self.pathIndex = 1
end

function AutoAction:isActive()
    return self.active
end

function AutoAction:update(dt)
    if not self.active then
        return
    end
    
    self.timeSinceLastAction = self.timeSinceLastAction + dt
    
    if self.timeSinceLastAction >= self.actionDelay then
        self.timeSinceLastAction = 0
        
        -- Perform the action
        if self.type == "move" then
            self:executeMove()
        elseif self.type == "rest" then
            self:executeRest()
        end
        
        -- Check for interruptions after acting (since enemy turns happen during execution)
        if self.active and self:shouldInterrupt() then
            self:interrupt()
            return
        end
        
        -- Update tracking state for next iteration
        self.previousHP = self.game.player.hp
        self:updateVisibleEnemies()
    end
end

function AutoAction:shouldInterrupt()
    -- Check if player took damage
    if self.game.player.hp < self.previousHP then
        return true
    end
    
    -- Check if new enemy became visible
    local currentEnemies = self:getVisibleEnemies()
    for enemyId, _ in pairs(currentEnemies) do
        if not self.previousVisibleEnemies[enemyId] then
            return true
        end
    end
    
    return false
end

function AutoAction:interrupt()
    local reason = ""
    if self.game.player.hp < self.previousHP then
        reason = "You were attacked!"
    else
        reason = "Enemy spotted!"
    end
    
    if self.type == "move" then
        self.game.messageSystem:add("Auto-move interrupted: " .. reason)
    elseif self.type == "rest" then
        self.game.messageSystem:add("Resting interrupted: " .. reason)
    end
    
    self:cancel()
end

function AutoAction:executeMove()
    if not self.path or self.pathIndex > #self.path then
        self:cancel()
        return
    end
    
    local nextPos = self.path[self.pathIndex]
    local dx = nextPos.x - self.game.player.x
    local dy = nextPos.y - self.game.player.y
    
    -- Check if path is still valid
    local enemy = self.game.entityManager:isEnemyAt(nextPos.x, nextPos.y)
    if enemy then
        -- Attack enemy and stop auto-move
        self.game.actionHandler:attackEnemy(enemy)
        self.game.turnManager:executeEnemyTurns(function()
            self.game:onPlayerDeath()
        end)
        self:cancel()
        return
    elseif not self.game.dungeon:isWalkable(nextPos.x, nextPos.y) then
        -- Path blocked, cancel
        self.game.messageSystem:add("Path blocked!")
        self:cancel()
        return
    end
    
    -- Move to next position
    self.game.player.x = nextPos.x
    self.game.player.y = nextPos.y
    self.game.fov:compute(self.game.player.x, self.game.player.y, require("src.settings").FOV_RADIUS, self.game.dungeon)
    
    self.pathIndex = self.pathIndex + 1
    
    -- Execute enemy turns
    self.game.turnManager:executeEnemyTurns(function()
        self.game:onPlayerDeath()
    end)
    
    -- Check if reached destination
    if self.pathIndex > #self.path then
        self:cancel()
    end
end

function AutoAction:executeRest()
    if self.game.player.hp >= self.game.player.maxHp then
        self.game.messageSystem:add("Fully rested!")
        self:cancel()
        return
    end
    
    local settings = require("src.settings")
    if settings.HEAL_ON_WAIT then
        self.game.player.hp = math.min(self.game.player.hp + settings.HEAL_AMOUNT, self.game.player.maxHp)
    end
    
    self.game.turnManager:executeEnemyTurns(function()
        self.game:onPlayerDeath()
    end)
    
    if self.game.gameOver then
        self:cancel()
    end
end

function AutoAction:updateVisibleEnemies()
    self.previousVisibleEnemies = self:getVisibleEnemies()
end

function AutoAction:getVisibleEnemies()
    local visible = {}
    for _, enemy in ipairs(self.game.entityManager:getEnemies()) do
        if self.game.fov:isVisible(enemy.x, enemy.y) then
            local id = enemy.x .. "," .. enemy.y
            visible[id] = true
        end
    end
    return visible
end

return AutoAction
