local Players=game:GetService("Players")
local BASE_HEALTH=100
local HEALTH_PER_VITALITY=10
local function setup(character)
	local humanoid=character:WaitForChild("Humanoid")
	local player=Players:GetPlayerFromCharacter(character)
	local vitality=player and (player:GetAttribute("Vitality") or 0) or 0
	humanoid.MaxHealth=BASE_HEALTH+vitality*HEALTH_PER_VITALITY
	humanoid.Health=humanoid.MaxHealth
	local lastHealth=humanoid.Health
	local lastDamageAt=os.clock()
	humanoid.HealthChanged:Connect(function(h) if h<lastHealth then lastDamageAt=os.clock() end lastHealth=h end)
	while character.Parent and humanoid.Health>0 do
		task.wait(0.5)
		if humanoid.Health>0 and humanoid.Health<humanoid.MaxHealth and os.clock()-lastDamageAt>=3 then
			humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+5); lastHealth=humanoid.Health
		end
	end
end
Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(setup); if p.Character then task.spawn(setup,p.Character) end end)
for _,p in ipairs(Players:GetPlayers()) do p.CharacterAdded:Connect(setup); if p.Character then task.spawn(setup,p.Character) end end
