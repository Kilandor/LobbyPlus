local smConfig = config.modules.ServerMessage
local smState = global.modules.ServerMessage

function ServerMessage_OnLobbyTimer(time)
	if smState.paused then
		return
	end
	local tipChanged = false
	if smConfig.showTips and #smConfig.tips > 0 and time % smConfig.tipDuration == 0 and smConfig.message:find("{tip}", 1, true) then
		smState.tipIndex = (smState.tipIndex % #smConfig.tips) + 1
		tipChanged = true
	end
	if smConfig.updateOnTimer or tipChanged then
		ServerMessage_Refresh()
	end
end

function ServerMessage_OnRoundEnded()
	smState.paused = true
end

function ServerMessage_OnLevelLoaded()
	smState.paused = false
	if ModuleManager.IsEnabled("ServerMessage") then
		ServerMessage_Refresh()
	end
end
