-- Main Entry Point
-- Loads and initializes all game systems

local constants = require("src.constants")
local settings = require("src.settings")
local Game = require("src.game")
local Renderer = require("src.renderer")

local game
local scaleX, scaleY, offsetX, offsetY
local moveDelay = 0.12  -- Seconds between moves when holding key
local timeSinceLastMove = 0

function love.load()
    love.window.setTitle("Simple Roguelike")
    
    -- Calculate scaling for fullscreen
    local screenWidth, screenHeight = love.graphics.getDimensions()
    local gameWidth = constants.VIEWPORT_WIDTH * constants.TILE_SIZE
    local gameHeight = constants.VIEWPORT_HEIGHT * constants.TILE_SIZE + 100
    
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
    love.keyboard.setKeyRepeat(true)  -- Enable key repeat
    
    game = Game.new()
end

function love.update(dt)
    timeSinceLastMove = timeSinceLastMove + dt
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
        -- Throttle movement keys when held down
        local isMovementKey = key == "up" or key == "w" or key == "down" or key == "s" or 
                              key == "left" or key == "a" or key == "right" or key == "d"
        
        if isMovementKey then
            if timeSinceLastMove >= moveDelay then
                game:handleInput(key)
                timeSinceLastMove = 0
            end
        else
            game:handleInput(key)
        end
    end
end

function love.mousemoved(x, y)
    game.input:updateMouse(x, y, constants.TILE_SIZE, offsetX, offsetY, scaleX, scaleY, game.camera)
end

function love.mousepressed(x, y, button)
    if button == 1 then  -- Left click
        game:handleMouseClick()
    end
end

function love.draw()
    -- Update camera to follow player
    if not game.input:isTargeting() then
        game.camera:centerOnPlayer(game.player.x, game.player.y)
    end
    
    -- Apply scaling and centering
    love.graphics.push()
    love.graphics.translate(offsetX, offsetY)
    love.graphics.scale(scaleX, scaleY)
    
    -- Draw dungeon with FOV
    Renderer.drawDungeon(game.dungeon, game.fov, game.camera)
    
    -- Draw stairs
    Renderer.drawStairs(game.dungeon, game.fov, game.camera)
    
    -- Draw enemies (only visible ones)
    for _, enemy in ipairs(game:getEnemies()) do
        Renderer.drawEntity(enemy, game.fov, game.camera)
    end
    
    -- Draw player (always visible)
    Renderer.drawEntity(game.player, nil, game.camera)
    
    -- Draw targeting highlight
    if game.input:isTargeting() then
        local hoverX, hoverY = game.input:getHoverTile()
        if hoverX and hoverY then
            local dx = hoverX - game.player.x
            local dy = hoverY - game.player.y
            local distance = math.sqrt(dx * dx + dy * dy)
            local isValid = distance <= 1.5 and game.fov:isVisible(hoverX, hoverY)
            Renderer.drawTargetHighlight(hoverX, hoverY, isValid, game.camera)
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
    
    -- Draw minimap
    Renderer.drawMinimap(game.dungeon, game.fov, game.player, game.camera)
    
    love.graphics.pop()
end