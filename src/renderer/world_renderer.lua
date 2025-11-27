-- World Renderer
local constants = require("src.constants")

local WorldRenderer = {}

function WorldRenderer.drawDungeon(dungeon, fov)
    for y = 1, constants.DUNGEON_HEIGHT do
        for x = 1, constants.DUNGEON_WIDTH do
            local isVisible = fov:isVisible(x, y)
            local isExplored = fov:isExplored(x, y)
            
            if isVisible then
                WorldRenderer.drawVisibleTile(x, y, dungeon.tiles[y][x])
            elseif isExplored then
                WorldRenderer.drawExploredTile(x, y, dungeon.tiles[y][x])
            else
                WorldRenderer.drawUnexploredTile(x, y)
            end
        end
    end
end

function WorldRenderer.drawVisibleTile(x, y, tileType)
    if tileType == constants.TILE_WALL then
        love.graphics.setColor(0.3, 0.3, 0.3)
    else
        love.graphics.setColor(0.15, 0.15, 0.15)
    end
    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
        constants.TILE_SIZE, constants.TILE_SIZE)
end

function WorldRenderer.drawExploredTile(x, y, tileType)
    if tileType == constants.TILE_WALL then
        love.graphics.setColor(0.15, 0.15, 0.15)
    else
        love.graphics.setColor(0.08, 0.08, 0.08)
    end
    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
        constants.TILE_SIZE, constants.TILE_SIZE)
end

function WorldRenderer.drawUnexploredTile(x, y)
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
        constants.TILE_SIZE, constants.TILE_SIZE)
end

function WorldRenderer.drawStairs(dungeon, fov)
    if dungeon.stairsDown then
        WorldRenderer.drawStair(dungeon.stairsDown.x, dungeon.stairsDown.y, '>', 
            {1, 1, 0}, {0.5, 0.5, 0.2}, fov)
    end
    
    if dungeon.stairsUp then
        WorldRenderer.drawStair(dungeon.stairsUp.x, dungeon.stairsUp.y, '<', 
            {0.7, 0.7, 1}, {0.3, 0.3, 0.5}, fov)
    end
end

function WorldRenderer.drawStair(x, y, char, visibleColor, exploredColor, fov)
    if not fov or fov:isVisible(x, y) then
        love.graphics.setColor(visibleColor)
        love.graphics.print(char, (x - 1) * constants.TILE_SIZE + 4, (y - 1) * constants.TILE_SIZE + 2)
    elseif fov:isExplored(x, y) then
        love.graphics.setColor(exploredColor)
        love.graphics.print(char, (x - 1) * constants.TILE_SIZE + 4, (y - 1) * constants.TILE_SIZE + 2)
    end
end

function WorldRenderer.drawEntity(entity, fov)
    if fov and not fov:isVisible(entity.x, entity.y) then
        return
    end
    
    love.graphics.setColor(entity.color)
    love.graphics.print(entity.char, (entity.x - 1) * constants.TILE_SIZE + 4, 
        (entity.y - 1) * constants.TILE_SIZE + 2)
end

function WorldRenderer.drawTargetHighlight(x, y, isValid)
    if not x or not y then return end
    
    local fillColor = isValid and {0.2, 1, 0.2, 0.4} or {1, 0.2, 0.2, 0.4}
    local lineColor = isValid and {0.4, 1, 0.4, 0.8} or {1, 0.4, 0.4, 0.8}
    
    love.graphics.setColor(fillColor)
    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE,
        constants.TILE_SIZE, constants.TILE_SIZE)
    
    love.graphics.setColor(lineColor)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE,
        constants.TILE_SIZE, constants.TILE_SIZE)
end

return WorldRenderer
