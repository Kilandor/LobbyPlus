function Command_version(playerId, username, message, parsed_args, cmd)
	sendPrivateMessage(playerId, "\n" .. config.hostName .. " v" .. global.version .. "\nCreated by: <color=#87CEEB>Kilandor</color>\nSpecial thanks to <color=#ea9949>Metalted</color>")
end

CommandManager.Register("!version", Command_version, {
	admin = false,
	help = "Displays verison of the script and details."
})
