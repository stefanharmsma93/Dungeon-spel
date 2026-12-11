-- Reset stats: every point invested in a stat goes back into StatPoints so it can be spent again.
-- Free and unlimited, but not while in combat (CombatUntil is set by ProgressionData in the dungeons);
-- otherwise you could reset and re-add Vitality mid-fight for a free heal.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("ResetStatPoints")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "ResetStatPoints"
	remote.Parent = ReplicatedStorage
end

local STATS = { "Vitality", "AttackDamage", "AbilityPower", "Agility" }
local COOLDOWN = 1 -- blocks spam-clicking
local lastReset = {}

-- Attack Damage can start above 0 (BaseAttackDamage, set by ProgressionData). Only points above that base count.
local function baseFor(player, stat)
	return stat == "AttackDamage" and (player:GetAttribute("BaseAttackDamage") or 0) or 0
end

local function investedIn(player, stat)
	return math.max(0, (player:GetAttribute(stat) or 0) - baseFor(player, stat))
end

remote.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if lastReset[player] and now - lastReset[player] < COOLDOWN then return end
	lastReset[player] = now

	local combatUntil = player:GetAttribute("CombatUntil")
	if combatUntil and combatUntil > workspace:GetServerTimeNow() then
		remote:FireClient(player, "combat")
		return
	end

	local refund = 0
	for _, stat in ipairs(STATS) do
		refund += investedIn(player, stat)
	end
	if refund <= 0 then return end

	-- ProgressionData ignores health drops while this is set (lowering MaxHealth is not damage)
	local resetting = player.Character
	if resetting then resetting:SetAttribute("StatResetting", true) end
	for _, stat in ipairs(STATS) do
		player:SetAttribute(stat, baseFor(player, stat))
	end
	player:SetAttribute("StatPoints", (player:GetAttribute("StatPoints") or 0) + refund)
	remote:FireClient(player, "done", refund)

	-- StatPointHandler lowers MaxHealth when Vitality drops, but Health can stay above it: cap it.
	task.wait(0.1)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > humanoid.MaxHealth then
		humanoid.Health = humanoid.MaxHealth
	end
	task.wait(0.5) -- keep the window open until the health change has been processed
	if resetting and resetting.Parent then resetting:SetAttribute("StatResetting", nil) end
end)

Players.PlayerRemoving:Connect(function(player)
	lastReset[player] = nil
end)
