CommandManager = {}

-- Lookup of command name -> command entry (aliases share the same entry)
CommandManager.Commands = {}
-- Command names in registration order, used for listing
CommandManager.Order = {}

-- Registers a command handler
-- names: a command name or a table of names/aliases, e.g. {"!coin", "coin?"}
-- handler: function(playerId, username, message, parsed_args, cmd)
-- options: { admin = true|false, help = "Help text shown by !help", module = "ModuleName", available = function(cmd) return true end }
-- available: extra on/off check, e.g. a module setting, off acts like a disabled command
-- A command with a module is only available while that module is enabled
function CommandManager.Register(names, handler, options)
	if type(names) == "string" then
		names = { names }
	end
	options = options or {}

	if type(handler) ~= "function" then
		Zua.LogError("Command handler is not a function for: " .. table.concat(names, ", "))
		return
	end

	local entry = {
		names = names,
		handler = handler,
		admin = options.admin == true,
		help = options.help,
		module = options.module,
		available = options.available,
		-- Always on, can't be disabled or listed in the Commands tab
		locked = options.locked == true
	}

	for _, name in ipairs(names) do
		name = string.lower(name)
		if CommandManager.Commands[name] then
			Zua.LogWarning("Command already registered, overwriting: " .. name)
		else
			table.insert(CommandManager.Order, name)
		end
		CommandManager.Commands[name] = entry
	end
end

-- Returns the command entry for a name, or nil
function CommandManager.Get(name)
	if not name then
		return nil
	end
	return CommandManager.Commands[string.lower(name)]
end

-- Runs a command if it exists, is enabled, and the player is allowed to use it
function CommandManager.Execute(cmd, playerId, username, message, parsed_args)
	local command = CommandManager.Get(cmd)
	if not command or not commandEnabled(cmd) then
		return false
	end
	if command.admin and not isAdmin(playerId) then
		return false
	end

	local success, err = pcall(command.handler, playerId, username, message, parsed_args, cmd)
	if not success then
		Zua.LogError("CRITICAL: Command failed '" .. cmd .. "'. Error: " .. tostring(err))
	end
	return true
end
