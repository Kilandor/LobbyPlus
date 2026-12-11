----------------------------------------
-- Returns a random message from a message entry, {stream} {links} {collabs} filled
-- nil when the list is empty
function Messages_Pick(entry)
	if #entry.messages == 0 then
		return nil
	end
	local message = entry.messages[RoomService.GenerateRandomNumber(1, #entry.messages)]
	return formatByKey(message, Streamer_Params())
end

----------------------------------------
-- Sends a message entry to chat if it is enabled
function Messages_Send(entry)
	local message = entry.enabled and Messages_Pick(entry)
	if message then
		sendChatMessage(message, entry.color, entry.hostname)
	end
end
