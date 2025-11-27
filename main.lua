-- Main Entry Point
-- Loads and initializes all game systems

local constants = require("src.constants")
local settings = require("src.settings")
local Game = require("src.game")
local Renderer = require("src.renderer")

local game
local scaleX, scaleY, offsetX, offsetY

function love.load()
    love.window.setTitle("Simple Roguelike")
    
    -- Calculate scaling for fullscreen
    local screenWidth, screenHeight = love.graphics.getDimensions()
    local gameWidth = constants.DUNGEON_WIDTH * constants.TILE_SIZE
    local gameHeight = constants.DUNGEON_HEIGHT * constants.TILE_SIZE + 100
    
    scaleX = screenWidth / gameWidth
    scaleY = screenHeight / gameHeight
    local scale = math.min(scaleX, scaleY)
    
    -- Center the game on screen
    offsetX = (screenWidth - gameWidth * scale) / 2
    offsetY = (screenHeight - gameHeight * scale) / 2
    
    scaleX = scale
    scaleY = scale
    
    love.graphics.setBackgroundColor(0, 0, 0)
    love.mouse.setVisible(true)
    
    game = Game.new()
end

function love.keypressed(key)
    if key == "escape" then
        if game.input:isTargeting() then
            game:handleInput("escape")
        else
            love.event.quit()
        end
    elseif key == "f11" then
        love.window.setFullscreen(not love.window.getFullscreen())
    else
        game:handleInput(key)
    end
end

function love.mousemoved(x, y)
    game.input:updateMouse(x, y, constants.TILE_SIZE, offsetX, offsetY, scaleX, scaleY)
end

function love.mousepressed(x, y, button)
    if button == 1 then  -- Left click
        game:handleMouseClick()
    end
end

function love.draw()
    -- Apply scaling and centering
    love.graphics.push()
    love.graphics.translate(offsetX, offsetY)
    love.graphics.scale(scaleX, scaleY)
    
    -- Draw dungeon with FOV
    Renderer.drawDungeon(game.dungeon, game.fov)
    
    -- Draw stairs
    Renderer.drawStairs(game.dungeon, game.fov)
    
    -- Draw enemies (only visible ones)
    for _, enemy in ipairs(game:getEnemies()) do
        Renderer.drawEntity(enemy, game.fov)
    end
    
    -- Draw player (always visible)
    Renderer.drawEntity(game.player, nil)
    
    -- Draw targeting highlight
    if game.input:isTargeting() then
        local hoverX, hoverY = game.input:getHoverTile()
        if hoverX and hoverY then
            local dx = hoverX - game.player.x
            local dy = hoverY - game.player.y
            local distance = math.sqrt(dx * dx + dy * dy)
            local isValid = distance <= 1.5 and game.fov:isVisible(hoverX, hoverY)
            Renderer.drawTargetHighlight(hoverX, hoverY, isValid)
        end
    end
    
    -- Draw UI
    Renderer.drawUI(
        game.player, 
        game.entityManager:getCount(), 
        game.gameOver, 
        game.victory, 
        game.messageSystem:getAll(),
        game.xpSystem,
        game.floorSystem:getFloorNumber()
    )
    
    love.graphics.pop()
end