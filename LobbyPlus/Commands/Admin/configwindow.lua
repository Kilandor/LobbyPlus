function Command_config(playerId, username, message, parsed_args, cmd)
	if not ConfigWindow_Open() then
		sendPrivateMessage(playerId, "Config window unavailable (SOAP missing or failed, see Player.log).")
	end
end

CommandManager.Register("!config", Command_config, {
	admin = true,
	help = "Opens the LobbyPlus config window on the host's screen."
})
