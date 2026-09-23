function Command_coin(playerId, username, message, parsed_args, cmd, args)
	local rng = RoomService.GenerateRandomNumber(1, 2)
	if rng == 1 then
		sendChatMessage("Heads!", "#EFDDC5")
	else
		sendChatMessage("Tails!", "#EFDDC5")
	end
end

CommandManager.Register({ "!coin", "coin?" }, Command_coin, {
	admin = false,
	help = "Flips a coin and randomly provides heads or tails"
})
