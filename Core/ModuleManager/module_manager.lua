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
--   deprecated = true|false (listed last in the config window),
--   onEnable = function() end, -- applies the module's settings: on script load and when turned on at runtime
--   onDisable = function() end -- undoes them: on script unload and when turned off at runtime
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
		deprecated = options.deprecated == true,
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
	if Settings_MarkDirty then
		Settings_MarkDirty()
	end

	ModuleManager.CallHook(name, enabled and "onEnable" or "onDisable")
	return true
end

-- Calls a module's onEnable/onDisable safely
function ModuleManager.CallHook(name, hook)
	local callback = ModuleManager.Modules[name][hook]
	if not callback then
		return
	end
	local success, err = pcall(callback)
	if not success then
		Zua.LogError("CRITICAL: Module " .. hook .. " failed for '" .. name .. "'. Error: " .. tostring(err))
	end
end

-- Called on script load, runs onEnable for every enabled module
function ModuleManager.Startup()
	for _, name in ipairs(ModuleManager.Order) do
		if ModuleManager.IsEnabled(name) then
			ModuleManager.CallHook(name, "onEnable")
		end
	end
end

-- Called on script unload, runs onDisable for every enabled module (reverse order)
-- Does not change the enabled setting
function ModuleManager.Shutdown()
	for i = #ModuleManager.Order, 1, -1 do
		local name = ModuleManager.Order[i]
		if ModuleManager.IsEnabled(name) then
			ModuleManager.CallHook(name, "onDisable")
		end
	end
end
