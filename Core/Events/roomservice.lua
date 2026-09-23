----------------------------------------
-- Called when a player sets a time for the first time or improves their time.
function RoomService_OnPlayerSetTime(playerTime)
	EventManager.Invoke("RoomService_OnPlayerSetTime", playerTime)

end

----------------------------------------
--Called each time the lobby timer changes. Use this for timed events.
function RoomService_OnLobbyTimer(time)
	--Simply stores the round time so it can be used anywhere (set before Invoke so listeners see the current time)
	global.time = time
	EventManager.Invoke("RoomService_OnLobbyTimer", time)
	
	local endWarningTime
	if config.round.endWarningUseAT then
		endWarningTime = config.level.authorTime
	else
		endWarningTime = config.round.endWarningTime
	end
	
	if config.messages.enabled.roundEndWarning and time == endWarningTime then
		sendChatMessage(
				config.messages.roundEndWarning[RoomService.GenerateRandomNumber(1, #config.messages.roundEndWarning)],
				config.colors.roundEndWarning)
	end
	if config.messages.enabled.reset and (config.level.authorTime + config.round.authorTimeExtra) == time then
		sendChatMessage(config.messages.reset[RoomService.GenerateRandomNumber(1, #config.messages.reset)],
				config.colors.reset)
	end
	
	if global.voting.inProgress then
		if global.voting.voteEnds > 0 then
			global.voting.voteEnds = global.voting.voteEnds - 1
			handleVotingMessage(config.messages.server_voting_playlist, true, 0)
			--elseif checkVoteResult() or global.voting.voteEnds <= 0 then
		else
			local voteResult = checkVoteResult()
			if voteResult then
				DedicatedLobby.ChangePlaylist(global.voting.playlistIndex)
			end
			handleVotingMessage(config.messages.voting_ended, false)
			global.voting.cooldown = config.voting.playlistCooldown
			resetVoting()
			setServerMessage(config.messages.server, 0)
		end
	end
	if global.voting.cooldown > 0 then
		global.voting.cooldown = global.voting.cooldown - 1
	end

end
