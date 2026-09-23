local tipsConfig = config.modules.Tips
local tipsState = global.modules.Tips

function Tips_OnLobbyTimer(time)
	-- Keep {tip} and {tip_timer} current for the server message
	global.serverMessageParams.tip = tipsConfig.messages[tipsState.index]
	global.serverMessageParams.tip_timer = time % tipsConfig.duration
	
	if config.updateServerOnTimer and config.messages.enabled.server and not tipsState.disabled then
		setServerMessage(config.messages.server, 0)
		if time % tipsConfig.duration == 0 then
			tipsState.index = (tipsState.index % #tipsConfig.messages) + 1
		end
	end
end

function Tips_OnRoundEnded()
	tipsState.disabled = true
end

function Tips_OnLevelLoaded()
	tipsState.disabled = false
end
