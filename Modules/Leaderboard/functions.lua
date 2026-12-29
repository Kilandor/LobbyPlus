local lbConfig = config.modules.Leaderboard
local lbState = global.modules.Leaderboard

----------------------------------------
-- Clears all per-level leaderboard state
function Leaderboard_ResetState()
	lbState.playerPositions = {}
	lbState.playerTimes = {}
	lbState.playerInfo = {}
	lbState.resetTimers = {}
	lbState.overridesDisabled = false
end

----------------------------------------
-- Drops a player's cached position, time and arrow timer (left or reset their time)
function Leaderboard_ForgetPlayer(steamID)
	lbState.playerPositions[steamID] = nil
	lbState.playerTimes[steamID] = nil
	lbState.playerInfo[steamID] = nil
	lbState.resetTimers[steamID] = nil
end

----------------------------------------
-- Returns the current leaderboard as a table of SteamID -> position
function Leaderboard_GetPositions()
	local positions = {}
	for i, entry in ipairs(RoomService.GetLeaderboard() or {}) do
		positions[entry.SteamID] = i
	end
	return positions
end

----------------------------------------
-- Redraws every tracked player's normal override, e.g. after a setting changed
-- Players with a running arrow timer get the new look when it runs out
function Leaderboard_RefreshAll()
	if not ModuleManager.IsEnabled("Leaderboard") then
		return
	end
	for steamID, info in pairs(lbState.playerInfo) do
		local time = lbState.playerTimes[steamID]
		if time and not lbState.resetTimers[steamID] then
			Leaderboard_SetNormalOverride(steamID, time, info.chatColor, info.fullName)
		end
	end
end

----------------------------------------
-- Removes every override this module set and resets the sorting method
function Leaderboard_ClearOverrides()
	for steamID, _ in pairs(lbState.playerInfo) do
		RoomService.SetPlayerLeaderboardOverrides(steamID, "", "", "", "", "")
	end
	RoomService.SetSmallLeaderboardSortingMethod(false)
	Leaderboard_ResetState()
end

----------------------------------------
-- Returns the colored username override, or "" if disabled
function Leaderboard_FormatName(chatColor, fullName)
	if not lbConfig.showUsername then
		return ""
	end
	return "<nobr><color=" .. chatColor .. ">" .. fullName .. "</color></nobr>"
end

----------------------------------------
-- Sets the normal leaderboard override (after the arrow timer runs out)
function Leaderboard_SetNormalOverride(steamID, time, chatColor, fullName)
	local timeOverride = ""
	if lbConfig.showMedals then
		timeOverride = getMedalTime(time)
	end
	RoomService.SetPlayerLeaderboardOverrides(steamID, timeOverride, Leaderboard_FormatName(chatColor, fullName), "", "", "")
end

----------------------------------------
-- Helper function: Calculates the medal time display for an entry
function getMedalTime(time)
	local convertedTime = RoomService.SecondsToTime(time, 3)
	return convertedTime .. " " .. getMedalOnly(time)
	--[[
	if time < global.level.current.TimeAuthor then
        return convertedTime .. " "
		--return convertedTime .. " <#be33ffff>AT</color>"
	elseif time < global.level.current.TimeGold then
        return convertedTime .. " <sprite=\"Zeepkist2\" name=\"GoldMedal\">"
		--return convertedTime .. " <#FFD700ff>G </color>"
	elseif time < global.level.current.TimeSilver then
        return convertedTime .. " <sprite=\"Zeepkist2\" name=\"SilverMedal\">"
		--return convertedTime .. " <#C0C0C0ff>S </color>"
	elseif time < global.level.current.TimeBronze then
        return convertedTime .. " <sprite=\"Zeepkist2\" name=\"BronzeMedal\">"
		--return convertedTime .. " <#CD7F32ff>B </color>"
	else
		return convertedTime .. " <#000000ff>X </color>"
	end
    ]]--
end

-- Returns only the medal abbreviation (AT, G, S, B, X)
function getMedalOnly(time)
	if time < global.level.current.TimeAuthor then
		return "<sprite=\"Zeepkist2\" name=\"AuthorMedal\">"
		--return "<#be33ffff>AT</color>"
	elseif time < global.level.current.TimeGold then
        return "<sprite=\"Zeepkist2\" name=\"GoldMedal\">"
		--return "<#FFD700ff>G </color>"
	elseif time < global.level.current.TimeSilver then
        return "<sprite=\"Zeepkist2\" name=\"SilverMedal\">"
		--return "<#C0C0C0ff>S </color>"
	elseif time < global.level.current.TimeBronze then
        return "<sprite=\"Zeepkist2\" name=\"BronzeMedal\">"
		--return "<#CD7F32ff>B </color>"
	else
        return "<sprite=\"Zeepkist2\" name=\"Coin2\">"
		--return "<#000000ff>X </color>"
	end
end
