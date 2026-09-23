-- Sets the lobby name based on configuration
function setLobbyName(lobbyName, showTrack)
	-- Sets the global
	config.lobby.currentName = lobbyName
	config.lobby.showTrack = showTrack
	config.level.current = LevelApi.CurrentLevel()
	
	local levelName = config.level.current.Name
	local newLobbyName = config.lobby.currentName
	-- If enabled show the track we are playing
	
	if config.lobby.showTrack then
		newLobbyName = newLobbyName .. " - Track: " .. levelName
	end
	RoomService.SetLobbyName(newLobbyName)
end

function setServerMessage(message, duration, extraParams)
	local parameters = {
		playlist_index = (RoomService.GetPlaylistIndex() + 1),
		playlist_length = RoomService.GetPlaylistLength(),
		author_time = RoomService.SecondsToTime(config.level.current.TimeAuthor, 3),
		tip = config.messages.tips[global.tips.index],
		tip_timer = global.time % config.tipDuration
	}
	if extraParams then
		parameters = mergeTables(parameters, extraParams)
	end
	RoomService.SetServerMessage(formatByKey(message, parameters), duration)
end


-- Setzt den normalen Leaderboard-Override (nach Ablauf des Pfeil-Timers)
function setNormalLeaderboardOverride(steamID, time, chatColor, fullName)
	local playerName = ""
	local timeOverride = ""
	if config.lobby.leaderboardUsername then
		playerName = "<nobr><color=" .. chatColor .. ">" .. fullName .. "</color></nobr>"
	end
	if config.lobby.leaderboardMedals then
		timeOverride = getMedalTime(time)
	end
	RoomService.SetPlayerLeaderboardOverrides(steamID, timeOverride, playerName, "", "", "")
end