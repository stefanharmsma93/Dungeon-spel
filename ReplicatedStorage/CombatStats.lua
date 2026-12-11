-- Shared combat numbers so the sword and the stats panel always agree.
local CombatStats = {}

CombatStats.BASE_DAMAGE = 30
CombatStats.DAMAGE_PER_POINT = 2
CombatStats.BASE_CRIT_CHANCE = 0.05
-- Agility has diminishing returns: the first points give about +2% crit each, but every extra point
-- gives less, so crit can't outscale Attack Damage. Same curve as Dungeon1 (100 agility = 50%).
CombatStats.MAX_CRIT_CHANCE = 0.62375
CombatStats.AGILITY_HALF_POINT = 27.5 -- agility needed to get half of the bonus above the base chance
CombatStats.CRIT_MULTIPLIER = 2

function CombatStats.getBaseDamage(player)
	local points = player and (player:GetAttribute("AttackDamage") or 0) or 0
	return CombatStats.BASE_DAMAGE + points * CombatStats.DAMAGE_PER_POINT
end

function CombatStats.getCritChance(player)
	local agility = player and (player:GetAttribute("Agility") or 0) or 0
	local bonus = (CombatStats.MAX_CRIT_CHANCE - CombatStats.BASE_CRIT_CHANCE) * agility / (agility + CombatStats.AGILITY_HALF_POINT)
	return math.clamp(CombatStats.BASE_CRIT_CHANCE + bonus, 0, 1)
end

return CombatStats
