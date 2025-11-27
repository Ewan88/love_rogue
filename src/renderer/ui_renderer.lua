-- UI Renderer
local constants = require("src.constants")

local UIRenderer = {}

function UIRenderer.drawTopBar(player, xpSystem, floorNumber)
    local topY = 5
    local centerX = (constants.DUNGEON_WIDTH * constants.TILE_SIZE) / 2
    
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
    local messageStartY = (gameOver or victory) and (uiY + 20) or uiY
    for i, msg in ipairs(messages) do
        love.graphics.setColor(0.5, 0.5, 0.5)
        love.graphics.print("[" .. msg.time .. "]", 10, messageStartY + (i - 1) * 15)
        love.graphics.setColor(0.8, 0.8, 0.8)
        love.graphics.print(msg.text, 80, messageStartY + (i - 1) * 15)
    end
end

return UIRenderer
