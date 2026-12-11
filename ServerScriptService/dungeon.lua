local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local teleportEvent = ReplicatedStorage:WaitForChild("TeleportToPrivate")
local DUNGEON_PLACE_IDS = {
	Dungeon1 = 104207434669462,
	Dungeon2 = 114790098637072,
}

-- The level gate is enforced here on the server. The client UI only shows the lock icon.
local DUNGEON_MIN_LEVEL = { Dungeon2 = 10 }

-- Security: the client sends only a dungeon name, which is looked up in DUNGEON_PLACE_IDS.
-- The client never supplies a place id, so it can't teleport players to arbitrary places.
teleportEvent.OnServerEvent:Connect(function(player, dungeonName)
	local placeId = DUNGEON_PLACE_IDS[dungeonName]
	if not placeId then return end

	local minLevel = DUNGEON_MIN_LEVEL[dungeonName]
	if minLevel and (player:GetAttribute("Level") or 1) < minLevel then return end

	local accessCode, lastErr
	for attempt = 1, 3 do
		local success, result = pcall(function()
			return TeleportService:ReserveServerAsync(placeId)
		end)
		if success then
			accessCode = result
			break
		end
		lastErr = result
		warn(("Reserve attempt %d for %s failed: %s"):format(attempt, dungeonName, tostring(result)))
		task.wait(0.5)
	end

	if not accessCode then
		warn("Failed to reserve private server for", dungeonName, lastErr)
		return
	end

	local ok, err = pcall(function()
		TeleportService:TeleportToPrivateServer(placeId, accessCode, {player})
	end)
	if not ok then
		warn("Teleport failed for", player.Name, err)
	end
end)
