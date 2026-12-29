-- Saves settings, module and command toggles through RoomService storage
-- "settings" holds the current setup, loaded on start and saved after changes
-- "presets" holds named copies, { [name] = snapshot }
Storage = {
	settingsFile = "lobbyplus_settings",
	presetsFile = "lobbyplus_presets",
	version = 1,
	-- Preset the running config came from, nil for none
	-- modified is set once anything changes after loading or saving it
	preset = nil,
	-- Changes made while importing don't mark the preset modified
	importing = false
}

EventManager.Register("RoomService_OnLobbyTimer", "Storage_OnLobbyTimer")

-- RoomService versions without SaveData/LoadData just don't persist
function Storage_Available()
	return RoomService.SaveData ~= nil and RoomService.LoadData ~= nil
end

----------------------------------------
-- Snapshot of every setting plus module and command toggles
function Settings_Export()
	local data = { version = Storage.version, settings = {}, modules = {}, commands = {} }
	for _, group in ipairs(SettingsManager.Order) do
		local values = {}
		for _, setting in ipairs(SettingsManager.Groups[group].list) do
			local value = SettingsManager.Get(group, setting.key)
			-- Copy lists so the snapshot doesn't change with the config
			if type(value) == "table" then
				local copy = {}
				for i, item in ipairs(value) do
					copy[i] = item
				end
				value = copy
			end
			if value ~= nil then
				values[setting.key] = value
			end
		end
		data.settings[group] = values
	end
	for _, name in ipairs(ModuleManager.Order) do
		data.modules[name] = ModuleManager.IsEnabled(name)
	end
	-- Every registered command, not only the ones listed in config.commands
	for _, cmd in ipairs(CommandManager.Order) do
		if not CommandManager.Get(cmd).locked then
			local enabled = true
			for _, group in pairs(config.commands) do
				if group[cmd] == false then
					enabled = false
				end
			end
			data.commands[cmd] = enabled
		end
	end
	return data
end

-- Applies a snapshot, unknown or invalid entries are skipped
-- silent: skip onChange and module hooks (on load, before ModuleManager.Startup)
-- Returns the number of skipped entries
function Settings_Import(data, silent)
	local skipped = 0
	if type(data) ~= "table" then
		return 1
	end
	Storage.importing = true
	for group, values in pairs(data.settings or {}) do
		local entry = SettingsManager.Groups[group]
		for key, value in pairs(values) do
			local setting = entry and entry.byKey[key]
			-- JSON can't tell an empty list from an empty object
			if setting and setting.type == "list" and type(value) == "table" and next(value) == nil then
				value = {}
			end
			-- Never customized, move on to the current default
			for _, old in ipairs(setting and setting.oldDefaults or {}) do
				if value == old and Storage.defaults then
					value = Storage.defaults.settings[group][key]
					break
				end
			end
			if not setting or not SettingsManager.Set(group, key, value, silent) then
				skipped = skipped + 1
			end
		end
	end
	for name, enabled in pairs(data.modules or {}) do
		if not ModuleManager.Get(name) then
			skipped = skipped + 1
		elseif silent then
			config.modules[name].enabled = enabled == true
		else
			ModuleManager.SetEnabled(name, enabled == true)
		end
	end
	for cmd, enabled in pairs(data.commands or {}) do
		if CommandManager.Get(cmd) then
			commandToggle(cmd, enabled == true)
		else
			skipped = skipped + 1
		end
	end
	Storage.importing = false
	return skipped
end

-- LoadData result as a table, anything else (missing file, userdata) is nil
function Storage_Load(name)
	local data = RoomService.LoadData(name)
	if type(data) ~= "table" then
		if data ~= nil then
			Zua.LogWarning("Storage: LoadData('" .. name .. "') returned " .. type(data) .. ", expected a table")
		end
		return nil
	end
	return data
end

----------------------------------------
function Settings_Save()
	if not Storage_Available() then
		return false
	end
	local data = Settings_Export()
	data.preset = Storage.preset
	local saved = RoomService.SaveData(Storage.settingsFile, data)
	-- A failed save stays dirty and is tried again on the next tick
	if saved then
		Storage.dirty = false
	end
	return saved
