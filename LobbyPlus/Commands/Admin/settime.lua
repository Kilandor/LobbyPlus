function Command_settime(playerID, username, message, parsed_args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	if (parsed_args[1] == "dynamic") then
		config.round.dynamicTime = true
	elseif parsed_args[1] == "static" then
		if #parsed_args < 2 then
			sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
			return
		end
		config.round.dynamicTime = false
		-- Sets the time of a round if not using dynamicTime, in seconds
		config.round.staticTime = tonumber(parsed_args[2])
	end
	sendPrivateMessage(playerId, "Round timer updated. (takes effect next round)")
end
