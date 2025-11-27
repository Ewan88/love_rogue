-- Pathfinding System
local Pathfinding = {}

function Pathfinding.findPath(startX, startY, endX, endY, dungeon, entityManager)
    -- A* pathfinding implementation
    local openSet = {}
    local closedSet = {}
    local cameFrom = {}
    
    local function heuristic(x, y)
        return math.abs(x - endX) + math.abs(y - endY)
    end
    
    local function getKey(x, y)
        return x .. "," .. y
    end
    
    local function reconstructPath(current)
        local path = {}
        while cameFrom[getKey(current.x, current.y)] do
            table.insert(path, 1, {x = current.x, y = current.y})
            current = cameFrom[getKey(current.x, current.y)]
        end
        return path
    end
    
    -- Initialize
    local startNode = {x = startX, y = startY, g = 0, h = heuristic(startX, startY)}
    startNode.f = startNode.g + startNode.h
    table.insert(openSet, startNode)
    
    while #openSet > 0 do
        -- Find node with lowest f score
        local current = openSet[1]
        local currentIndex = 1
        for i, node in ipairs(openSet) do
            if node.f < current.f then
                current = node
                currentIndex = i
            end
        end
        
        -- Check if reached goal
        if current.x == endX and current.y == endY then
            return reconstructPath(current)
        end
        
        -- Move current from open to closed
        table.remove(openSet, currentIndex)
        closedSet[getKey(current.x, current.y)] = true
        
        -- Check neighbors
        local neighbors = {
            {x = current.x + 1, y = current.y},
            {x = current.x - 1, y = current.y},
            {x = current.x, y = current.y + 1},
            {x = current.x, y = current.y - 1},
            {x = current.x + 1, y = current.y + 1},
            {x = current.x - 1, y = current.y - 1},
            {x = current.x + 1, y = current.y - 1},
            {x = current.x - 1, y = current.y + 1}
        }
        
        for _, neighbor in ipairs(neighbors) do
            local key = getKey(neighbor.x, neighbor.y)
            
            if not closedSet[key] and 
               dungeon:isWalkable(neighbor.x, neighbor.y) and
               not entityManager:isEnemyAt(neighbor.x, neighbor.y) then
                
                local tentativeG = current.g + 1
                local inOpenSet = false
                local neighborNode = nil
                
                for _, node in ipairs(openSet) do
                    if node.x == neighbor.x and node.y == neighbor.y then
                        inOpenSet = true
                        neighborNode = node
                        break
                    end
                end
                
                if not inOpenSet or tentativeG < neighborNode.g then
                    if not neighborNode then
                        neighborNode = {x = neighbor.x, y = neighbor.y}
                        table.insert(openSet, neighborNode)
                    end
                    
                    cameFrom[key] = current
                    neighborNode.g = tentativeG
                    neighborNode.h = heuristic(neighbor.x, neighbor.y)
                    neighborNode.f = neighborNode.g + neighborNode.h
                end
            end
        end
    end
    
    -- No path found
    return nil
end

return Pathfinding
