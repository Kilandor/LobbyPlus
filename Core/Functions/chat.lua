-- Send messages to all players
function sendChatMessage(message, color, hostName)
	if color then
		message = "<color=" .. color .. ">" .. message .. "</color>"
	end
	if hostName == nil then
		hostName = config.hostName
	end
	RoomService.SendChatMessage(hostName, message)
end

-- Send message to specific player using their steamid
function sendPrivateMessage(steamId, message, color, hostName)
	if steamId == nil then
		return
	end
	if color then
		message = "<color=" .. color .. ">" .. message .. "</color>"
	end
	if hostName == nil then
		hostName = config.hostName
	end
	RoomService.SendPrivateChatMessage(steamId, hostName, message)
end

-- Send a local message
-- note this does disapear if you open any UI element
function sendLocalMessage(message, color, hostName)
	if color then
		message = "<color=" .. color .. ">" .. message .. "</color>"
	end
	if hostName == nil then
		hostName = config.hostName
	end
	ChatApi.AddLocalMessage("<color=#ffc531>[</color>" .. hostName .. "<color=#ffc531>]</color> " .. message)
end