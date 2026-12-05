-- Stores the current level and its author time in global.level
function updateLevelInfo()
	global.level.current = LevelApi.CurrentLevel()
	global.level.authorTime = math.ceil(global.level.current.TimeAuthor)
end

-- Fills the server message placeholders
-- Default placeholders: {playlist_index} {playlist_length} {author_time}, plus {stream} {links} {collabs}
-- extraParams: optional table of more placeholders, e.g. { tip = "..." }
function formatServerMessage(message, extraParams)
	local parameters = {
		playlist_index = (RoomService.GetPlaylistIndex() + 1),
		playlist_length = RoomService.GetPlaylistLength(),
		author_time = RoomService.SecondsToTime(global.level.current and global.level.current.TimeAuthor or 0, 3)
	}
	if Streamer_Params then
		parameters = mergeTables(parameters, Streamer_Params())
	end
	if extraParams then
		parameters = mergeTables(parameters, extraParams)
	end
	return formatByKey(message, parameters)
end

-- Formats and sets the server message
function setServerMessage(message, duration, extraParams)
	RoomService.SetServerMessage(formatServerMessage(message, extraParams), duration)
end
