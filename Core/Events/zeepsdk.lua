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
	
	----------------------------------------
	-- Check if command is exists and is enabled
	if not commandExists(cmd) or not commandEnabled(cmd) then
		--sendLocalMessage("CMD not found or not enabled " .. cmd)
		return
	end
	
	----------------------------------------
	-- Being Public Commands  section
	if cmd == "!help" then
		if #parsed_args == 0 then
			sendPrivateMessage(playerId, getHelp(cmd, playerId, "public") .. "\n" .. listCommands(playerId))
		else
			sendPrivateMessage(playerId, getHelp(parsed_args[1], playerId))
		end
	end
	
	-- If someone types Coin? in chat, generate a random number (1 or 2) and return Heads or Tails.
	if cmd == "!coin" or cmd == "coin?" then
		local rng = RoomService.GenerateRandomNumber(1, 2)
		
		if rng == 1 then
			sendChatMessage("Heads!", "#EFDDC5")
		else
			sendChatMessage("Tails!", "#EFDDC5")
		end
	end
	
	-- If someone types Reset in chat, remove their time from the leaderboard.
	if cmd == "!reset" then
		RoomService.RemovePlayerFromLeaderboard(playerId, false)
		RoomService.SetPlayerLeaderboardOverrides(playerId, "", "", "", "", "")
		sendPrivateMessage(playerId, "Your leaderboard time has been reset")
	end
	
	if cmd == "!version" then
		sendPrivateMessage(playerId, "\n<color=#87CEEB>B</color><color=#7EC8E3>y</color><color=#75C2DB>t</color><color=#6CBBD3>e</color><color=#63B5CB>B</color><color=#5AAFC3>o</color><color=#51A9BB>t</color><size=60%>(" .. config.variant .. ")</size> v" .. global.version .. "\nCreated by: <color=#87CEEB>Kilandor</color>\nSpecial thanks to <color=#ea9949>Metalted</color>")
	end
	
	----------------------------------------
	--The following are related to DedicatedLobby Plugin
	if cmd == "!listplaylists" then
		pageIndex = 1
		if parsed_args[1] and tonumber(parsed_args[1]) >= 1 then
			pageIndex = tonumber(parsed_args[1])
		end
		playlists = DedicatedLobby.ListPlaylists(pageIndex)
		
		playlistFormatted = "Playlist page " .. pageIndex .. "\n"
		for k, v in pairs(playlists) do
			playlistFormatted = playlistFormatted .. (((pageIndex - 1) * 10) + tonumber(k)) .. " - " .. v .. "\n"
		end
		sendPrivateMessage(playerId, playlistFormatted)
	elseif cmd == "!voteplaylist" then
		if #parsed_args < 1 or tonumber(parsed_args[1]) < 1 then
			sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "public"))
			return
		end
		local pageIndex = 0;
		if parsed_args[1] and tonumber(parsed_args[1]) >= 1 then
			pageIndex = tonumber(parsed_args[1])
		end
		if global.voting.inProgress then
			sendPrivateMessage(playerId, "Vote is already in progress.")
			return
		end
		
		global.voting.playlistIndex = pageIndex
		playlist = DedicatedLobby.GetPlaylistByIndex(pageIndex)
		
		if not playlist then
			sendPrivateMessage(playerId, "Invalid playlist please check !listplaylists.")
		end
		global.voting.inProgress = true;
		global.voting.voteEnds = config.voting.voteDuration
		
		handleVotingMessage(config.messages.server_voting_playlist, true, 0)
		
		sendChatMessage("Voting has started.\nSwitch to new playlist " .. playlist.name)
	elseif cmd == "!y" or cmd == "!n" then
		if not global.voting.inProgress then
			sendPrivateMessage(playerId, "There is currently no vote in progress.")
			return
		end
		local currentVote = (cmd == "!y") and "yes" or "no"
		if hasVoted(playerId) then
			if currentVote == global.voting.hasVoted[playerId] then
				sendPrivateMessage(playerId, "You have already voted " .. currentVote .. ".")
				return
			end
			handleVote(playerId, currentVote, true)
		else
			handleVote(playerId, currentVote, false)
		end
		
		sendPrivateMessage(playerId, "Thank you for voting!")
	end
	-- End Public Commands  section
	
	----------------------------------------
	-- Begin Admin Commands section
	-- Checks to see if the player using the command is the configured admin
	if isAdmin(playerId) then
		if cmd == "!setlobby" then
			if #parsed_args < 1 then
				sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
				return
			end
			
			local newLobbyName = parsed_args[1]
			
			if newLobbyName == "random" then
				newLobbyName = lobbyNames[RoomService.GenerateRandomNumber(1, #lobbyNames)]
			end
			
			setLobbyName(newLobbyName, toBoolean(parsed_args[2]))
			sendPrivateMessage(playerId, "Lobby name updated.")
		elseif cmd == "!setvs" then
			if #parsed_args < 1 then
				sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
				return
			end
			
			config.lobby.voteSkip = toBoolean(parsed_args[1])
			if parsed_args[2] and tonumber(parsed_args[2]) then
				config.lobby.voteSkipPercent = tonumber(parsed_args[2])
			end
			RoomService.SetVoteskip(config.lobby.voteSkip)
			if config.lobby.voteSkip then
				RoomService.SetVoteskipPercentage(config.lobby.voteSkipPercent)
			end
		elseif cmd == "!setcommand" then
			if #parsed_args < 2 then
				sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
				return
			end
			if not commandExists(parsed_args[1]) then
				sendPrivateMessage(playerId, formatByIndex("Command <i>%1</i> not found.\nAvailable commands\n" .. listCommands(playerID)))
			end
			
			if commandToggle(parsed_args[1], toBoolean(parsed_args[2])) then
				sendPrivateMessage(playerId, "Command updated.")
			else
				sendPrivateMessage(playerId, "Unkown error?")
			end
		elseif cmd == "!setserver" then
			if #parsed_args < 1 then
				sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
				return
			end
			
			config.messages.enabled.server = toBoolean(parsed_args[1])
			
			if parsed_args[2] then
				config.messages.server = parsed_args[2]
			end
			if config.messages.enabled.server then
				setServerMessage(config.messages.server, 0)
			else
				RoomService.RemoveServerMessage()
			end
		elseif cmd == "!setreminder" then
			if #parsed_args < 2 then
				sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
				return
			end
			if parsed_args[1] == "normal" then
				config.messages.enabled.roundsBetween = toBoolean(parsed_args[2])
				if parsed_args[3] == "random" then
					config.messages.override.roundsBetween = nil
				elseif parsed_args[3] then
					config.messages.override.roundsBetween = parsed_args[3]
				end
				sendPrivateMessage(playerId, "Normal reminders updated.")
			elseif parsed_args[1] == "stream" then
				config.messages.enabled.roundsBetweenStream = toBoolean(parsed_args[2])
				if parsed_args[3] == "random" then
					config.messages.override.roundsBetweenStream = nil
				elseif parsed_args[3] then
					config.messages.override.roundsBetweenStream = parsed_args[3]
				end
				sendPrivateMessage(playerId, "Stream reminders updated.")
			else
				sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
				return
			end
		elseif cmd == "!settime" then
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
	end
	
	----------------------------------------
	--The following are related to DedicatedLobby Plugin
	if cmd == "!reloadzua" then
		sendPrivateMessage(playerId, "Zua script has been reloaded.")
		DedicatedLobby.ReloadZua()
		return
	elseif cmd == "!changeplaylist" then
		if #parsed_args < 1 then
			sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
			return
		end
		
		if parsed_args[1] and tonumber(parsed_args[1]) <= 0 then
			sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
			return
		end
		
		DedicatedLobby.ChangePlaylist(tonumber(parsed_args[1]))
		sendPrivateMessage(playerId, "Playlist changed.")
	elseif cmd == "!shutdown" then
		if #parsed_args < 1 then
			sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
			return
		end
		
		if parsed_args[1] and parsed_args[1] == global.shutdownCode then
			sendChatMessage("Server Bot is being shutdown.")
			DedicatedLobby.Shutdown()
		end
	end
	-- End Admin Commands section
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
			if config.messages.override.roundsBetween then
				message = config.messages.override.roundsBetweenStream
			else
				message = config.messages.roundsBetweenStream[RoomService.GenerateRandomNumber(1, #config.messages.roundsBetweenStream)]
			end
			sendChatMessage(message, config.colors.roundsBetweenStream, hostName)
		end
	end

end
