-- Checks if a command even exists (is registered)
function commandExists(cmd)
	return CommandManager.Get(cmd) ~= nil
end

-- Checks if a command is enabled
-- Commands are on unless config.commands explicitly sets them to false,
-- they belong to a module that is disabled, or their own available check says no
function commandEnabled(cmd)
	local command = CommandManager.Get(cmd)
	if command and command.locked then
		return true
	end
	if command and not ModuleManager.IsEnabled(command.module) then
		return false
	end
	if command and command.available and not command.available(cmd) then
		return false
	end
	for _, group in pairs(config.commands) do
		if group[cmd] == false then
			return false
		end
	end
	return true
end

-- Enable or Disables a command
function commandToggle(cmd, status)
	local locked = CommandManager.Get(cmd)
	if locked and locked.locked then
		return false
	end
	local current
	for _, group in pairs(config.commands) do
		if group[cmd] ~= nil then current = group[cmd] end
	end
	if current ~= status and Settings_MarkDirty then
		Settings_MarkDirty()
	end
	for groupName, group in pairs(config.commands) do
		for key, _ in pairs(group) do
			if key == cmd then
				config.commands[groupName][key] = status
				return true
			end
		end
	end

	-- Registered but missing from config, add it to the matching group
	local command = CommandManager.Get(cmd)
	if command then
		local groupName = command.admin and "admin" or "public"
		config.commands[groupName] = config.commands[groupName] or {}
		config.commands[groupName][cmd] = status
		return true
	end
	return false
end

-- Builds a comma seperated list of commands
function listCommands(steamId)
	local publicCommands = {}
	local adminCommands = {}

	for _, cmd in ipairs(CommandManager.Order) do
		if commandEnabled(cmd) then
			if CommandManager.Get(cmd).admin then
				table.insert(adminCommands, cmd)
			else
				table.insert(publicCommands, cmd)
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
function getHelp(helpCmd, steamId)
	helpCmd = string.lower(helpCmd or "")
	local command = CommandManager.Get(helpCmd)

	if command and commandEnabled(helpCmd) and command.help then
		if not command.admin or isAdmin(steamId) then
			return command.help
		end
	end

	return "Invalid command, or no additional help."
end