end

-- Loads saved settings over the defaults in the config files
function Settings_Load()
	-- The config file values, kept for Load defaults
	Storage.defaults = Settings_Export()
	if not Storage_Available() then
		return false
	end
	local data = Storage_Load(Storage.settingsFile)
	if not data then
		return false
	end
	local skipped = Settings_Import(data, true)
	if type(data.preset) == "table" and type(data.preset.name) == "string" then
		Storage.preset = { name = data.preset.name, modified = data.preset.modified == true }
	end
	if skipped > 0 then
		Zua.LogWarning("Settings: skipped " .. skipped .. " unknown or invalid entries")
	end
	Storage.dirty = false
	return true
end

-- Changes are saved on the next lobby timer tick, so typing saves once
function Settings_MarkDirty()
	Storage.dirty = true
	if Storage.preset and not Storage.importing and not Storage.preset.modified then
		Storage.preset.modified = true
		Presets_OnCurrentChanged()
	end
end

-- "name", "name (modified)" or "none"
function Presets_CurrentLabel()
	local preset = Storage.preset
	if not preset then
		return "none"
	end
	return preset.name .. (preset.modified and " (modified)" or "")
end

-- Sets the current preset and saves it with the settings
function Presets_SetCurrent(name)
	Storage.preset = name and { name = name, modified = false } or nil
	Storage.dirty = true
	Presets_OnCurrentChanged()
end

function Presets_OnCurrentChanged()
	if ConfigWindow_UpdatePresetLabel then
		ConfigWindow_UpdatePresetLabel()
	end
end

function Storage_OnLobbyTimer()
	if Storage.dirty then
		Settings_Save()
	end
end

----------------------------------------
-- Presets

function Presets_All()
	if not Storage_Available() then
		return {}
	end
	return Storage_Load(Storage.presetsFile) or {}
end

-- Preset names sorted for display
function Presets_Names()
	local names = {}
	for name, _ in pairs(Presets_All()) do
		table.insert(names, name)
	end
	table.sort(names, function(a, b) return a:lower() < b:lower() end)
	return names
end

-- "|" is the config window id separator, so it can't be in a name
function Presets_CleanName(name)
	name = tostring(name or ""):gsub("|", ""):match("^%s*(.-)%s*$")
	return name
end

function Presets_Save(name)
	name = Presets_CleanName(name)
	if name == "" or not Storage_Available() then
		return false
	end
	local presets = Presets_All()
	presets[name] = Settings_Export()
	if not RoomService.SaveData(Storage.presetsFile, presets) then
		return false
	end
	Presets_SetCurrent(name)
	return true
end

-- Puts back the values the script ships with, clears the current preset
function Settings_LoadDefaults()
	if not Storage.defaults then
		return false
	end
	Settings_Import(Storage.defaults, false)
	Presets_SetCurrent(nil)
	return true
end

-- Adds the shipped value for everything a snapshot doesn't have, e.g. settings newer than the preset
function Settings_FillMissing(data)
	local defaults = Storage.defaults
	if type(data) ~= "table" or not defaults then
		return
	end
	local function fill(target, source)
		for key, value in pairs(source) do
			if target[key] == nil then
				target[key] = value
			end
		end
		return target
	end
	data.settings = data.settings or {}
	for group, values in pairs(defaults.settings) do
		data.settings[group] = fill(data.settings[group] or {}, values)
	end
	data.modules = fill(data.modules or {}, defaults.modules)
	data.commands = fill(data.commands or {}, defaults.commands)
end

-- Returns true and the skipped count, or false if the preset doesn't exist
function Presets_Load(name)
	local data = Presets_All()[name]
	if not data then
		return false
	end
	Settings_FillMissing(data)
	local skipped = Settings_Import(data, false)
	Presets_SetCurrent(name)
	return true, skipped
end

function Presets_Delete(name)
	local presets = Presets_All()
	if presets[name] == nil then
		return false
	end
	presets[name] = nil
	if not RoomService.SaveData(Storage.presetsFile, presets) then
		return false
	end
	if Storage.preset and Storage.preset.name == name then
		Presets_SetCurrent(nil)
	end
	return true
end
