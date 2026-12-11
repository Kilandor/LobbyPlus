local streamerConfig = config.modules.Streamer
local streamerState = global.modules.Streamer

----------------------------------------
-- True while the module is on (false during its own shutdown)
function Streamer_Active()
	return streamerState.active and ModuleManager.IsEnabled("Streamer")
end

-- Collabs as "Name (link)", joined by ", "
function Streamer_CollabNames()
	local parts = {}
	for _, collab in ipairs(streamerState.collabs) do
		local text = "<color=" .. streamerConfig.collabColor .. ">" .. collab.name .. "</color>"
		if collab.link and collab.link ~= "" then
			text = text .. " (" .. collab.link .. ")"
		end
		table.insert(parts, text)
	end
	return table.concat(parts, ", ")
end

-- Collab line from collabFormat, e.g. "Collab with: A, B", empty without collabs
function Streamer_CollabText()
	if #streamerState.collabs == 0 then
		return ""
	end
	return formatByKey(streamerConfig.collabFormat, { collabs = Streamer_CollabNames() })
end

-- Placeholders for messages: {stream} {links} {collabs}
-- {links} starts with the separator when there is a primary, so {stream}{links} reads as one list
-- Empty while the module is off, so messages don't show the raw tags
function Streamer_Params()
	if not Streamer_Active() then
		return { stream = "", links = "", collabs = "" }
	end
	local stream = streamerConfig.primary or ""
	local links = table.concat(streamerConfig.links, streamerConfig.linkSeparator)
	if stream ~= "" then
		stream = "<color=" .. streamerConfig.primaryColor .. ">" .. stream .. "</color>"
		if links ~= "" then
			links = streamerConfig.linkSeparator .. links
		end
	end
	return {
		stream = stream,
		links = links,
		collabs = Streamer_CollabText()
	}
end

-- Line added below the server message, nil when there's nothing to show
-- Skipped if the message already places {collabs} itself
function Streamer_ServerMessageLine(message)
	if not Streamer_Active() or not streamerConfig.showCollabsInServerMessage or #streamerState.collabs == 0 then
		return nil
	end
	if message and message:find("{collabs}", 1, true) then
		return nil
	end
	return Streamer_CollabText()
end

-- Lobby name with the primary link added, if turned on
function Streamer_LobbyName(name)
	if not Streamer_Active() or not streamerConfig.appendToLobbyName or (streamerConfig.primary or "") == "" then
		return name
	end
	return formatByKey(streamerConfig.lobbyNameFormat, { name = name, stream = streamerConfig.primary })
end

----------------------------------------
-- Reapplies the lobby name and server message after a change
function Streamer_Apply()
	local lobbyName = global.modules.Lobby and global.modules.Lobby.currentName
	if lobbyName and ModuleManager.IsEnabled("Lobby") then
		Lobby_SetName(lobbyName)
	end
	-- The server message can error during round end, it refreshes on the next level
	if not global.modules.ServerMessage.paused then
		ServerMessage_Refresh()
	end
end

----------------------------------------
-- Collabs

-- Index of a collab by name (case insensitive), or nil
function Streamer_FindCollab(name)
	name = name:lower()
	for i, collab in ipairs(streamerState.collabs) do
		if collab.name:lower() == name then
			return i
		end
	end
	return nil
end

-- Adds a collab or updates its link
function Streamer_AddCollab(name, link)
	local index = Streamer_FindCollab(name)
	if index then
		streamerState.collabs[index].link = link
	else
		table.insert(streamerState.collabs, { name = name, link = link })
	end
	Streamer_Apply()
end

-- Returns false if the name isn't a collab
function Streamer_RemoveCollab(name)
	local index = Streamer_FindCollab(name)
	if not index then
		return false
	end
	table.remove(streamerState.collabs, index)
	Streamer_Apply()
	return true
end

function Streamer_ClearCollabs()
	streamerState.collabs = {}
	Streamer_Apply()
end
