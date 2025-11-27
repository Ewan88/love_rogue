-- Floor/Level System
local constants = require("src.constants")
local Dungeon = require("src.world.dungeon")

local FloorSystem = {}
FloorSystem.__index = FloorSystem

function FloorSystem.new()
    local self = setmetatable({}, FloorSystem)
    self.currentFloor = 1
    self.maxFloorReached = 1
    self.dungeons = {}
    self.floorEnemies = {}  -- Store enemies per floor
    self.floorFOV = {}  -- Store FOV exploration state per floor
    return self
end

function FloorSystem:generateFloor(floorNumber)
    local dungeon = Dungeon.new()
    
    -- Place stairs
    local rooms = dungeon.rooms
    
    -- Stairs down in the last room (if not max floor)
    if floorNumber < 10 then
        local lastRoom = rooms[#rooms]
        dungeon.stairsDown = {
            x = math.floor(lastRoom.x + lastRoom.w / 2),
            y = math.floor(lastRoom.y + lastRoom.h / 2)
        }
    end
    
    -- Stairs up in a random room (if not floor 1)
    if floorNumber > 1 then
        local upRoom = rooms[math.random(2, math.max(2, #rooms - 1))]
        dungeon.stairsUp = {
            x = math.floor(upRoom.x + upRoom.w / 2),
            y = math.floor(upRoom.y + upRoom.h / 2)
        }
    end
    
    self.dungeons[floorNumber] = dungeon
    return dungeon
end

function FloorSystem:getCurrentDungeon()
    if not self.dungeons[self.currentFloor] then
        self.dungeons[self.currentFloor] = self:generateFloor(self.currentFloor)
    end
    return self.dungeons[self.currentFloor]
end

function FloorSystem:goDown()
    if self.currentFloor < 10 then
        self.currentFloor = self.currentFloor + 1
        self.maxFloorReached = math.max(self.maxFloorReached, self.currentFloor)
        
        if not self.dungeons[self.currentFloor] then
            self.dungeons[self.currentFloor] = self:generateFloor(self.currentFloor)
        end
        
        return true
    end
    return false
end

function FloorSystem:goUp()
    if self.currentFloor > 1 then
        self.currentFloor = self.currentFloor - 1
        return true
    end
    return false
end

function FloorSystem:getFloorNumber()
    return self.currentFloor
end

function FloorSystem:getEnemyCountForFloor()
    -- Scale enemy count with floor
    return constants.NUM_ENEMIES + math.floor((self.currentFloor - 1) * 2)
end

function FloorSystem:getEnemyTypesForFloor()
    -- Different enemy types appear on different floors
    local availableTypes = {}
    
    -- Floor 1-2: Rats only
    if self.currentFloor <= 2 then
        table.insert(availableTypes, constants.ENEMY_TYPES[1])  -- Rat
    -- Floor 3-4: Rats and Goblins
    elseif self.currentFloor <= 4 then
        table.insert(availableTypes, constants.ENEMY_TYPES[1])  -- Rat
        table.insert(availableTypes, constants.ENEMY_TYPES[2])  -- Goblin
    -- Floor 5-7: Goblins and Orcs
    elseif self.currentFloor <= 7 then
        table.insert(availableTypes, constants.ENEMY_TYPES[2])  -- Goblin
        table.insert(availableTypes, constants.ENEMY_TYPES[3])  -- Orc
    -- Floor 8+: All types
    else
        for _, enemyType in ipairs(constants.ENEMY_TYPES) do
            table.insert(availableTypes, enemyType)
        end
    end
    
    return availableTypes
end

function FloorSystem:reset()
    self.currentFloor = 1
    self.maxFloorReached = 1
    self.dungeons = {}
    self.floorEnemies = {}
    self.floorFOV = {}
end

function FloorSystem:saveFloorEnemies(enemies)
    -- Deep copy enemies for this floor
    self.floorEnemies[self.currentFloor] = {}
    for _, enemy in ipairs(enemies) do
        table.insert(self.floorEnemies[self.currentFloor], {
            x = enemy.x,
            y = enemy.y,
            hp = enemy.hp,
            maxHp = enemy.maxHp,
            attack = enemy.attack,
            char = enemy.char,
            name = enemy.name,
            color = enemy.color,
            xpReward = enemy.xpReward,
            memory = enemy.memory  -- Preserve AI memory
        })
    end
end

function FloorSystem:hasStoredEnemies()
    return self.floorEnemies[self.currentFloor] ~= nil
end

function FloorSystem:getStoredEnemies()
    return self.floorEnemies[self.currentFloor]
end

function FloorSystem:saveFOVState(fov)
    -- Deep copy the explored tiles
    self.floorFOV[self.currentFloor] = {}
    for y = 1, fov.height do
        self.floorFOV[self.currentFloor][y] = {}
        for x = 1, fov.width do
            self.floorFOV[self.currentFloor][y][x] = fov.explored[y][x]
        end
    end
end

function FloorSystem:restoreFOVState(fov)
    if self.floorFOV[self.currentFloor] then
        for y = 1, fov.height do
            for x = 1, fov.width do
                fov.explored[y][x] = self.floorFOV[self.currentFloor][y][x]
            end
        end
    end
end

return FloorSystem
