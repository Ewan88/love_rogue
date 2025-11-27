-- Input System
local Input = {}
Input.__index = Input

function Input.new()
    local self = setmetatable({}, Input)
    self.mode = "normal"  -- normal, targeting
    self.targetX = nil
    self.targetY = nil
    self.mouseX = nil
    self.mouseY = nil
    return self
end

function Input:startTargeting(playerX, playerY)
    self.mode = "targeting"
    -- Initialize cursor at player position (will be updated by mouse immediately)
    self.mouseX = playerX
    self.mouseY = playerY
end

function Input:cancelTargeting()
    self.mode = "normal"
    self.targetX = nil
    self.targetY = nil
end

function Input:isTargeting()
    return self.mode == "targeting"
end

function Input:updateMouse(mouseX, mouseY, tileSize, offsetX, offsetY, scaleX, scaleY, camera)
    -- Convert screen coordinates to world tile coordinates
    local worldX = (mouseX - offsetX) / scaleX
    local worldY = (mouseY - offsetY) / scaleY
    
    local screenTileX = math.floor(worldX / tileSize) + 1
    local screenTileY = math.floor(worldY / tileSize) + 1
    
    -- Convert to world coordinates using camera
    local camX, camY = camera:getOffset()
    self.mouseX = screenTileX + camX
    self.mouseY = screenTileY + camY
end

function Input:getHoverTile()
    return self.mouseX, self.mouseY
end

function Input:confirmTarget()
    if self.mode == "targeting" and self.mouseX and self.mouseY then
        self.targetX = self.mouseX
        self.targetY = self.mouseY
        self.mode = "normal"
        return true
    end
    return false
end

function Input:getTarget()
    return self.targetX, self.targetY
end

function Input:clearTarget()
    self.targetX = nil
    self.targetY = nil
end

return Input
