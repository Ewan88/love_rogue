-- Camera System
local constants = require("src.constants")

local Camera = {}
Camera.__index = Camera

function Camera.new()
    local self = setmetatable({}, Camera)
    self.x = 0  -- Camera position in world coordinates
    self.y = 0
    self.targetX = nil  -- Optional target for camera (e.g., cursor)
    self.targetY = nil
    return self
end

function Camera:centerOnPlayer(playerX, playerY)
    -- Center camera on player, clamped to world bounds
    self.x = playerX - math.floor(constants.VIEWPORT_WIDTH / 2)
    self.y = playerY - math.floor(constants.VIEWPORT_HEIGHT / 2)
    
    -- Clamp camera to world bounds
    self.x = math.max(0, math.min(self.x, constants.DUNGEON_WIDTH - constants.VIEWPORT_WIDTH))
    self.y = math.max(0, math.min(self.y, constants.DUNGEON_HEIGHT - constants.VIEWPORT_HEIGHT))
end

function Camera:centerOnTarget(targetX, targetY)
    -- Temporarily center camera on a specific target
    self.targetX = targetX
    self.targetY = targetY
    
    self.x = targetX - math.floor(constants.VIEWPORT_WIDTH / 2)
    self.y = targetY - math.floor(constants.VIEWPORT_HEIGHT / 2)
    
    -- Clamp camera to world bounds
    self.x = math.max(0, math.min(self.x, constants.DUNGEON_WIDTH - constants.VIEWPORT_WIDTH))
    self.y = math.max(0, math.min(self.y, constants.DUNGEON_HEIGHT - constants.VIEWPORT_HEIGHT))
end

function Camera:clearTarget()
    self.targetX = nil
    self.targetY = nil
end

function Camera:getOffset()
    return self.x, self.y
end

function Camera:worldToScreen(worldX, worldY)
    -- Convert world coordinates to screen tile coordinates
    return worldX - self.x, worldY - self.y
end

function Camera:screenToWorld(screenX, screenY)
    -- Convert screen tile coordinates to world coordinates
    return screenX + self.x, screenY + self.y
end

function Camera:isInView(worldX, worldY)
    -- Check if a world coordinate is visible in the viewport
    return worldX > self.x and worldX <= self.x + constants.VIEWPORT_WIDTH and
           worldY > self.y and worldY <= self.y + constants.VIEWPORT_HEIGHT
end

return Camera
