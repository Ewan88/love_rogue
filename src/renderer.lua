-- Rendering System (Main Facade)
local WorldRenderer = require("src.renderer.world_renderer")
local UIRenderer = require("src.renderer.ui_renderer")

local Renderer = {}

-- World rendering
function Renderer.drawDungeon(dungeon, fov, camera)
    WorldRenderer.drawDungeon(dungeon, fov, camera)
end

function Renderer.drawStairs(dungeon, fov, camera)
    WorldRenderer.drawStairs(dungeon, fov, camera)
end

function Renderer.drawEntity(entity, fov, camera)
    WorldRenderer.drawEntity(entity, fov, camera)
end

function Renderer.drawTargetHighlight(x, y, isValid, camera)
    WorldRenderer.drawTargetHighlight(x, y, isValid, camera)
end

-- UI rendering
function Renderer.drawUI(player, enemyCount, gameOver, victory, messages, xpSystem, floorNumber)
    UIRenderer.drawTopBar(player, xpSystem, floorNumber)
    UIRenderer.drawBottomMessages(gameOver, victory, messages)
end

function Renderer.drawMinimap(dungeon, fov, player, camera)
    UIRenderer.drawMinimap(dungeon, fov, player, camera)
end

return Renderer
