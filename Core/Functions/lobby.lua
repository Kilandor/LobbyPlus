-- Stores the current level and its author time in global.level
function updateLevelInfo()
	global.level.current = LevelApi.CurrentLevel()
	global.level.authorTime = math.ceil(global.level.current.TimeAuthor)
end

-- Formats and sets the server message
-- Default placeholders: {playlist_index} {playlist_length} {author_time}
-- extraParams: optional table of more placeholders, e.g. { tip = "..." }
function setServerMessage(message, duration, extraParams)
	local parameters = {
		playlist_index = (RoomService.GetPlaylistIndex() + 1),
		playlist_length = RoomService.GetPlaylistLength(),
		author_time = RoomService.SecondsToTime(global.level.current.TimeAuthor, 3)
	}
	if extraParams then
		parameters = mergeTables(parameters, extraParams)
	end
	RoomService.SetServerMessage(formatByKey(message, parameters), duration)
end
