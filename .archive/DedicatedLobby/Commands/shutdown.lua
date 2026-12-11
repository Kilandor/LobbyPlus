local dlState = global.modules.DedicatedLobby

function Command_shutdown(playerId, username, message, parsed_args, cmd)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	if parsed_args[1] == dlState.shutdownCode then
		sendChatMessage("Server Bot is being shutdown.")
		DedicatedLobby.Shutdown()
	end
end

CommandManager.Register("!shutdown", Command_shutdown, {
	admin = true,
	module = "DedicatedLobby",
	help = "Shuts down the bot, and will close the backend." .. "\nShould only be used as result of a problem." .. "\n!shutdown <code>" .. "\nShutdown code is <color=red>" .. dlState.shutdownCode .. "</color>"
})
