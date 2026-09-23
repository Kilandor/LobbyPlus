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
		author_time = RoomService.SecondsToTime(config.level.current.TimeAuthor, 3)
	}
	-- Placeholders provided by modules
	parameters = mergeTables(parameters, global.serverMessageParams)
	if extraParams then
		parameters = mergeTables(parameters, extraParams)
	end
	RoomService.SetServerMessage(formatByKey(message, parameters), duration)
end

