-- Rendering System (Main Facade)
local WorldRenderer = require("src.renderer.world_renderer")
local UIRenderer = require("src.renderer.ui_renderer")

local Renderer = {}

-- World rendering
function Renderer.drawDungeon(dungeon, fov)
    WorldRenderer.drawDungeon(dungeon, fov)
end

function Renderer.drawStairs(dungeon, fov)
    WorldRenderer.drawStairs(dungeon, fov)
end

function Renderer.drawEntity(entity, fov)
    WorldRenderer.drawEntity(entity, fov)
end

function Renderer.drawTargetHighlight(x, y, isValid)
    WorldRenderer.drawTargetHighlight(x, y, isValid)
end

-- UI rendering
function Renderer.drawUI(player, enemyCount, gameOver, victory, messages, xpSystem, floorNumber)
    UIRenderer.drawTopBar(player, xpSystem, floorNumber)
    UIRenderer.drawBottomMessages(gameOver, victory, messages)
end

return Renderer
