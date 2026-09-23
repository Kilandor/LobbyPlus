local smConfig = config.modules.ServerMessage
local smState = global.modules.ServerMessage

----------------------------------------
-- Shows the current server message (or the override), removes it if the module is disabled
function ServerMessage_Refresh()
	if not ModuleManager.IsEnabled("ServerMessage") then
		RoomService.RemoveServerMessage()
		return
	end
	if smState.override then
		setServerMessage(smState.override.message, 0, smState.override.params)
		return
	end
	local params = {
		tip = smConfig.showTips and smConfig.tips[smState.tipIndex] or "",
		tip_timer = global.time % smConfig.tipDuration
	}
	setServerMessage(smConfig.message, 0, params)
end

----------------------------------------
-- Temporarily replaces the server message, e.g. while a vote runs
-- Call again to update its params, ServerMessage_ClearOverride to go back
function ServerMessage_SetOverride(message, params)
	smState.override = { message = message, params = params }
	ServerMessage_Refresh()
end

function ServerMessage_ClearOverride()
	if not smState.override then
		return
	end
	smState.override = nil
	ServerMessage_Refresh()
end
