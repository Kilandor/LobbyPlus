function Command_config(playerId, username, message, parsed_args, cmd)
	-- The window opens on the host's screen, so only the host may open it
	-- Older RoomService can't tell who the host is, admins are allowed then
	if getLocalSteamID() and not isHost(playerId) then
		sendPrivateMessage(playerId, "Only the host can open the config window.")
		return
	end
	if not ConfigWindow_Open() then
		sendPrivateMessage(playerId, "Config window unavailable (SOAP missing or failed, see Player.log).")
	end
end

CommandManager.Register("!lpconfig", Command_config, {
	admin = true,
	-- Without it the window could never be opened again
	locked = true,
	help = "Opens the LobbyPlus config window, host only."
})
