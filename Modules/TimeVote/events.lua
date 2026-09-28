local tvConfig = config.modules.TimeVote
local tvState = global.modules.TimeVote

function TimeVote_OnLevelLoaded()
	TimeVote_Stop()
	tvState.done = false
	tvState.startAt = TimeVote_StartAt()
end

function TimeVote_OnLobbyTimer(time)
	if VoteManager.Get("TimeVote") then
		-- The round time was raised above the vote, e.g. by an admin
		if time > tvState.startAt + 1 then
			VoteManager.Cancel("TimeVote")
		end
		return
	end
	if tvState.resultTicks > 0 then
		tvState.resultTicks = tvState.resultTicks - 1
		if tvState.resultTicks == 0 then
			ServerMessage_ClearOverride()
		end
	end
	if not tvState.done and tvState.startAt > 0 and time <= tvState.startAt and time > tvConfig.closeAt then
		TimeVote_Start(time)
	end
end
