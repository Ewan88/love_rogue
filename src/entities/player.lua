-- Player Entity
local constants = require("src.constants")

local Player = {}
Player.__index = Player

function Player.new(x, y)
    local self = setmetatable({}, Player)
    self.x = x or 0
    self.y = y or 0
    self.hp = constants.PLAYER_HP
    self.maxHp = constants.PLAYER_HP
    self.attack = constants.PLAYER_ATTACK
    self.char = '@'
    self.color = {0.2, 0.8, 0.2}
    return self
end

function Player:reset()
    self.hp = self.maxHp
end

function Player:takeDamage(damage)
    self.hp = self.hp - damage
    return self.hp <= 0
end

function Player:isDead()
    return self.hp <= 0
end

return Player
