local lobbyConfig = config.modules.Lobby

function Command_settime(playerId, username, message, parsed_args, cmd)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	if (parsed_args[1] == "dynamic") then
		lobbyConfig.dynamicTime = true
	elseif parsed_args[1] == "static" then
		local staticTime = tonumber(parsed_args[2])
		if not staticTime or staticTime <= 0 then
			sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
			return
		end
		lobbyConfig.dynamicTime = false
		-- Sets the time of a round if not using dynamicTime, in seconds
		lobbyConfig.staticTime = staticTime
	else
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	Settings_MarkDirty()
	sendPrivateMessage(playerId, "Round timer updated. (takes effect next round)")
end

CommandManager.Register("!settime", Command_settime, {
	admin = true,
	module = "Lobby",
	help = "Updates to use static round time, or back to dynamic configured." .. "\n!settime <dynamic|static)> [timeInSeconds] " .. "\nExample\t!settime static 300"
})
