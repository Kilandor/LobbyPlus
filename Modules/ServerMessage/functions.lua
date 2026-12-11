local smConfig = config.modules.ServerMessage
local smState = global.modules.ServerMessage

----------------------------------------
-- Shows the current server message (or the override), removes it if the module is disabled
function ServerMessage_Refresh()
	-- Round end: the message can error if changed now, the next level load refreshes it
	if smState.paused then
		return
	end
	if not ModuleManager.IsEnabled("ServerMessage") then
		RoomService.RemoveServerMessage()
		return
	end
	local override = smState.override
	if override and not override.append then
		setServerMessage(override.message, 0, override.params)
		return
	end
	local params = {
		tip = smConfig.showTips and smConfig.tips[smState.tipIndex] or "",
		tip_timer = global.time % smConfig.tipDuration
	}
	local message = smConfig.message
	local collabLine = Streamer_ServerMessageLine(message)
	if collabLine then
		message = message .. "<br>" .. collabLine
	end
	if override then
		-- Added below the normal message, its placeholders win
		for k, v in pairs(override.params or {}) do
			params[k] = v
		end
		message = message .. "<br>" .. override.message
	end
	setServerMessage(message, 0, params)
end

----------------------------------------
-- Temporarily replaces the server message, e.g. while a vote runs
-- append: add it below the normal message instead of replacing it
-- Call again to update its params, ServerMessage_ClearOverride to go back
function ServerMessage_SetOverride(message, params, append)
	smState.override = { message = message, params = params, append = append == true }
	ServerMessage_Refresh()
end

function ServerMessage_ClearOverride()
	if not smState.override then
		return
	end
	smState.override = nil
	ServerMessage_Refresh()
end
