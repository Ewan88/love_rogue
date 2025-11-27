-- Rendering System
local constants = require("src.constants")

local Renderer = {}

function Renderer.drawDungeon(dungeon, fov)
    for y = 1, constants.DUNGEON_HEIGHT do
        for x = 1, constants.DUNGEON_WIDTH do
            local isVisible = fov:isVisible(x, y)
            local isExplored = fov:isExplored(x, y)
            
            if isVisible then
                -- Fully visible
                if dungeon.tiles[y][x] == constants.TILE_WALL then
                    love.graphics.setColor(0.3, 0.3, 0.3)
                    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
                        constants.TILE_SIZE, constants.TILE_SIZE)
                else
                    love.graphics.setColor(0.15, 0.15, 0.15)
                    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
                        constants.TILE_SIZE, constants.TILE_SIZE)
                end
            elseif isExplored then
                -- Fog of war - explored but not visible
                if dungeon.tiles[y][x] == constants.TILE_WALL then
                    love.graphics.setColor(0.15, 0.15, 0.15)
                    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
                        constants.TILE_SIZE, constants.TILE_SIZE)
                else
                    love.graphics.setColor(0.08, 0.08, 0.08)
                    love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
                        constants.TILE_SIZE, constants.TILE_SIZE)
                end
            else
                -- Unexplored - pitch black
                love.graphics.setColor(0, 0, 0)
                love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE, 
                    constants.TILE_SIZE, constants.TILE_SIZE)
            end
        end
    end
end

function Renderer.drawStairs(dungeon, fov)
    -- Draw stairs down
    if dungeon.stairsDown then
        local x = dungeon.stairsDown.x
        local y = dungeon.stairsDown.y
        if not fov or fov:isVisible(x, y) then
            love.graphics.setColor(1, 1, 0)
            love.graphics.print('>', (x - 1) * constants.TILE_SIZE + 4, (y - 1) * constants.TILE_SIZE + 2)
        elseif fov:isExplored(x, y) then
            love.graphics.setColor(0.5, 0.5, 0.2)
            love.graphics.print('>', (x - 1) * constants.TILE_SIZE + 4, (y - 1) * constants.TILE_SIZE + 2)
        end
    end
    
    -- Draw stairs up
    if dungeon.stairsUp then
        local x = dungeon.stairsUp.x
        local y = dungeon.stairsUp.y
        if not fov or fov:isVisible(x, y) then
            love.graphics.setColor(0.7, 0.7, 1)
            love.graphics.print('<', (x - 1) * constants.TILE_SIZE + 4, (y - 1) * constants.TILE_SIZE + 2)
        elseif fov:isExplored(x, y) then
            love.graphics.setColor(0.3, 0.3, 0.5)
            love.graphics.print('<', (x - 1) * constants.TILE_SIZE + 4, (y - 1) * constants.TILE_SIZE + 2)
        end
    end
end

function Renderer.drawEntity(entity, fov)
    -- Only draw if visible or it's the player (always visible to self)
    if fov and not fov:isVisible(entity.x, entity.y) then
        return
    end
    
    love.graphics.setColor(entity.color)
    love.graphics.print(entity.char, (entity.x - 1) * constants.TILE_SIZE + 4, 
        (entity.y - 1) * constants.TILE_SIZE + 2)
end

function Renderer.drawUI(player, enemyCount, gameOver, victory, messages, xpSystem, floorNumber)
    local uiY = constants.DUNGEON_HEIGHT * constants.TILE_SIZE + 10
    
    -- Stats
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("HP: " .. player.hp .. "/" .. player.maxHp, 10, uiY)
    love.graphics.print("Floor: " .. floorNumber, 150, uiY)
    love.graphics.print("Enemies: " .. enemyCount, 250, uiY)
    
    -- XP bar
    if xpSystem then
        local xpText = "Lvl " .. xpSystem:getLevel() .. " - XP: " .. xpSystem:getXP() .. "/" .. xpSystem:getXPToNext()
        love.graphics.print(xpText, 350, uiY)
        
        -- XP progress bar
        local barX = 350
        local barY = uiY + 15
        local barWidth = 150
        local barHeight = 8
        
        love.graphics.setColor(0.3, 0.3, 0.3)
        love.graphics.rectangle("fill", barX, barY, barWidth, barHeight)
        
        love.graphics.setColor(0.2, 0.8, 0.2)
        love.graphics.rectangle("fill", barX, barY, barWidth * xpSystem:getProgress(), barHeight)
        
        love.graphics.setColor(0.6, 0.6, 0.6)
        love.graphics.rectangle("line", barX, barY, barWidth, barHeight)
    end
    
    love.graphics.setColor(1, 1, 1)
    
    -- Game state
    if gameOver then
        love.graphics.setColor(1, 0, 0)
        love.graphics.print("GAME OVER", 300, uiY)
    elseif victory then
        love.graphics.setColor(0, 1, 0)
        love.graphics.print("VICTORY!", 300, uiY)
    end
    
    -- Messages
    love.graphics.setColor(0.8, 0.8, 0.8)
    for i, msg in ipairs(messages) do
        love.graphics.print(msg, 10, uiY + 20 + (i - 1) * 15)
    end
end

function Renderer.drawTargetHighlight(x, y, isValid)
    if x and y then
        if isValid then
            love.graphics.setColor(0.2, 1, 0.2, 0.4)
        else
            love.graphics.setColor(1, 0.2, 0.2, 0.4)
        end
        love.graphics.rectangle("fill", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE,
            constants.TILE_SIZE, constants.TILE_SIZE)
        
        -- Border
        if isValid then
            love.graphics.setColor(0.4, 1, 0.4, 0.8)
        else
            love.graphics.setColor(1, 0.4, 0.4, 0.8)
        end
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", (x - 1) * constants.TILE_SIZE, (y - 1) * constants.TILE_SIZE,
            constants.TILE_SIZE, constants.TILE_SIZE)
    end
end

return Renderer
