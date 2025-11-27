-- Game Settings
local settings = {}

-- Display settings
settings.FULLSCREEN = true
settings.VSYNC = true
settings.MSAA = 0

-- Gameplay settings
settings.HEAL_ON_WAIT = true
settings.HEAL_AMOUNT = 1
settings.FULL_HEAL_KEY = "h"

-- FOV settings
settings.FOV_RADIUS = 8
settings.FOV_ALGORITHM = "shadowcast" -- shadowcast or simple
settings.REMEMBER_SEEN = true

return settings
