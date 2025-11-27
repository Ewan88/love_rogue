-- Dungeon Generation
local constants = require("src.constants")

local Dungeon = {}
Dungeon.__index = Dungeon

function Dungeon.new()
    local self = setmetatable({}, Dungeon)
    self.tiles = {}
    self.rooms = {}
    self.stairsDown = nil
    self.stairsUp = nil
    self:generate()
    return self
end

function Dungeon:generate()
    -- Initialize with walls
    for y = 1, constants.DUNGEON_HEIGHT do
        self.tiles[y] = {}
        for x = 1, constants.DUNGEON_WIDTH do
            self.tiles[y][x] = constants.TILE_WALL
        end
    end
    
    self.rooms = {}
    
    -- Generate rooms
    for i = 1, constants.NUM_ROOMS do
        local w = math.random(4, 10)
        local h = math.random(4, 8)
        -- Constrain rooms to be at least 2 tiles away from edges to ensure wall border
        local x = math.random(3, constants.DUNGEON_WIDTH - w - 3)
        local y = math.random(3, constants.DUNGEON_HEIGHT - h - 3)
        
        local newRoom = {x = x, y = y, w = w, h = h}
        local overlaps = false
        
        for _, room in ipairs(self.rooms) do
            if self:roomsOverlap(newRoom, room) then
                overlaps = true
                break
            end
        end
        
        if not overlaps then
            self:createRoom(newRoom)
            
            if #self.rooms > 0 then
                local prevRoom = self.rooms[#self.rooms]
                local prevCenterX = math.floor(prevRoom.x + prevRoom.w / 2)
                local prevCenterY = math.floor(prevRoom.y + prevRoom.h / 2)
                local newCenterX = math.floor(newRoom.x + newRoom.w / 2)
                local newCenterY = math.floor(newRoom.y + newRoom.h / 2)
                
                if math.random(0, 1) == 0 then
                    self:createHorizontalTunnel(prevCenterX, newCenterX, prevCenterY)
                    self:createVerticalTunnel(prevCenterY, newCenterY, newCenterX)
                else
                    self:createVerticalTunnel(prevCenterY, newCenterY, prevCenterX)
                    self:createHorizontalTunnel(prevCenterX, newCenterX, newCenterY)
                end
            end
            
            table.insert(self.rooms, newRoom)
        end
    end
end

function Dungeon:roomsOverlap(room1, room2)
    return room1.x < room2.x + room2.w + 1 and
           room1.x + room1.w + 1 > room2.x and
           room1.y < room2.y + room2.h + 1 and
           room1.y + room1.h + 1 > room2.y
end

function Dungeon:createRoom(room)
    for y = room.y, room.y + room.h do
        for x = room.x, room.x + room.w do
            -- Keep rooms at least 1 tile away from edges
            if y >= 2 and y <= constants.DUNGEON_HEIGHT - 1 and x >= 2 and x <= constants.DUNGEON_WIDTH - 1 then
                self.tiles[y][x] = constants.TILE_FLOOR
            end
        end
    end
end

function Dungeon:createHorizontalTunnel(x1, x2, y)
    for x = math.min(x1, x2), math.max(x1, x2) do
        -- Keep tunnels at least 1 tile away from edges
        if y >= 2 and y <= constants.DUNGEON_HEIGHT - 1 and x >= 2 and x <= constants.DUNGEON_WIDTH - 1 then
            self.tiles[y][x] = constants.TILE_FLOOR
        end
    end
end

function Dungeon:createVerticalTunnel(y1, y2, x)
    for y = math.min(y1, y2), math.max(y1, y2) do
        -- Keep tunnels at least 1 tile away from edges
        if y >= 2 and y <= constants.DUNGEON_HEIGHT - 1 and x >= 2 and x <= constants.DUNGEON_WIDTH - 1 then
            self.tiles[y][x] = constants.TILE_FLOOR
        end
    end
end

function Dungeon:isWalkable(x, y)
    if x < 1 or x > constants.DUNGEON_WIDTH or y < 1 or y > constants.DUNGEON_HEIGHT then
        return false
    end
    return self.tiles[y][x] == constants.TILE_FLOOR
end

function Dungeon:getFirstRoom()
    return self.rooms[1]
end

function Dungeon:getRandomRoom(excludeFirst)
    local start = excludeFirst and 2 or 1
    return self.rooms[math.random(start, #self.rooms)]
end

return Dungeon
