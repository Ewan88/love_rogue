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
    -- Top bar - centered and horizontal
    local topY = 5
    local centerX = (constants.DUNGEON_WIDTH * constants.TILE_SIZE) / 2
    
    -- HP
    local hpText = "HP: " .. player.hp .. "/" .. player.maxHp
    local hpWidth = love.graphics.getFont():getWidth(hpText)
    
    -- Flash yellow when HP is below 10%
    local hpPercent = player.hp / player.maxHp
    if hpPercent <= 0.2 then
        -- Flash effect using sine wave
        local flash = (math.sin(love.timer.getTime() * 8) + 1) / 2
        love.graphics.setColor(1, 1 * flash, 0)
    else
        love.graphics.setColor(0.8, 0.2, 0.2)
    end
    
    -- Floor
    local floorText = "Floor " .. floorNumber
    local floorWidth = love.graphics.getFont():getWidth(floorText)
    
    -- Level
    local levelText = "Level " .. xpSystem:getLevel()
    local levelWidth = love.graphics.getFont():getWidth(levelText)
    
    -- Calculate total width and spacing
    local totalWidth = hpWidth + floorWidth + levelWidth + 60  -- 60 for spacing
    local startX = centerX - (totalWidth / 2)
    
    -- Draw HP
    -- Color already set above based on HP percentage
    love.graphics.print(hpText, startX, topY)
    
    -- Draw Floor
    love.graphics.setColor(0.6, 0.6, 1)
    love.graphics.print(floorText, startX + hpWidth + 30, topY)
    
    -- Draw Level
    love.graphics.setColor(0.2, 0.8, 0.2)
    love.graphics.print(levelText, startX + hpWidth + floorWidth + 60, topY)
    
    -- XP progress bar below stats
    local barWidth = 200
    local barHeight = 8
    local barX = centerX - (barWidth / 2)
    local barY = topY + 18
    
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", barX, barY, barWidth, barHeight)
    
    love.graphics.setColor(0.2, 0.8, 0.2)
    love.graphics.rectangle("fill", barX, barY, barWidth * xpSystem:getProgress(), barHeight)
    
    love.graphics.setColor(0.4, 0.4, 0.4)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", barX, barY, barWidth, barHeight)
    
    -- XP text centered below bar
    love.graphics.setColor(0.7, 0.7, 0.7)
    local xpText = xpSystem:getXP() .. " / " .. xpSystem:getXPToNext() .. " XP"
    local xpTextWidth = love.graphics.getFont():getWidth(xpText)
    love.graphics.print(xpText, centerX - (xpTextWidth / 2), barY + 10)
    
    -- Bottom messages - left aligned
    local uiY = constants.DUNGEON_HEIGHT * constants.TILE_SIZE + 10
    
    -- Game state messages
    if gameOver then
        love.graphics.setColor(1, 0, 0)
        love.graphics.print("GAME OVER - Press R to restart", 10, uiY)
    elseif victory then
        love.graphics.setColor(0, 1, 0)
        love.graphics.print("VICTORY!", 10, uiY)
    end
    
    -- Messages (oldest at top, newest at bottom)
    love.graphics.setColor(0.8, 0.8, 0.8)
    local messageStartY = (gameOver or victory) and (uiY + 20) or uiY
    for i, msg in ipairs(messages) do
        love.graphics.setColor(0.5, 0.5, 0.5)
        love.graphics.print("[" .. msg.time .. "]", 10, messageStartY + (i - 1) * 15)
        love.graphics.setColor(0.8, 0.8, 0.8)
        love.graphics.print(msg.text, 80, messageStartY + (i - 1) * 15)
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
