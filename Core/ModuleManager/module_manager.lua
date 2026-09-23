-- Managers are globals so files loaded earlier in the combined file can reference them
ModuleManager = {}

-- Lookup of module name -> module entry
ModuleManager.Modules = {}
-- Module names in registration order, used for listing (e.g. GUI tabs)
ModuleManager.Order = {}

-- Registers a module and creates its config/state tables
-- name: unique module name, used for config.modules.<name> and global.modules.<name>
-- options: {
--   label = "Display name",
--   description = "Short description",
--   enabled = true|false (default true),
--   onEnable = function() end, -- called when the module is turned on at runtime
--   onDisable = function() end -- called when the module is turned off at runtime
-- }
-- Returns the module's config table and state table
function ModuleManager.Register(name, options)
	options = options or {}

	if ModuleManager.Modules[name] then
		Zua.LogWarning("Module already registered: " .. name)
	else
		table.insert(ModuleManager.Order, name)
	end

	ModuleManager.Modules[name] = {
		name = name,
		label = options.label or name,
		description = options.description,
		onEnable = options.onEnable,
		onDisable = options.onDisable
	}

	config.modules[name] = config.modules[name] or {}
	global.modules[name] = global.modules[name] or {}
	if config.modules[name].enabled == nil then
		config.modules[name].enabled = options.enabled ~= false
	end

	return config.modules[name], global.modules[name]
end

-- Returns the module entry for a name, or nil
function ModuleManager.Get(name)
	return ModuleManager.Modules[name]
end

-- Checks if a module is enabled
-- Anything not tied to a registered module (nil or unknown name) counts as enabled
function ModuleManager.IsEnabled(name)
	if not name or not ModuleManager.Modules[name] then
		return true
	end
	return config.modules[name].enabled ~= false
end

-- Turns a module on or off at runtime, calling its onEnable/onDisable
function ModuleManager.SetEnabled(name, enabled)
	local module = ModuleManager.Modules[name]
	if not module then
		Zua.LogWarning("Unknown module: " .. tostring(name))
		return false
	end

	enabled = enabled == true
	if config.modules[name].enabled == enabled then
		return true
	end
	config.modules[name].enabled = enabled

	local callback = enabled and module.onEnable or module.onDisable
	if callback then
		local success, err = pcall(callback)
		if not success then
			Zua.LogError("CRITICAL: Module " .. (enabled and "onEnable" or "onDisable") .. " failed for '" .. name .. "'. Error: " .. tostring(err))
		end
	end
	return true
end
