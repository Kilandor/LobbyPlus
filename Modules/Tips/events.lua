function Tips_OnLobbyTimer(time)
	if config.updateServerOnTimer and config.messages.enabled.server and not global.tips.disabled then
		setServerMessage(config.messages.server, 0)
		if global.time % config.tipDuration == 0 then
			global.tips.index = (global.tips.index % #config.messages.tips) + 1
		end
	end
end
