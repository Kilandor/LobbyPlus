function Command_version(playerId, username, message, parsed_args, cmd, args)
	sendPrivateMessage(playerId, "\n<color=#87CEEB>B</color><color=#7EC8E3>y</color><color=#75C2DB>t</color><color=#6CBBD3>e</color><color=#63B5CB>B</color><color=#5AAFC3>o</color><color=#51A9BB>t</color><size=60%>(" .. config.variant .. ")</size> v" .. global.version .. "\nCreated by: <color=#87CEEB>Kilandor</color>\nSpecial thanks to <color=#ea9949>Metalted</color>")
end

CommandManager.Register("!version", Command_version, {
	admin = false,
	help = "Displays verison of the script and details."
})
