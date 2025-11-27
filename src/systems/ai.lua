-- AI System
local AI = {}

-- Detection and memory settings
local DETECTION_RANGE = 15
local MEMORY_DURATION = 20  -- turns to remember player position

function AI.updateEnemy(enemy, player, dungeon, enemies)
    -- Initialize memory if not exists
    if not enemy.memory then
        enemy.memory = {
            lastSeenX = nil,
            lastSeenY = nil,
            turnsRemembering = 0
        }
    end
    
    local dx = player.x - enemy.x
    local dy = player.y - enemy.y
    local distance = math.abs(dx) + math.abs(dy)
    
    -- Check if player is in detection range and visible
    local canSeePlayer = distance <= DETECTION_RANGE and AI.hasLineOfSight(enemy.x, enemy.y, player.x, player.y, dungeon)
    
    if canSeePlayer then
        -- Update memory with current player position
        enemy.memory.lastSeenX = player.x
        enemy.memory.lastSeenY = player.y
        enemy.memory.turnsRemembering = MEMORY_DURATION
    elseif enemy.memory.turnsRemembering > 0 then
        -- Decay memory
        enemy.memory.turnsRemembering = enemy.memory.turnsRemembering - 1
    end
    
    -- Determine target position (current player pos or last known pos)
    local targetX, targetY
    if canSeePlayer then
        targetX = player.x
        targetY = player.y
    elseif enemy.memory.turnsRemembering > 0 and enemy.memory.lastSeenX then
        targetX = enemy.memory.lastSeenX
        targetY = enemy.memory.lastSeenY
    else
        -- No target, stay idle
        return {type = "idle"}
    end
    
    -- Check if we've reached the remembered position
    if targetX == enemy.x and targetY == enemy.y then
        enemy.memory.turnsRemembering = 0
        return {type = "idle"}
    end
    
    -- Use pathfinding to move towards target
    local moveX, moveY = AI.findPath(enemy.x, enemy.y, targetX, targetY, dungeon, enemies, enemy)
    
    if moveX == 0 and moveY == 0 then
        return {type = "idle"}
    end
    
    local newX = enemy.x + moveX
    local newY = enemy.y + moveY
    
    -- Check if we can attack the player
    if newX == player.x and newY == player.y then
        return {type = "attack"}
    elseif dungeon:isWalkable(newX, newY) and not AI.isEnemyAt(newX, newY, enemies, enemy) then
        enemy.x = newX
        enemy.y = newY
        return {type = "move"}
    end
    
    return {type = "idle"}
end

function AI.hasLineOfSight(x1, y1, x2, y2, dungeon)
    -- Bresenham's line algorithm for line of sight
    local dx = math.abs(x2 - x1)
    local dy = math.abs(y2 - y1)
    local sx = x1 < x2 and 1 or -1
    local sy = y1 < y2 and 1 or -1
    local err = dx - dy
    
    local x, y = x1, y1
    
    while true do
        -- Check if current tile blocks vision (wall)
        if not (x == x1 and y == y1) and not (x == x2 and y == y2) then
            if not dungeon:isWalkable(x, y) then
                return false
            end
        end
        
        if x == x2 and y == y2 then
            return true
        end
        
        local e2 = 2 * err
        if e2 > -dy then
            err = err - dy
            x = x + sx
        end
        if e2 < dx then
            err = err + dx
            y = y + sy
        end
    end
end

function AI.findPath(startX, startY, targetX, targetY, dungeon, enemies, self)
    -- Simple greedy pathfinding with diagonal movement
    local dx = targetX - startX
    local dy = targetY - startY
    
    -- Try different move options in order of preference
    local moves = {}
    
    -- Diagonal moves first if both axes need movement
    if dx ~= 0 and dy ~= 0 then
        table.insert(moves, {math.sign(dx), math.sign(dy)})
    end
    
    -- Cardinal directions
    if math.abs(dx) >= math.abs(dy) then
        if dx ~= 0 then table.insert(moves, {math.sign(dx), 0}) end
        if dy ~= 0 then table.insert(moves, {0, math.sign(dy)}) end
    else
        if dy ~= 0 then table.insert(moves, {0, math.sign(dy)}) end
        if dx ~= 0 then table.insert(moves, {math.sign(dx), 0}) end
    end
    
    -- Try alternative diagonals if stuck
    if dx ~= 0 and dy ~= 0 then
        table.insert(moves, {math.sign(dx), -math.sign(dy)})
        table.insert(moves, {-math.sign(dx), math.sign(dy)})
    end
    
    -- Try each move option
    for _, move in ipairs(moves) do
        local newX = startX + move[1]
        local newY = startY + move[2]
        
        if dungeon:isWalkable(newX, newY) and not AI.isEnemyAt(newX, newY, enemies, self) then
            return move[1], move[2]
        end
    end
    
    return 0, 0
end

-- Helper function for sign
function math.sign(x)
    if x > 0 then return 1 end
    if x < 0 then return -1 end
    return 0
end

function AI.isEnemyAt(x, y, enemies, exclude)
    for _, enemy in ipairs(enemies) do
        if enemy ~= exclude and enemy.x == x and enemy.y == y then
            return true
        end
    end
    return false
end

return AI
