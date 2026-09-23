function Command_coin(playerID, username, message, parsed_args)
	local rng = RoomService.GenerateRandomNumber(1, 2)
	if rng == 1 then
		sendChatMessage("Heads!", "#EFDDC5")
	else
		sendChatMessage("Tails!", "#EFDDC5")
	end
end
