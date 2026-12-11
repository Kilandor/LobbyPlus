function Command_collab(playerId, username, message, parsed_args, cmd)
	local action = parsed_args[1] and parsed_args[1]:lower()
	local name = parsed_args[2]
	if action == "add" and name then
		Streamer_AddCollab(name, parsed_args[3])
		sendPrivateMessage(playerId, "Collab added: " .. name)
	elseif action == "remove" and name then
		if Streamer_RemoveCollab(name) then
			sendPrivateMessage(playerId, "Collab removed: " .. name)
		else
			sendPrivateMessage(playerId, "No collab named " .. name)
		end
	elseif action == "clear" then
		Streamer_ClearCollabs()
		sendPrivateMessage(playerId, "Collabs cleared.")
	elseif action == "list" then
		local text = Streamer_CollabNames()
		sendPrivateMessage(playerId, text ~= "" and ("Collabs: " .. text) or "No collabs.")
	else
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
	end
end

CommandManager.Register("!collab", Command_collab, {
	admin = true,
	module = "Streamer",
	help = "Manages collab streamers, shown in the server message until cleared or reload." .. "\n!collab <add|remove> <\"name\"> [link]" .. "\n!collab <clear|list>" .. "\nExample\t!collab add \"Some Streamer\" twitch.tv/somestreamer"
})
