-- SteamID64 of the player running the script, nil if RoomService can't tell
function getLocalSteamID()
	if not RoomService.GetLocalSteamID then
		return nil
	end
	local ok, id = pcall(RoomService.GetLocalSteamID)
	if not ok or id == nil or id == "" then
		return nil
	end
	return tostring(id)
end

-- Checks if the player is the one running the script
function isHost(steamId)
	local localId = getLocalSteamID()
	return localId ~= nil and localId == tostring(steamId)
end

-- Adds the local SteamID when the admin list is empty, so someone can always use admin commands
-- Needs a RoomService version with GetLocalSteamID
function Admins_FillEmpty()
	if #config.adminList > 0 then
		return
	end
	local id = getLocalSteamID()
	if id then
		SettingsManager.Set("Core", "adminList", { id })
	end
end

-- Checks if the player is an admin, the host always is
function isAdmin(steamId)
	if isHost(steamId) then
		return true
	end
	for _, adminID in pairs(config.adminList) do
		if adminID == steamId then
			return true
		end
	end
	return false
end

-- Allows the power of string formatting to use %1 to order how you want
function formatByIndex(fmt, ...)
	local args = { ... }
	return (fmt:gsub("%%(%d+)", function(index)
		return tostring(args[tonumber(index)])
	end))
end

-- Allows string formatting using keywords like {playlist_count}
function formatByKey(fmt, replacements)
	return (fmt:gsub("{([%w_]+)}", function(key)
		local value = replacements[key]
		if value ~= nil then
			return tostring(value)
		end
		return "{" .. key .. "}" -- Key not found, keep the original placeholder
	end))
end

-- Merges 'source' table into 'destination' table
-- Overwrites keys in destination if they exist in source
function mergeTables(destination, source)
	for key, value in pairs(source) do
		destination[key] = value
	end
	return destination
end


function seconds_to_human_readable(total_seconds)
	local hours = math.floor(total_seconds / 3600)
	local minutes = math.floor((total_seconds % 3600) / 60)
	local seconds = total_seconds % 60
	
	if hours > 0 then
		-- Format as HH:MM:SS with padding
		return string.format("%d:%02d:%02d", hours, minutes, seconds)
	elseif minutes > 0 then
		-- Format as MM:SS with padding
		return string.format("%d:%02d", minutes, seconds)
	else
		-- Format as "X seconds" (no padding, includes 0 seconds)
		return seconds .. " seconds"
	end
end

-- Converts a string response to a true/false boolean
function toBoolean(val)
	if type(val) == "boolean" then
		return val
	end
	
	if type(val) == "string" then
		val = val:lower()
		return val == "true" or val == "1" or val == "yes" or val == "on"
	end
	
	return false
end

