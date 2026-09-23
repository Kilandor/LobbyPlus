----------------------------------------
-- Returns a random message from a message entry, or its override if set
function Messages_Pick(entry)
	if entry.override and entry.override ~= "" then
		return entry.override
	end
	return entry.messages[RoomService.GenerateRandomNumber(1, #entry.messages)]
end

----------------------------------------
-- Sends a message entry to chat if it is enabled
function Messages_Send(entry)
	if entry.enabled then
		sendChatMessage(Messages_Pick(entry), entry.color, entry.hostname)
	end
end
