-- SOAP config window built from ModuleManager, SettingsManager and CommandManager
-- Control ids: "m|Module" module enabled, "c|!cmd" command toggle, "s|Group|key" setting
ConfigWindow = {
	id = "lobbyplus.config",
	-- Text edits fire on every keystroke, they are applied on the next lobby timer tick
	pending = {}
}

EventManager.Register("SOAP_OnEvent", "ConfigWindow_OnEvent")
EventManager.Register("RoomService_OnLobbyTimer", "ConfigWindow_FlushPending")

local function label(id, text)
	return { type = "text", id = "l|" .. id, value = text }
end

-- Builds the controls for one setting
local function settingControls(group, setting)
	local id = "s|" .. group .. "|" .. setting.key
	local value = SettingsManager.Get(group, setting.key)
	local text = setting.label
	local help = setting.help and label("h|" .. id, "    " .. setting.help)

	if setting.type == "bool" then
		return { { type = "checkbox", id = id, label = text, value = value == true }, help }
	end

	local control
	if setting.type == "int" then
		control = { type = "numeric", id = id, value = value or 0, min = setting.min or -100000, max = setting.max or 100000 }
	elseif setting.type == "number" then
		control = { type = "slider", id = id, value = value or 0, min = setting.min or 0, max = setting.max or 100 }
	elseif setting.type == "list" then
		local lines = {}
		for i, item in ipairs(value or {}) do
			lines[i] = tostring(item)
		end
		control = { type = "textedit", id = id, value = table.concat(lines, "\n"), multiline = true }
		text = text .. " (one per line)"
	else
		control = { type = "textedit", id = id, value = value or "" }
	end
	-- help may be nil, which ends the list early; control goes before it
	return { label(id, text), control, help }
end

local function addAll(target, items)
	for _, item in ipairs(items) do
		table.insert(target, item)
	end
end

local function settingsTab(group, tabLabel, moduleName)
	local children = {}
	if moduleName then
		local module = ModuleManager.Get(moduleName)
		table.insert(children, { type = "checkbox", id = "m|" .. moduleName, label = "Enabled", value = ModuleManager.IsEnabled(moduleName) })
		if module.description then
			table.insert(children, label("desc|" .. moduleName, module.description))
		end
	end
	local entry = SettingsManager.Groups[group]
	if entry then
		local sectionCount = 0
		for i, setting in ipairs(entry.list) do
			-- Settings before the first section still get a separator under the module header
			if setting.section or (i == 1 and moduleName) then
				sectionCount = sectionCount + 1
				table.insert(children, { type = "separator", id = "sep|" .. group .. "|" .. sectionCount, label = setting.section or "Settings" })
			end
			addAll(children, settingControls(group, setting))
		end
	end
	return { label = tabLabel, children = children }
end

local function commandsTab()
	local children = { label("cmdhelp", "Commands from a disabled module stay off regardless") }
	for _, cmd in ipairs(CommandManager.Order) do
		local command = CommandManager.Get(cmd)
		local enabled = true
		for _, group in pairs(config.commands) do
			if group[cmd] == false then enabled = false end
		end
		local text = cmd .. (command.admin and "  (admin)" or "")
		table.insert(children, { type = "checkbox", id = "c|" .. cmd, label = text, value = enabled })
	end
	return { label = "Commands", children = children }
end

-- Builds the window table for SOAP.LoadWindow
function ConfigWindow_Build()
	local tabs = { settingsTab("Core", "Core"), commandsTab() }
	-- Deprecated modules go last
	for _, deprecated in ipairs({ false, true }) do
		for _, name in ipairs(ModuleManager.Order) do
			local module = ModuleManager.Get(name)
			if module.deprecated == deprecated then
				table.insert(tabs, settingsTab(name, module.label, name))
			end
		end
	end
	return {
		id = ConfigWindow.id,
		title = "LobbyPlus Config",
		cursor = true,
		width = 1000,
		height = 700,
		controls = { { type = "tabs", id = "tabs", tabs = tabs } }
	}
end

-- Creates the window (closed), replacing an existing one so it shows current values
function ConfigWindow_Load()
	if not SOAP then
		return false
	end
	SOAP.Remove(ConfigWindow.id)
	local success, err = pcall(SOAP.LoadWindow, ConfigWindow_Build())
	if not success then
		Zua.LogError("Config window failed to load: " .. tostring(err))
	end
	return success
end

function ConfigWindow_Open()
	if ConfigWindow_Load() then
		SOAP.Open(ConfigWindow.id)
		return true
	end
	return false
end

function ConfigWindow_Remove()
	if SOAP then
		SOAP.Remove(ConfigWindow.id)
	end
end

-- Applies one setting and reports a failure locally
local function applySetting(group, key, value)
	local ok, err = SettingsManager.Set(group, key, value)
	if not ok then
		sendLocalMessage("Config: " .. err, "red")
	end
end

-- Splits multiline text into a list, skipping empty lines
local function splitLines(text)
	local items = {}
	for line in (text .. "\n"):gmatch("(.-)\r?\n") do
		if line:match("%S") then
			table.insert(items, line)
		end
	end
	return items
end

function ConfigWindow_OnEvent(windowId, controlId, eventType, value)
	if windowId ~= ConfigWindow.id then
		return
	end
	local kind, a, b = controlId:match("^(%a)|([^|]+)|?(.*)$")
	if kind == "m" then
		ModuleManager.SetEnabled(a, value == true)
	elseif kind == "c" then
		commandToggle(a, value == true)
	elseif kind == "s" then
		local entry = SettingsManager.Groups[a]
		local setting = entry and entry.byKey[b]
		if not setting then
			return
		end
		if eventType == "TextChanged" then
			if setting.type == "list" then
				value = splitLines(value)
			end
			ConfigWindow.pending[controlId] = { group = a, key = b, value = value }
		else
			applySetting(a, b, value)
		end
	end
end

-- Applies text edits collected since the last tick
function ConfigWindow_FlushPending()
	local pending = ConfigWindow.pending
	ConfigWindow.pending = {}
	for _, change in pairs(pending) do
		applySetting(change.group, change.key, change.value)
	end
end
