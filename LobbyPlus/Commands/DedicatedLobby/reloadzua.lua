function Command_reloadzua(playerId, username, message, parsed_args, cmd, args)
	sendPrivateMessage(playerId, "Zua script has been reloaded.")
	DedicatedLobby.ReloadZua()
end

CommandManager.Register("!reloadzua", Command_reloadzua, {
	admin = true,
	help = "Reloads the core Zua Script"
})
