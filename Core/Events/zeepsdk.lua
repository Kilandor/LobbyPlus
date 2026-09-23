----------------------------------------
-- Called when a player sends a message
function ChatApi_OnChatMessageReceived(playerId, username, message)
	EventManager.Invoke("ChatApi_OnChatMessageReceived", playerId, username, message)
	-- Sometimes this is triggered multiple times, this prevents processing it multiple times
	if global.lastReceived.message == message and global.lastReceived.playerId == playerId and global.time > time then
		return
	end
	global.lastReceived.message = {
		message = message,
		playerId = playerId,
		time = global.time - 1 --gives messages a 1 second cooldown
	}
	
	-- Command parsing section
	-- Remove <noparse> tags
	local clean_message = message:gsub("</?noparse>", "")
	--sendLocalMessage("Cleaned Message: " .. clean_message) -- Debug
	
	-- Extract command and argument string
	local cmd, args = clean_message:match("^(%S+)%s*(.*)$")
	cmd = string.lower(cmd)
	if not cmd then
		--sendLocalMessage("Error: No command found.")
		return
	end
	
	--sendLocalMessage("Command: " .. cmd)
	--sendLocalMessage("Arguments: " .. (args ~= "" and args or "No Arguments"))
	
	local parsed_args = {}
	
	-- Match quoted arguments OR normal words while keeping order
	for quoted, non_quoted in ('""' .. args):gmatch '(%b"")([^"]*)' do
		table.insert(parsed_args, quoted ~= '""' and quoted:sub(2, -2) or nil)
		for word in non_quoted:gmatch '%S+' do
			table.insert(parsed_args, word)
			--sendLocalMessage("Inserted Arg: " .. word) -- Debug
		end
	end
	
	-- Debugging: Show parsed args after matching
	--[[
	if #parsed_args > 0 then
		for i, arg in ipairs(parsed_args) do
			sendLocalMessage("Parsed Arg " .. i .. ": " .. arg)
		end
	else
		sendLocalMessage("No parsed arguments.")
	end
	]]--
	-- End Command parsing section

	-- Runs the registered command if it exists, is enabled, and the player has access
	CommandManager.Execute(cmd, playerId, username, message, parsed_args)
end

----------------------------------------
--When a player joins the game, we send them a personalized private welcome message.
function MultiplayerApi_OnPlayerJoined(player)
	EventManager.Invoke("MultiplayerApi_OnPlayerJoined", player)
	if config.messages.enabled.welcome then
		--local chatColor = RoomServiceUtils.ColorToHex(player.chatColor)
		sendPrivateMessage(player.SteamID, formatByIndex(config.messages.welcome[RoomService.GenerateRandomNumber(1, #config.messages.welcome)], "<color=" .. config.colors.welcome_user .. "><b><i>" .. player.GetTaggedUsername() .. "</i></b></color>"), config.colors.welcome)
	end
end

----------------------------------------
-- The timer has run out or the level is skipped.
function RacingApi_OnRoundEnded()
	EventManager.Invoke("RacingApi_OnRoundEnded")
	
	global.tips.disabled = true
	
	if config.messages.enabled.roundEnd then
		sendChatMessage(config.messages.roundEnd[RoomService.GenerateRandomNumber(1, #config.messages.roundEnd)], config.colors.roundEnd)
	end
end

----------------------------------------
-- Called when a new level has loaded.
function RacingApi_OnLevelLoaded()
	
	--Clear the logger (we are not using it be we need it for events)
	RoomService.ClearLogger()
	
	global.tips.disabled = false
	global.playerPositions = {}
	global.playerTimes = {}
	global.playerInfo = {}
	global.lastImprovement = nil
	global.leaderboardResetTimers = {}
	global.leaderboardOverridesDisabled = false
	
	if global.voting.inProgress then
		if global.voting.voteEnds > 0 then
			handleVotingMessage(config.messages.server_voting_playlist, true, 0)
		end
	elseif config.messages.enabled.server then
		setServerMessage(config.messages.server, 0)
	end
	
	--Get the current level we are playing through the SDK and incorporate it in the lobby name.
	--Players in the lobby can now see what map is being played :coolorange:
	setLobbyName(config.lobby.currentName, config.lobby.showTrack)
	
	EventManager.Invoke("RacingApi_OnLevelLoaded")
	
	config.level.current = LevelApi.CurrentLevel()
	local roundLength
	if config.round.dynamicTime then
		roundLength = math.ceil(config.level.current.TimeAuthor * config.round.multi)
		if roundLength < config.round.minTime then
			roundLength = config.round.minTime
		elseif roundLength > config.round.maxTime then
			roundLength = config.round.maxTime
		end
	else
		roundLength = config.round.staticTime
	end
	RoomService.SetRoundLength(roundLength)
	config.level.authorTime = math.ceil(config.level.current.TimeAuthor)
	
	-- Handles round related messages
	global.roundCounter = global.roundCounter + 1
	if config.messages.enabled.roundsBetween or config.messages.enabled.roundsBetweenStream then
		if global.roundCounter % config.round.betweenReminder == 2 and config.messages.enabled.roundsBetween then
			local hostName
			if config.messages.hostname.roundsBetween then
				hostName = config.messages.hostname.roundsBetween
			end
			local message
			if config.messages.override.roundsBetween then
				message = config.messages.override.roundsBetween
			else
				message = config.messages.roundsBetween[RoomService.GenerateRandomNumber(1, #config.messages.roundsBetween)]
			end
			sendChatMessage(message, config.colors.roundsBetween, hostName)
		elseif global.roundCounter % config.round.betweenStreamReminder == 0 and config.messages.enabled.roundsBetweenStream then
			local hostName
			if config.messages.hostname.roundsBetweenStream then
				hostName = config.messages.hostname.roundsBetweenStream
			end
			local message
			if config.messages.override.roundsBetweenStream then
				message = config.messages.override.roundsBetweenStream
			else
				message = config.messages.roundsBetweenStream[RoomService.GenerateRandomNumber(1, #config.messages.roundsBetweenStream)]
			end
			sendChatMessage(message, config.colors.roundsBetweenStream, hostName)
		end
	end

end
