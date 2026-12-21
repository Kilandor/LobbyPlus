local tvConfig = config.modules.TimeVote
local tvState = global.modules.TimeVote

function TimeVote_OnLevelLoaded()
	TimeVote_Stop()
	TimeVote_Setup()
end

function TimeVote_OnLobbyTimer(time)
	if VoteManager.Get("TimeVote") then
		-- The round time was raised above the vote, e.g. by an admin, or every option was turned off
		if time > tvState.startAt + 1 or #TimeVote_Options() == 0 then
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
	if not tvState.done and tvState.startAt > 0 and time <= tvState.startAt and time > tvConfig.closeAt and #TimeVote_Options() > 0 then
		TimeVote_Start(time)
	end
end
