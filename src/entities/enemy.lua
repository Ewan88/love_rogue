-- Enemy Entity
local Enemy = {}
Enemy.__index = Enemy

function Enemy.new(x, y, template)
    local self = setmetatable({}, Enemy)
    self.x = x
    self.y = y
    self.hp = template.hp
    self.maxHp = template.hp
    self.attack = template.attack
    self.char = template.char
    self.name = template.name
    self.color = template.color
    return self
end

function Enemy:takeDamage(damage)
    self.hp = self.hp - damage
    return self.hp <= 0
end

function Enemy:isDead()
    return self.hp <= 0
end

return Enemy
