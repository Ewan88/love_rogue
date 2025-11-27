-- Turn Manager
local AI = require("src.systems.ai")
local Combat = require("src.systems.combat")

local TurnManager = {}
TurnManager.__index = TurnManager

function TurnManager.new(player, entityManager, dungeon, messageSystem)
    local self = setmetatable({}, TurnManager)
    self.player = player
    self.entityManager = entityManager
    self.dungeon = dungeon
    self.messageSystem = messageSystem
    return self
end

function TurnManager:executeEnemyTurns(onPlayerDeath)
    local enemies = self.entityManager:getEnemies()
    
    for _, enemy in ipairs(enemies) do
        local action = AI.updateEnemy(enemy, self.player, self.dungeon, enemies)
        
        if action.type == "attack" then
            local damage, killed = Combat.enemyAttackPlayer(enemy, self.player)
            self.messageSystem:add(enemy.name .. " hits you for " .. damage .. " damage!")
            
            if killed and onPlayerDeath then
                onPlayerDeath()
            end
        end
    end
end

return TurnManager
