-- Checks if the player is an admin
function isAdmin(steamId)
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
		return tostring(replacements[key]) or "{" .. key .. "}" -- Return the replacement value or an empty string if not found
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

--[[ Allows string formatting using keywords like {playlist_count}
function formatByKey(fmt, replacements)
    return (fmt:gsub("{([%w_]+)}", function(key)
        local value = replacements[key] -- Attempt to get the value
        if value ~= nil then -- If the key is found (value is not nil)
            return tostring(value) -- Return the string representation of the value
        else
            return "{" .. key .. "}" -- Key not found, return the original placeholder
        end
    end))
end
]]--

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

--debugging function
function tableToString(tbl, indent)
	indent = indent or 0
	local str = string.rep("  ", indent) .. "{\n"
	for k, v in pairs(tbl) do
		local key = type(k) == "string" and string.format("%q", k) or "[" .. tostring(k) .. "]"
		if type(v) == "table" then
			str = str .. string.rep("  ", indent + 1) .. key .. " = " .. tableToString(v, indent + 1) .. ",\n"
		else
			local value = type(v) == "string" and string.format("%q", v) or tostring(v)
			str = str .. string.rep("  ", indent + 1) .. key .. " = " .. value .. ",\n"
		end
	end
	str = str .. string.rep("  ", indent) .. "}"
	return str
end
