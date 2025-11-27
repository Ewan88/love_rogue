-- Experience and Leveling System
local XPSystem = {}
XPSystem.__index = XPSystem

function XPSystem.new(player)
    local self = setmetatable({}, XPSystem)
    self.player = player
    self.level = 1
    self.xp = 0
    self.xpToNextLevel = 100
    self.xpGrowthRate = 1.5  -- XP needed grows by this factor each level
    return self
end

function XPSystem:gainXP(amount)
    self.xp = self.xp + amount
    
    local leveledUp = false
    while self.xp >= self.xpToNextLevel do
        self:levelUp()
        leveledUp = true
    end
    
    return leveledUp
end

function XPSystem:levelUp()
    self.level = self.level + 1
    self.xp = self.xp - self.xpToNextLevel
    self.xpToNextLevel = math.floor(self.xpToNextLevel * self.xpGrowthRate)
    
    -- Increase player stats
    self.player.maxHp = self.player.maxHp + 5
    self.player.attack = self.player.attack + 1
end

function XPSystem:getLevel()
    return self.level
end

function XPSystem:getXP()
    return self.xp
end

function XPSystem:getXPToNext()
    return self.xpToNextLevel
end

function XPSystem:getProgress()
    return self.xp / self.xpToNextLevel
end

return XPSystem
