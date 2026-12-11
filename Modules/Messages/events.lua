local msgConfig = config.modules.Messages
local msgState = global.modules.Messages

--When a player joins the game, we send them a personalized private welcome message.
function Messages_OnPlayerJoined(player)
	local welcome = msgConfig.welcome
	local message = welcome.enabled and Messages_Pick(welcome)
	if message then
		--local chatColor = RoomServiceUtils.ColorToHex(player.chatColor)
		local username = "<color=" .. welcome.userColor .. "><b><i>" .. player.GetTaggedUsername() .. "</i></b></color>"
		sendPrivateMessage(player.SteamID, formatByIndex(message, username), welcome.color)
	end
end

function Messages_OnRoundEnded()
	Messages_Send(msgConfig.roundEnd)
end

function Messages_OnLobbyTimer(time)
	local warning = msgConfig.roundEndWarning
	local endWarningTime
	if warning.useAT then
		endWarningTime = global.level.authorTime
	else
		endWarningTime = warning.time
	end
	if time == endWarningTime then
		Messages_Send(warning)
	end
	
	if (global.level.authorTime + msgConfig.reset.extraTime) == time then
		Messages_Send(msgConfig.reset)
	end
end

-- Handles round related reminders
function Messages_OnLevelLoaded()
	msgState.roundCounter = msgState.roundCounter + 1
	local reminder = msgConfig.reminder
	local stream = msgConfig.streamReminder
	if reminder.enabled and msgState.roundCounter % reminder.every == 2 then
		Messages_Send(reminder)
	elseif stream.enabled and msgState.roundCounter % stream.every == 0 then
		Messages_Send(stream)
	end
end
