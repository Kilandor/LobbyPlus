-- Checks if a command even exists
function commandExists(cmd)
	for _, group in pairs(config.commands) do
		for key, _ in pairs(group) do
			if key == cmd then
				return true
			end
		end
	end
	return false
end

-- Checks if a command is enabled
function commandEnabled(cmd)
	for _, group in pairs(config.commands) do
		if group[cmd] then
			return true
		end
	end
	return false
end

-- Enable or Disables a command
function commandToggle(cmd, status)
	for groupName, group in pairs(config.commands) do
		for key, _ in pairs(group) do
			if key == cmd then
				config.commands[groupName][key] = status
				return true
			end
		end
	end
	return false
end

-- Builds a comma seperated list of commands
function listCommands(steamId)
	local publicCommands = {}
	local adminCommands = {}
	
	for groupName, group in pairs(config.commands) do
		for cmd, isEnabled in pairs(group) do
			if isEnabled then
				if groupName == "public" then
					table.insert(publicCommands, cmd)
				elseif groupName == "admin" then
					table.insert(adminCommands, cmd)
				end
			end
		end
	end
	
	local publicString = "Commands: " .. table.concat(publicCommands, ", ")
	local adminString = ""
	
	if isAdmin(steamId) then
		adminString = "\nAdmin: " .. table.concat(adminCommands, ", ")
	end
	
	return publicString .. adminString
end

-- Attempts to get detailed help for a specific command
function getHelp(helpCmd, steamId, type)
	helpCmd = string.lower(helpCmd)
	if type == nil then
		for groupName, group in pairs(config.commands) do
			for cmd, isEnabled in pairs(group) do
				if helpCmd == cmd and isEnabled then
					if groupName == "public" then
						return config.command_help[groupName][cmd]
					elseif groupName == "admin" and isAdmin(steamId) then
						return config.command_help[groupName][cmd]
					end
				end
			end
		end
	else
		if config.commands[type][helpCmd] then
			if type == "public" then
				return config.command_help[type][helpCmd]
			elseif type == "admin" and isAdmin(steamId) then
				return config.command_help[type][helpCmd]
			end
		end
	end
	
	return "Invalid command, or no additional help."
end
