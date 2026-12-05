----------------------------------------
-- Returns a random message from a message entry, {stream} {links} {collabs} filled
function Messages_Pick(entry)
	local message = entry.messages[RoomService.GenerateRandomNumber(1, #entry.messages)]
	return formatByKey(message, Streamer_Params())
end

----------------------------------------
-- Sends a message entry to chat if it is enabled
function Messages_Send(entry)
	if entry.enabled then
		sendChatMessage(Messages_Pick(entry), entry.color, entry.hostname)
	end
end
