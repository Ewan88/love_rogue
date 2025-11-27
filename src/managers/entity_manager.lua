-- Entity Manager
local constants = require("src.constants")
local Enemy = require("src.entities.enemy")

local EntityManager = {}
EntityManager.__index = EntityManager

function EntityManager.new()
    local self = setmetatable({}, EntityManager)
    self.enemies = {}
    return self
end

function EntityManager:spawnEnemies(dungeon, playerX, playerY, enemyCount, availableTypes)
    self.enemies = {}
    local count = enemyCount or constants.NUM_ENEMIES
    local types = availableTypes or constants.ENEMY_TYPES
    
    for i = 1, count do
        local room = dungeon:getRandomRoom(true)
        local ex = math.random(room.x + 1, room.x + room.w - 2)
        local ey = math.random(room.y + 1, room.y + room.h - 2)
        
        if not self:isEnemyAt(ex, ey) and (ex ~= playerX or ey ~= playerY) then
            local template = types[math.random(1, #types)]
            local enemy = Enemy.new(ex, ey, template)
            table.insert(self.enemies, enemy)
        end
    end
end

function EntityManager:isEnemyAt(x, y)
    for _, enemy in ipairs(self.enemies) do
        if enemy.x == x and enemy.y == y then
            return enemy
        end
    end
    return nil
end

function EntityManager:removeEnemy(enemyToRemove)
    for i, enemy in ipairs(self.enemies) do
        if enemy == enemyToRemove then
            table.remove(self.enemies, i)
            return true
        end
    end
    return false
end

function EntityManager:getEnemies()
    return self.enemies
end

function EntityManager:getCount()
    return #self.enemies
end

function EntityManager:clear()
    self.enemies = {}
end

function EntityManager:addEnemy(enemy)
    table.insert(self.enemies, enemy)
end

return EntityManager
