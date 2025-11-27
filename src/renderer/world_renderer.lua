-- World Renderer
local constants = require("src.constants")

local WorldRenderer = {}

function WorldRenderer.drawDungeon(dungeon, fov, camera)
    local camX, camY = camera:getOffset()
    
    -- Only render tiles in viewport
    for y = camY + 1, math.min(camY + constants.VIEWPORT_HEIGHT, constants.DUNGEON_HEIGHT) do
        for x = camX + 1, math.min(camX + constants.VIEWPORT_WIDTH, constants.DUNGEON_WIDTH) do
            local isVisible = fov:isVisible(x, y)
            local isExplored = fov:isExplored(x, y)
            
            if isVisible then
                WorldRenderer.drawVisibleTile(x, y, dungeon.tiles[y][x], camX, camY)
            elseif isExplored then
                WorldRenderer.drawExploredTile(x, y, dungeon.tiles[y][x], camX, camY)
            else
                WorldRenderer.drawUnexploredTile(x, y, camX, camY)
            end
        end
    end
end

function WorldRenderer.drawVisibleTile(x, y, tileType, camX, camY)
    if tileType == constants.TILE_WALL then
        love.graphics.setColor(0.3, 0.3, 0.3)
    else
        love.graphics.setColor(0.15, 0.15, 0.15)
    end
    local screenX = (x - camX - 1) * constants.TILE_SIZE
    local screenY = (y - camY - 1) * constants.TILE_SIZE
    love.graphics.rectangle("fill", screenX, screenY, constants.TILE_SIZE, constants.TILE_SIZE)
end

function WorldRenderer.drawExploredTile(x, y, tileType, camX, camY)
    if tileType == constants.TILE_WALL then
        love.graphics.setColor(0.15, 0.15, 0.15)
    else
        love.graphics.setColor(0.08, 0.08, 0.08)
    end
    local screenX = (x - camX - 1) * constants.TILE_SIZE
    local screenY = (y - camY - 1) * constants.TILE_SIZE
    love.graphics.rectangle("fill", screenX, screenY, constants.TILE_SIZE, constants.TILE_SIZE)
end

function WorldRenderer.drawUnexploredTile(x, y, camX, camY)
    love.graphics.setColor(0, 0, 0)
    local screenX = (x - camX - 1) * constants.TILE_SIZE
    local screenY = (y - camY - 1) * constants.TILE_SIZE
    love.graphics.rectangle("fill", screenX, screenY, constants.TILE_SIZE, constants.TILE_SIZE)
end

function WorldRenderer.drawStairs(dungeon, fov, camera)
    if dungeon.stairsDown then
        WorldRenderer.drawStair(dungeon.stairsDown.x, dungeon.stairsDown.y, '>', 
            {1, 1, 0}, {0.5, 0.5, 0.2}, fov, camera)
    end
    
    if dungeon.stairsUp then
        WorldRenderer.drawStair(dungeon.stairsUp.x, dungeon.stairsUp.y, '<', 
            {0.7, 0.7, 1}, {0.3, 0.3, 0.5}, fov, camera)
    end
end

function WorldRenderer.drawStair(x, y, char, visibleColor, exploredColor, fov, camera)
    if not fov or fov:isVisible(x, y) then
        love.graphics.setColor(visibleColor)
    elseif fov:isExplored(x, y) then
        love.graphics.setColor(exploredColor)
    else
        return
    end
    
    local camX, camY = camera:getOffset()
    local screenX = (x - camX - 1) * constants.TILE_SIZE + 4
    local screenY = (y - camY - 1) * constants.TILE_SIZE + 2
    love.graphics.print(char, screenX, screenY)
end

function WorldRenderer.drawEntity(entity, fov, camera)
    if fov and not fov:isVisible(entity.x, entity.y) then
        return
    end
    
    local camX, camY = camera:getOffset()
    local screenX = (entity.x - camX - 1) * constants.TILE_SIZE + 4
    local screenY = (entity.y - camY - 1) * constants.TILE_SIZE + 2
    
    love.graphics.setColor(entity.color)
    love.graphics.print(entity.char, screenX, screenY)
end

function WorldRenderer.drawTargetHighlight(x, y, isValid, camera)
    if not x or not y then return end
    
    local fillColor = isValid and {0.2, 1, 0.2, 0.4} or {1, 0.2, 0.2, 0.4}
    local lineColor = isValid and {0.4, 1, 0.4, 0.8} or {1, 0.4, 0.4, 0.8}
    
    local camX, camY = camera:getOffset()
    local screenX = (x - camX - 1) * constants.TILE_SIZE
    local screenY = (y - camY - 1) * constants.TILE_SIZE
    
    love.graphics.setColor(fillColor)
    love.graphics.rectangle("fill", screenX, screenY, constants.TILE_SIZE, constants.TILE_SIZE)
    
    love.graphics.setColor(lineColor)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", screenX, screenY, constants.TILE_SIZE, constants.TILE_SIZE)
end

return WorldRenderer
