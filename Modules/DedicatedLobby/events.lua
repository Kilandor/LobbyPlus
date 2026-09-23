local dlConfig = config.modules.DedicatedLobby
local dlState = global.modules.DedicatedLobby

function DedicatedLobby_OnLobbyTimer(time)
	if dlState.inProgress then
		if dlState.voteEnds > 0 then
			dlState.voteEnds = dlState.voteEnds - 1
			DedicatedLobby_ShowProgress()
		else
			if DedicatedLobby_CheckVoteResult() then
				DedicatedLobby.ChangePlaylist(dlState.playlistIndex)
			end
			DedicatedLobby_SendResult()
			DedicatedLobby_ResetVoting()
			dlState.cooldown = dlConfig.playlistCooldown
		end
	end
	if dlState.cooldown > 0 then
		dlState.cooldown = dlState.cooldown - 1
	end
end
