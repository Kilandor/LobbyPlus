----------------------------------------
-- Helper function: Calculates the medal time display for an entry
function getMedalTime(time)
	local convertedTime = RoomService.SecondsToTime(time, 3)
	if time < config.level.current.TimeAuthor then
		return convertedTime .. " <#be33ffff>AT</color>"
	elseif time < config.level.current.TimeGold then
		return convertedTime .. " <#FFD700ff>G </color>"
	elseif time < config.level.current.TimeSilver then
		return convertedTime .. " <#C0C0C0ff>S </color>"
	elseif time < config.level.current.TimeBronze then
		return convertedTime .. " <#CD7F32ff>B </color>"
	else
		return convertedTime .. " <#000000ff>X </color>"
	end
end

-- Returns only the medal abbreviation (AT, G, S, B, X)
function getMedalOnly(time)
	if time < config.level.current.TimeAuthor then
		return "<#be33ffff>AT</color>"
	elseif time < config.level.current.TimeGold then
		return "<#FFD700ff>G </color>"
	elseif time < config.level.current.TimeSilver then
		return "<#C0C0C0ff>S </color>"
	elseif time < config.level.current.TimeBronze then
		return "<#CD7F32ff>B </color>"
	else
		return "<#000000ff>X </color>"
	end
end
