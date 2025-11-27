-- Field of View / Line of Sight System
local FOV = {}

-- Shadowcasting multipliers for octants
local multipliers = {
    {1, 0, 0, -1, -1, 0, 0, 1},
    {0, 1, -1, 0, 0, -1, 1, 0},
    {0, 1, 1, 0, 0, -1, -1, 0},
    {1, 0, 0, 1, -1, 0, 0, -1}
}

function FOV.new(width, height)
    local self = setmetatable({}, {__index = FOV})
    self.width = width
    self.height = height
    self.visible = {}
    self.explored = {}
    
    -- Initialize arrays
    for y = 1, height do
        self.visible[y] = {}
        self.explored[y] = {}
        for x = 1, width do
            self.visible[y][x] = false
            self.explored[y][x] = false
        end
    end
    
    return self
end

function FOV:compute(px, py, radius, dungeon)
    -- Clear visible tiles
    for y = 1, self.height do
        for x = 1, self.width do
            self.visible[y][x] = false
        end
    end
    
    -- Player position is always visible
    if py >= 1 and py <= self.height and px >= 1 and px <= self.width then
        self.visible[py][px] = true
        self.explored[py][px] = true
    end
    
    -- Cast shadows in all 8 octants
    for i = 0, 7 do
        self:castLight(px, py, radius, 1, 1.0, 0.0, 
            multipliers[1][i + 1], multipliers[2][i + 1],
            multipliers[3][i + 1], multipliers[4][i + 1],
            dungeon)
    end
end

function FOV:castLight(cx, cy, radius, row, startSlope, endSlope, xx, xy, yx, yy, dungeon)
    if startSlope < endSlope then
        return
    end
    
    local nextStartSlope = startSlope
    
    for i = row, radius do
        local blocked = false
        local dy = -i
        
        for dx = -i, 0 do
            local leftSlope = (dx - 0.5) / (dy + 0.5)
            local rightSlope = (dx + 0.5) / (dy - 0.5)
            
            if startSlope < rightSlope then
                goto continue
            elseif endSlope > leftSlope then
                break
            end
            
            local sax = dx * xx + dy * xy
            local say = dx * yx + dy * yy
            
            if (sax < 0 and math.abs(sax) > cx) or (say < 0 and math.abs(say) > cy) then
                goto continue
            end
            
            local ax = cx + sax
            local ay = cy + say
            
            if ax >= self.width or ay >= self.height then
                goto continue
            end
            
            local radiusSquared = radius * radius
            if dx * dx + dy * dy < radiusSquared and 
               ax >= 1 and ax <= self.width and ay >= 1 and ay <= self.height then
                self.visible[ay][ax] = true
                self.explored[ay][ax] = true
            end
            
            if blocked then
                if dungeon.tiles[ay] and dungeon.tiles[ay][ax] == 0 then -- TILE_WALL
                    nextStartSlope = rightSlope
                    goto continue
                else
                    blocked = false
                    startSlope = nextStartSlope
                end
            else
                if dungeon.tiles[ay] and dungeon.tiles[ay][ax] == 0 and i < radius then -- TILE_WALL
                    blocked = true
                    nextStartSlope = rightSlope
                    self:castLight(cx, cy, radius, i + 1, startSlope, leftSlope,
                        xx, xy, yx, yy, dungeon)
                end
            end
            
            ::continue::
        end
        
        if blocked then
            break
        end
    end
end

function FOV:isVisible(x, y)
    if y < 1 or y > self.height or x < 1 or x > self.width then
        return false
    end
    return self.visible[y][x]
end

function FOV:isExplored(x, y)
    if y < 1 or y > self.height or x < 1 or x > self.width then
        return false
    end
    return self.explored[y][x]
end

function FOV:reset()
    for y = 1, self.height do
        for x = 1, self.width do
            self.explored[y][x] = false
        end
    end
end

return FOV
