function Leaderboard_OnPlayerSetTime(playerTime)
	-- Snapshot of the leaderboard BEFORE the update for deterioration detection
	local oldLeaderboard = {}
	local lb = RoomService.GetLeaderboard()
	if lb then
		for i, entry in ipairs(lb) do
			oldLeaderboard[entry.SteamID] = i
		end
	end
	
	local oldPosition = global.playerPositions[playerTime.SteamID]
	local oldTime = global.playerTimes[playerTime.SteamID]
	
	-- Determine new position after set (leaderboard is already updated)
	local newPosition = oldLeaderboard[playerTime.SteamID]
	-- After the set, the position may have changed; we read again
	local lbNew = RoomService.GetLeaderboard()
	if lbNew then
		for i, entry in ipairs(lbNew) do
			if entry.SteamID == playerTime.SteamID then
				newPosition = i
				break
			end
		end
	end
	
	-- If overrides are disabled (last second of round), do nothing
	if global.leaderboardOverridesDisabled then
		if newPosition then
			global.playerPositions[playerTime.SteamID] = newPosition
		end
		global.playerTimes[playerTime.SteamID] = playerTime.Time
		global.playerInfo[playerTime.SteamID] = {
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
		setServerMessage(config.messages.server, 0)
		return
	end
	
	-- Identify all players who lost a position due to this new entry
	-- (their old position < new position of the improved player, and they were displaced)
	if lbNew and newPosition then
		for steamID, oldPos in pairs(global.playerPositions) do
			if steamID ~= playerTime.SteamID then
				-- New position of this player in the updated leaderboard
				local newPos = nil
				for i, entry in ipairs(lbNew) do
					if entry.SteamID == steamID then
						newPos = i
						break
					end
				end
				if newPos and newPos > oldPos then
					-- Player has lost positions
					local lost = newPos - oldPos
					-- Set arrow override for 3 seconds
					local info = global.playerInfo[steamID]
					local pTime = global.playerTimes[steamID]
					if info and pTime then
						local posOverride = "<color=#ff2200>-" .. lost .. "</color>"
						local nameOverride = ""
						local timeOverride = config.lobby.leaderboardMedals and getMedalTime(pTime) or ""
						if config.lobby.leaderboardUsername then
							nameOverride = "<nobr><color=" .. info.chatColor .. ">" .. info.fullName .. "</color></nobr>"
						end
						RoomService.SetPlayerLeaderboardOverrides(steamID, timeOverride, nameOverride, posOverride, "", "")
						global.leaderboardResetTimers[steamID] = {
							countdown = 3.5,
							time = pTime,
							chatColor = info.chatColor,
							fullName = info.fullName
						}
					end
					global.playerPositions[steamID] = newPos
				end
			end
		end
	end
	
	-- Improvement display for the player themselves
	if newPosition and oldPosition and newPosition < oldPosition then
		local timeDiff = oldTime - playerTime.Time
		local diffFormatted = RoomService.SecondsToTime(timeDiff, 3)
		-- Up arrow + improvement in position field for 3 seconds
		local gained = oldPosition - newPosition
		local posOverride = "<color=#00ff44>+" .. gained .. "</color>"
		local nameOverride = ""
		local medalPart = config.lobby.leaderboardMedals and getMedalOnly(playerTime.Time) or ""
		local timeOverride = "<color=#00ff44>-" .. diffFormatted .. "</color> " .. medalPart
		if config.lobby.leaderboardUsername then
			nameOverride = "<nobr><color=" .. playerTime.chatColor .. ">" .. playerTime.FullName .. "</color></nobr>"
		end
		RoomService.SetPlayerLeaderboardOverrides(playerTime.SteamID, timeOverride, nameOverride, posOverride, "", "")
		global.leaderboardResetTimers[playerTime.SteamID] = {
			countdown = 3.5,
			time = playerTime.Time,
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
	elseif newPosition and oldPosition and newPosition == oldPosition and oldTime and playerTime.Time < oldTime then
		local timeDiff = oldTime - playerTime.Time
		local diffFormatted = RoomService.SecondsToTime(timeDiff, 3)
		local posOverride = "<color=#00ff44>=</color>"
		local nameOverride = ""
		local medalPart = config.lobby.leaderboardMedals and getMedalOnly(playerTime.Time) or ""
		local timeOverride = "<color=#00ff44>-" .. diffFormatted .. "</color> " .. medalPart
		if config.lobby.leaderboardUsername then
			nameOverride = "<nobr><color=" .. playerTime.chatColor .. ">" .. playerTime.FullName .. "</color></nobr>"
		end
		RoomService.SetPlayerLeaderboardOverrides(playerTime.SteamID, timeOverride, nameOverride, posOverride, "", "")
		global.leaderboardResetTimers[playerTime.SteamID] = {
			countdown = 3.5,
			time = playerTime.Time,
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
	elseif newPosition and not oldPosition then
		-- First entry: green for 3.5 seconds, position with *
		local posOverride = "<color=#00ff44>" .. newPosition .. "*</color>"
		local nameOverride = ""
		local timeOverride = ""
		if config.lobby.leaderboardUsername then
			nameOverride = "<nobr><color=" .. playerTime.chatColor .. ">" .. playerTime.FullName .. "</color></nobr>"
		end
		if config.lobby.leaderboardMedals then
			timeOverride = "<color=#00ff44>" .. getMedalTime(playerTime.Time) .. "</color>"
		end
		RoomService.SetPlayerLeaderboardOverrides(playerTime.SteamID, timeOverride, nameOverride, posOverride, "", "")
		global.leaderboardResetTimers[playerTime.SteamID] = {
			countdown = 3.5,
			time = playerTime.Time,
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
	end
	
	if newPosition then
		global.playerPositions[playerTime.SteamID] = newPosition
	end
	global.playerTimes[playerTime.SteamID] = playerTime.Time
	global.playerInfo[playerTime.SteamID] = {
		chatColor = playerTime.chatColor,
		fullName = playerTime.FullName
	}
end

function Leaderboard_OnLobbyTimer(time)
	-- At 1 second: cancel and disable all running leaderboard overrides
	if time == 1 and not global.leaderboardOverridesDisabled then
		global.leaderboardOverridesDisabled = true
		for steamID, timerData in pairs(global.leaderboardResetTimers) do
			setNormalLeaderboardOverride(steamID, timerData.time, timerData.chatColor, timerData.fullName)
		end
		global.leaderboardResetTimers = {}
	end
	
	-- Leaderboard arrow timer: restore normal override after 3.5 seconds
	if not global.leaderboardOverridesDisabled then
		for steamID, timerData in pairs(global.leaderboardResetTimers) do
			timerData.countdown = timerData.countdown - 1
			if timerData.countdown <= 0 then
				setNormalLeaderboardOverride(steamID, timerData.time, timerData.chatColor, timerData.fullName)
				global.leaderboardResetTimers[steamID] = nil
			end
		end
	end
end
