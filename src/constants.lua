-- Game Constants
local constants = {}

-- Dungeon settings
constants.DUNGEON_WIDTH = 80
constants.DUNGEON_HEIGHT = 50
constants.TILE_SIZE = 16
constants.NUM_ROOMS = 8
constants.NUM_ENEMIES = 15

-- Viewport settings (visible area on screen)
constants.VIEWPORT_WIDTH = 40
constants.VIEWPORT_HEIGHT = 25

-- Tile types
constants.TILE_WALL = 0
constants.TILE_FLOOR = 1

-- Enemy type definitions
constants.ENEMY_TYPES = {
    {name = "Rat", char = 'r', hp = 3, attack = 1, color = {0.6, 0.4, 0.2}, xpReward = 25},
    {name = "Goblin", char = 'g', hp = 5, attack = 2, color = {0.4, 0.7, 0.3}, xpReward = 50},
    {name = "Orc", char = 'o', hp = 8, attack = 3, color = {0.8, 0.3, 0.3}, xpReward = 100},
    {name = "Troll", char = 'T', hp = 12, attack = 4, color = {0.5, 0.2, 0.5}, xpReward = 200}
}

-- Player defaults
constants.PLAYER_HP = 20
constants.PLAYER_ATTACK = 3

return constants
