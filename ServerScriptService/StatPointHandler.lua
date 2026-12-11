local Players=game:GetService("Players")
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AllocateStatPoint")
local function applyHealth(player,heal)
	local c=player.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); if not h then return end
	local old=h.MaxHealth; local new=100+(player:GetAttribute("Vitality") or 0)*10
	h.MaxHealth=new
	if heal and new>old then h.Health=math.min(new,h.Health+new-old) end
end
local function setup(p)
	p.CharacterAdded:Connect(function() task.wait(); applyHealth(p,false) end)
	p:GetAttributeChangedSignal("Vitality"):Connect(function() applyHealth(p,true) end)
	if p.Character then task.defer(applyHealth,p,false) end
end
remote.OnServerEvent:Connect(function(player,stat)
	if stat~="Vitality" and stat~="AttackDamage" and stat~="Agility" and stat~="AbilityPower" then return end
	local points=player:GetAttribute("StatPoints") or 0
	if points<=0 then return end
	player:SetAttribute("StatPoints",points-1)
	player:SetAttribute(stat,(player:GetAttribute(stat) or 0)+1)
end)
Players.PlayerAdded:Connect(setup)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
