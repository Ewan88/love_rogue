-- Action Handler
local settings = require("src.settings")
local Combat = require("src.systems.combat")

local ActionHandler = {}
ActionHandler.__index = ActionHandler

function ActionHandler.new(game)
    local self = setmetatable({}, ActionHandler)
    self.game = game
    return self
end

function ActionHandler:movePlayer(dx, dy)
    local newX = self.game.player.x + dx
    local newY = self.game.player.y + dy
    
    local enemy = self.game.entityManager:isEnemyAt(newX, newY)
    if enemy then
        self:attackEnemy(enemy)
        self.game.turnManager:executeEnemyTurns(function()
            self.game:onPlayerDeath()
        end)
    elseif self.game.dungeon:isWalkable(newX, newY) then
        self.game.player.x = newX
        self.game.player.y = newY
        self.game.fov:compute(self.game.player.x, self.game.player.y, settings.FOV_RADIUS, self.game.dungeon)
        self.game.turnManager:executeEnemyTurns(function()
            self.game:onPlayerDeath()
        end)
    end
end

function ActionHandler:moveToTarget(targetX, targetY)
    local dx = targetX - self.game.player.x
    local dy = targetY - self.game.player.y
    local distance = math.sqrt(dx * dx + dy * dy)
    
    if distance > 1.5 then
        self.game.messageSystem:add("Target is too far away.")
        return
    end
    
    local enemy = self.game.entityManager:isEnemyAt(targetX, targetY)
    if enemy then
        self:attackEnemy(enemy)
        self.game.turnManager:executeEnemyTurns(function()
            self.game:onPlayerDeath()
        end)
    elseif self.game.dungeon:isWalkable(targetX, targetY) then
        self.game.player.x = targetX
        self.game.player.y = targetY
        self.game.fov:compute(self.game.player.x, self.game.player.y, settings.FOV_RADIUS, self.game.dungeon)
        self.game.turnManager:executeEnemyTurns(function()
            self.game:onPlayerDeath()
        end)
    else
        self.game.messageSystem:add("You cannot move there.")
    end
end

function ActionHandler:attackEnemy(enemy)
    local damage, killed = Combat.playerAttackEnemy(self.game.player, enemy)
    self.game.messageSystem:add("You hit " .. enemy.name .. " for " .. damage .. " damage!")
    
    if killed then
        self.game.messageSystem:add("You killed " .. enemy.name .. "!")
        
        -- Award XP
        local xpGained = enemy.xpReward
        self.game.messageSystem:add("You gain " .. xpGained .. " XP!")
        self.game:gainXP(xpGained)
        
        self.game.entityManager:removeEnemy(enemy)
        
        if self.game.entityManager:getCount() == 0 then
            self.game.messageSystem:add("Floor cleared! Find the stairs to descend.")
        end
    end
end

function ActionHandler:wait()
    if settings.HEAL_ON_WAIT and self.game.player.hp < self.game.player.maxHp then
        self.game.player.hp = math.min(self.game.player.hp + settings.HEAL_AMOUNT, self.game.player.maxHp)
        self.game.messageSystem:add("You rest and recover " .. settings.HEAL_AMOUNT .. " HP.")
    end
    
    self.game.turnManager:executeEnemyTurns(function()
        self.game:onPlayerDeath()
    end)
end

function ActionHandler:fullHeal()
    if self.game.player.hp < self.game.player.maxHp then
        self.game.messageSystem:add("You begin resting...")
        self.game.autoAction:startAutoRest()
    else
        self.game.messageSystem:add("You are already at full health.")
    end
end

function ActionHandler:autoMoveToTarget(targetX, targetY)
    local Pathfinding = require("src.systems.pathfinding")
    local path = Pathfinding.findPath(
        self.game.player.x, self.game.player.y,
        targetX, targetY,
        self.game.dungeon,
        self.game.entityManager
    )
    
    if not path then
        self.game.messageSystem:add("No path to that location.")
        return false
    end
    
    if #path == 0 then
        self.game.messageSystem:add("You are already there.")
        return false
    end
    
    return self.game.autoAction:startAutoMove(path)
end

return ActionHandler
