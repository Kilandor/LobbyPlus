function Command_shutdown(playerID, username, message, parsed_args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	if parsed_args[1] and parsed_args[1] == global.shutdownCode then
		sendChatMessage("Server Bot is being shutdown.")
		DedicatedLobby.Shutdown()
	end
end
