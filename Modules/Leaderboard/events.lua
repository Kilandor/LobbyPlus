local lbConfig = config.modules.Leaderboard
local lbState = global.modules.Leaderboard

function Leaderboard_OnPlayerSetTime(playerTime)
	-- Snapshot of the leaderboard BEFORE the update for deterioration detection
	local oldLeaderboard = {}
	local lb = RoomService.GetLeaderboard()
	if lb then
		for i, entry in ipairs(lb) do
			oldLeaderboard[entry.SteamID] = i
		end
	end
	
	local oldPosition = lbState.playerPositions[playerTime.SteamID]
	local oldTime = lbState.playerTimes[playerTime.SteamID]
	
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
	if lbState.overridesDisabled then
		if newPosition then
			lbState.playerPositions[playerTime.SteamID] = newPosition
		end
		lbState.playerTimes[playerTime.SteamID] = playerTime.Time
		lbState.playerInfo[playerTime.SteamID] = {
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
		ServerMessage_Refresh()
		return
	end
	
	-- Identify all players who lost a position due to this new entry
	-- (their old position < new position of the improved player, and they were displaced)
	if lbNew and newPosition then
		for steamID, oldPos in pairs(lbState.playerPositions) do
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
					local info = lbState.playerInfo[steamID]
					local pTime = lbState.playerTimes[steamID]
					if info and pTime then
						local posOverride = "<color=#ff2200>-" .. lost .. "</color>"
						local nameOverride = Leaderboard_FormatName(info.chatColor, info.fullName)
						local timeOverride = lbConfig.showMedals and getMedalTime(pTime) or ""
						RoomService.SetPlayerLeaderboardOverrides(steamID, timeOverride, nameOverride, posOverride, "", "")
						lbState.resetTimers[steamID] = {
							countdown = 3.5,
							time = pTime,
							chatColor = info.chatColor,
							fullName = info.fullName
						}
					end
					lbState.playerPositions[steamID] = newPos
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
		local nameOverride = Leaderboard_FormatName(playerTime.chatColor, playerTime.FullName)
		local medalPart = lbConfig.showMedals and getMedalOnly(playerTime.Time) or ""
		local timeOverride = "<color=#00ff44>-" .. diffFormatted .. "</color> " .. medalPart
		RoomService.SetPlayerLeaderboardOverrides(playerTime.SteamID, timeOverride, nameOverride, posOverride, "", "")
		lbState.resetTimers[playerTime.SteamID] = {
			countdown = 3.5,
			time = playerTime.Time,
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
	elseif newPosition and oldPosition and newPosition == oldPosition and oldTime and playerTime.Time < oldTime then
		local timeDiff = oldTime - playerTime.Time
		local diffFormatted = RoomService.SecondsToTime(timeDiff, 3)
		local posOverride = "<color=#00ff44>=</color>"
		local nameOverride = Leaderboard_FormatName(playerTime.chatColor, playerTime.FullName)
		local medalPart = lbConfig.showMedals and getMedalOnly(playerTime.Time) or ""
		local timeOverride = "<color=#00ff44>-" .. diffFormatted .. "</color> " .. medalPart
		RoomService.SetPlayerLeaderboardOverrides(playerTime.SteamID, timeOverride, nameOverride, posOverride, "", "")
		lbState.resetTimers[playerTime.SteamID] = {
			countdown = 3.5,
			time = playerTime.Time,
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
	elseif newPosition and not oldPosition then
		-- First entry: green for 3.5 seconds, position with *
		local posOverride = "<color=#00ff44>" .. newPosition .. "*</color>"
		local nameOverride = Leaderboard_FormatName(playerTime.chatColor, playerTime.FullName)
		local timeOverride = ""
		if lbConfig.showMedals then
			timeOverride = "<color=#00ff44>" .. getMedalTime(playerTime.Time) .. "</color>"
		end
		RoomService.SetPlayerLeaderboardOverrides(playerTime.SteamID, timeOverride, nameOverride, posOverride, "", "")
		lbState.resetTimers[playerTime.SteamID] = {
			countdown = 3.5,
			time = playerTime.Time,
			chatColor = playerTime.chatColor,
			fullName = playerTime.FullName
		}
	end
	
	if newPosition then
		lbState.playerPositions[playerTime.SteamID] = newPosition
	end
	lbState.playerTimes[playerTime.SteamID] = playerTime.Time
	lbState.playerInfo[playerTime.SteamID] = {
		chatColor = playerTime.chatColor,
		fullName = playerTime.FullName
	}
end

function Leaderboard_OnLobbyTimer(time)
	-- At 1 second: cancel and disable all running leaderboard overrides
	if time == 1 and not lbState.overridesDisabled then
		lbState.overridesDisabled = true
		for steamID, timerData in pairs(lbState.resetTimers) do
			Leaderboard_SetNormalOverride(steamID, timerData.time, timerData.chatColor, timerData.fullName)
		end
		lbState.resetTimers = {}
	end
	
	-- Leaderboard arrow timer: restore normal override after 3.5 seconds
	if not lbState.overridesDisabled then
		for steamID, timerData in pairs(lbState.resetTimers) do
			timerData.countdown = timerData.countdown - 1
			if timerData.countdown <= 0 then
				Leaderboard_SetNormalOverride(steamID, timerData.time, timerData.chatColor, timerData.fullName)
				lbState.resetTimers[steamID] = nil
			end
		end
	end
end

function Leaderboard_OnLevelLoaded()
	Leaderboard_ResetState()
end

----------------------------------------
-- The game keeps showing a leaving player's override, so reset it to default
function Leaderboard_OnPlayerLeft(player)
	local steamID = player.SteamID
	RoomService.SetPlayerLeaderboardOverrides(steamID, "", "", "", "", "")
	Leaderboard_ForgetPlayer(steamID)
end

----------------------------------------
-- The reset sent on leave may not be applied once the player is gone, so an old time can
-- still show when they rejoin. Only sends a reset if the game still has an override for them
function Leaderboard_OnPlayerJoined(player)
	local steamID = player.SteamID
	Leaderboard_ForgetPlayer(steamID)
	local override = RoomService.GetLeaderboardOverride(steamID)
	if override and (override.overrideTimeText ~= "" or override.overrideNameText ~= "" or override.overridePositionText ~= "") then
		RoomService.SetPlayerLeaderboardOverrides(steamID, "", "", "", "", "")
	end
end
