-- Combat System
local Combat = {}

function Combat.attack(attacker, defender)
    local damage = attacker.attack + math.random(0, 2)
    local killed = defender:takeDamage(damage)
    return damage, killed
end

function Combat.playerAttackEnemy(player, enemy)
    return Combat.attack(player, enemy)
end

function Combat.enemyAttackPlayer(enemy, player)
    local damage = enemy.attack + math.random(0, 1)
    local killed = player:takeDamage(damage)
    return damage, killed
end

return Combat
