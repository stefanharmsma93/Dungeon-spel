local Players=game:GetService("Players")
local DataStoreService=game:GetService("DataStoreService")
local DataStore=DataStoreService:GetDataStore("DungeonProgression_v1")
local RewardPopup=game:GetService("ReplicatedStorage"):WaitForChild("RewardPopup")
local NPC_GOLD_REWARD=10
local POINTS_PER_LEVEL=3
local hooked={}
local rng=Random.new()

-- XP thresholds are cumulative: each level's cost is added to the XP already spent.
-- Same formula as Dungeon1 and Dungeon2, so levels match across all three places.
local function levelFromXp(xp)
	local level,spent,required=1,0,100
	while xp>=spent+required do
		spent+=required; level+=1
		if level==2 then required=150 elseif level==3 then required=250 else required+=100 end
	end
	return level,required,spent
end

local function getStats(player)
	local ls=player:FindFirstChild("leaderstats") or Instance.new("Folder")
	ls.Name="leaderstats"; ls.Parent=player
	local oldXp=ls:FindFirstChild("XP"); if oldXp then oldXp:Destroy() end
	local gold=ls:FindFirstChild("Gold") or Instance.new("IntValue"); gold.Name="Gold"; gold.Parent=ls
	local level=ls:FindFirstChild("Level") or Instance.new("IntValue"); level.Name="Level"; level.Parent=ls
	return gold,level
end

local function updateLevel(player)
	local _,levelValue=getStats(player)
	local level,required,levelStart=levelFromXp(player:GetAttribute("XP") or 0)
	player:SetAttribute("XPLevelStart",levelStart) -- the XP bar needs where this level started
	local previous=levelValue.Value
	if previous>0 and level>previous then
		player:SetAttribute("StatPoints",(player:GetAttribute("StatPoints") or 0)+(level-previous)*POINTS_PER_LEVEL)
	end
	levelValue.Value=level
	player:SetAttribute("Level",level)
	player:SetAttribute("XPRequired",required)
end

-- Loads saved data on join. A failed or missing load falls back to zero, so a DataStore
-- outage doesn't block players from joining the hub.
local function loadPlayer(player)
	local gold,level=getStats(player)
	local ok,data=pcall(function() return DataStore:GetAsync("Player_"..player.UserId) end)
	local saved=ok and type(data)=="table" and data or {}
	player:SetAttribute("XP",tonumber(saved.XP) or 0)
	gold.Value=tonumber(saved.Gold) or 0
	player:SetAttribute("Vitality",tonumber(saved.Vitality) or 0)
	player:SetAttribute("AttackDamage",tonumber(saved.AttackDamage) or 0)
	player:SetAttribute("Agility",tonumber(saved.Agility) or 0)
	player:SetAttribute("AbilityPower",tonumber(saved.AbilityPower) or 0)
	player:SetAttribute("StatPoints",tonumber(saved.StatPoints) or 0)
	local calculated,required,levelStart=levelFromXp(player:GetAttribute("XP"))
	player:SetAttribute("XPLevelStart",levelStart)
	level.Value=calculated
	player:SetAttribute("Level",calculated)
	player:SetAttribute("XPRequired",required)
	player:GetAttributeChangedSignal("XP"):Connect(function() updateLevel(player) end)
end

local function savePlayer(player)
	local ls=player:FindFirstChild("leaderstats")
	local gold=ls and ls:FindFirstChild("Gold")
	if not gold then return end
	local data={XP=player:GetAttribute("XP") or 0,Gold=gold.Value,Level=player:GetAttribute("Level") or 1,StatPoints=player:GetAttribute("StatPoints") or 0,Vitality=player:GetAttribute("Vitality") or 0,AttackDamage=player:GetAttribute("AttackDamage") or 0,Agility=player:GetAttribute("Agility") or 0,AbilityPower=player:GetAttribute("AbilityPower") or 0}
	pcall(function() DataStore:UpdateAsync("Player_"..player.UserId,function() return data end) end)
end

Players.PlayerAdded:Connect(loadPlayer)
Players.PlayerRemoving:Connect(savePlayer)
-- Saves everyone's progress when the server shuts down, so an update or crash doesn't lose XP.
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do savePlayer(p) end end)
