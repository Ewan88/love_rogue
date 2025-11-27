-- UI Renderer
local constants = require("src.constants")

local UIRenderer = {}

function UIRenderer.drawTopBar(player, xpSystem, floorNumber)
    local topY = 5
    local centerX = (constants.VIEWPORT_WIDTH * constants.TILE_SIZE) / 2
    
    -- HP
    local hpText = "HP: " .. player.hp .. "/" .. player.maxHp
    local hpWidth = love.graphics.getFont():getWidth(hpText)
    
    -- Floor
    local floorText = "Floor " .. floorNumber
    local floorWidth = love.graphics.getFont():getWidth(floorText)
    
    -- Level
    local levelText = "Level " .. xpSystem:getLevel()
    local levelWidth = love.graphics.getFont():getWidth(levelText)
    
    -- Calculate total width and spacing
    local totalWidth = hpWidth + floorWidth + levelWidth + 60
    local startX = centerX - (totalWidth / 2)
    
    -- Draw HP with low health warning
    UIRenderer.drawHP(hpText, startX, topY, player.hp, player.maxHp)
    
    -- Draw Floor
    love.graphics.setColor(0.6, 0.6, 1)
    love.graphics.print(floorText, startX + hpWidth + 30, topY)
    
    -- Draw Level
    love.graphics.setColor(0.2, 0.8, 0.2)
    love.graphics.print(levelText, startX + hpWidth + floorWidth + 60, topY)
    
    -- Draw XP bar
    UIRenderer.drawXPBar(centerX, topY + 18, xpSystem)
end

function UIRenderer.drawHP(hpText, x, y, currentHP, maxHP)
    local hpPercent = currentHP / maxHP
    if hpPercent <= 0.2 then
        -- Flash effect using sine wave
        local flash = (math.sin(love.timer.getTime() * 8) + 1) / 2
        love.graphics.setColor(1, 1 * flash, 0)
    else
        love.graphics.setColor(0.8, 0.2, 0.2)
    end
    love.graphics.print(hpText, x, y)
end

function UIRenderer.drawXPBar(centerX, barY, xpSystem)
    local barWidth = 200
    local barHeight = 8
    local barX = centerX - (barWidth / 2)
    
    -- Background
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", barX, barY, barWidth, barHeight)
    
    -- Progress
    love.graphics.setColor(0.2, 0.8, 0.2)
    love.graphics.rectangle("fill", barX, barY, barWidth * xpSystem:getProgress(), barHeight)
    
    -- Border
    love.graphics.setColor(0.4, 0.4, 0.4)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", barX, barY, barWidth, barHeight)
    
    -- XP text centered below bar
    love.graphics.setColor(0.7, 0.7, 0.7)
    local xpText = xpSystem:getXP() .. " / " .. xpSystem:getXPToNext() .. " XP"
    local xpTextWidth = love.graphics.getFont():getWidth(xpText)
    love.graphics.print(xpText, centerX - (xpTextWidth / 2), barY + 10)
end

function UIRenderer.drawBottomMessages(gameOver, victory, messages)
    local uiY = constants.VIEWPORT_HEIGHT * constants.TILE_SIZE + 10
    
    -- Game state messages
    if gameOver then
        love.graphics.setColor(1, 0, 0)
        love.graphics.print("GAME OVER - Press R to restart", 10, uiY)
    elseif victory then
        love.graphics.setColor(0, 1, 0)
        love.graphics.print("VICTORY!", 10, uiY)
    end
    
    -- Messages (oldest at top, newest at bottom)
    local messageStartY = (gameOver or victory) and (uiY + 20) or uiY
    for i, msg in ipairs(messages) do
        love.graphics.setColor(0.5, 0.5, 0.5)
        love.graphics.print("[" .. msg.time .. "]", 10, messageStartY + (i - 1) * 15)
        love.graphics.setColor(0.8, 0.8, 0.8)
        love.graphics.print(msg.text, 80, messageStartY + (i - 1) * 15)
    end
end

function UIRenderer.drawMinimap(dungeon, fov, player, camera)
    local minimapWidth = 120
    local minimapHeight = 75
    local uiY = constants.VIEWPORT_HEIGHT * constants.TILE_SIZE + 10
    local minimapX = constants.VIEWPORT_WIDTH * constants.TILE_SIZE - minimapWidth - 10
    local minimapY = uiY
    
    local tileScaleX = minimapWidth / constants.DUNGEON_WIDTH
    local tileScaleY = minimapHeight / constants.DUNGEON_HEIGHT
    
    -- Draw minimap background
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", minimapX, minimapY, minimapWidth, minimapHeight)
    
    -- Draw explored tiles
    for y = 1, constants.DUNGEON_HEIGHT do
        for x = 1, constants.DUNGEON_WIDTH do
            if fov:isExplored(x, y) then
                local mx = minimapX + (x - 1) * tileScaleX
                local my = minimapY + (y - 1) * tileScaleY
                
                if dungeon.tiles[y][x] == constants.TILE_WALL then
                    love.graphics.setColor(0.3, 0.3, 0.3, 0.6)
                else
                    love.graphics.setColor(0.1, 0.1, 0.1, 0.6)
                end
                love.graphics.rectangle("fill", mx, my, math.max(1, tileScaleX), math.max(1, tileScaleY))
            end
        end
    end
    
    -- Draw stairs
    if dungeon.stairsDown and fov:isExplored(dungeon.stairsDown.x, dungeon.stairsDown.y) then
        local mx = minimapX + (dungeon.stairsDown.x - 1) * tileScaleX
        local my = minimapY + (dungeon.stairsDown.y - 1) * tileScaleY
        love.graphics.setColor(1, 1, 0, 0.8)
        love.graphics.rectangle("fill", mx, my, math.max(2, tileScaleX * 2), math.max(2, tileScaleY * 2))
    end
    
    if dungeon.stairsUp and fov:isExplored(dungeon.stairsUp.x, dungeon.stairsUp.y) then
        local mx = minimapX + (dungeon.stairsUp.x - 1) * tileScaleX
        local my = minimapY + (dungeon.stairsUp.y - 1) * tileScaleY
        love.graphics.setColor(0.7, 0.7, 1, 0.8)
        love.graphics.rectangle("fill", mx, my, math.max(2, tileScaleX * 2), math.max(2, tileScaleY * 2))
    end
    
    -- Draw player
    local px = minimapX + (player.x - 1) * tileScaleX
    local py = minimapY + (player.y - 1) * tileScaleY
    love.graphics.setColor(0, 1, 0, 1)
    love.graphics.rectangle("fill", px, py, math.max(2, tileScaleX * 2), math.max(2, tileScaleY * 2))
    
    -- Draw viewport bounds
    local camX, camY = camera:getOffset()
    local vx = minimapX + camX * tileScaleX
    local vy = minimapY + camY * tileScaleY
    local vw = constants.VIEWPORT_WIDTH * tileScaleX
    local vh = constants.VIEWPORT_HEIGHT * tileScaleY
    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", vx, vy, vw, vh)
    
    -- Draw minimap border
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", minimapX, minimapY, minimapWidth, minimapHeight)
end

return UIRenderer
