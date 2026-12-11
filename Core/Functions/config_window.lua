-- SOAP config window built from ModuleManager, SettingsManager and CommandManager
-- Control ids: "m|Module" module enabled, "c|!cmd" command toggle, "s|Group|key" setting
-- "t|Group|part" color tag helper, "p|Group|key" preview button
-- "g|part" gradient helper, "P|action|name" presets
ConfigWindow = {
	id = "lobbyplus.config",
	-- Text edits fire on every keystroke, they are applied on the next lobby timer tick
	pending = {},
	-- Color picked in the color tag helpers
	tagHex = "#ffffff",
	-- Tabs that get a color tag helper, true puts it below Enabled
	-- a setting key puts it right before that setting's section
	tagHelperGroups = { Messages = true, ServerMessage = true, TimeVote = "votingMessage" },
	-- Core tab gradient helper
	gradient = { from = "#69f8ff", to = "#51fb65", text = "LobbyPlus" },
	-- Name typed in the presets section
	presetName = "",
	-- Rebuild the window on the next tick, it can't be replaced from inside its own event
	reopen = false
}

EventManager.Register("SOAP_OnEvent", "ConfigWindow_OnEvent")
EventManager.Register("RoomService_OnLobbyTimer", "ConfigWindow_FlushPending")

-- Layout sizes, window is 1000 wide
local LABEL_WIDTH = 280
local CONTROL_WIDTH = 660
local LIST_HEIGHT = 110
local ROW_SPACING = 4

local function label(id, text, tooltip)
	return { type = "text", id = "l|" .. id, value = text, width = LABEL_WIDTH, tooltip = tooltip }
end

local function spacing(id, size)
	return { type = "spacing", id = "sp|" .. id, size = size or ROW_SPACING }
end

-- A label | control row, like a C# LabeledRow
local function row(id, text, control, tooltip)
	control.tooltip = tooltip
	return { type = "horizontal", id = "r|" .. id, children = { label(id, text, tooltip), control } }
end

-- Adds a button to a row with a gap before it
local BUTTON_GAP = 8
local function addButton(r, button)
	table.insert(r.children, spacing(button.id, BUTTON_GAP))
	table.insert(r.children, button)
end

-- "#rrggbb" or "#rrggbbaa" -> { r, g, b, a } in 0..1
-- 0..1 because SOAP treats any value above 1 as 0..255, which a dark color would not trip
function hexToColor(hex)
	local r, g, b, a = tostring(hex or ""):match("^#(%x%x)(%x%x)(%x%x)(%x?%x?)$")
	if not r then
		return { r = 1, g = 1, b = 1, a = 1 }
	end
	return {
		r = tonumber(r, 16) / 255,
		g = tonumber(g, 16) / 255,
		b = tonumber(b, 16) / 255,
		a = a ~= "" and tonumber(a, 16) / 255 or 1
	}
end

-- SOAP color value -> "#rrggbb" ("#rrggbbaa" when not fully opaque)
-- Accepts a hex string, a table or a Unity Color with r/g/b/a fields in 0..1
function colorToHex(color)
	if type(color) == "string" then
		local hex = color:match("^#?(%x+)$")
		return hex and ("#" .. hex:lower()) or nil
	end
	local ok, r, g, b, a = pcall(function() return color.r, color.g, color.b, color.a end)
	if not ok or type(r) ~= "number" then
		return nil
	end
	local function byte(v)
		return math.floor(math.max(0, math.min(1, v)) * 255 + 0.5)
	end
	local hex = string.format("#%02x%02x%02x", byte(r), byte(g), byte(b))
	if a and a < 1 then
		hex = hex .. string.format("%02x", byte(a))
	end
	return hex
end

-- Builds the controls for one setting
local function settingControls(group, setting)
	local id = "s|" .. group .. "|" .. setting.key
	local value = SettingsManager.Get(group, setting.key)
	local help = setting.help

	if setting.type == "bool" then
		return { row(id, setting.label, { type = "checkbox", id = id, label = "", value = value == true }, help), spacing(id) }
	elseif setting.type == "int" or setting.type == "number" then
		-- min and max together make SOAP draw a slider; otherwise a plain number field
		-- SettingsManager still enforces a single min or max
		local control = { type = "numeric", id = id, value = value or 0, float = setting.type == "number", width = 200 }
		if setting.min and setting.max then
			control.min = setting.min
			control.max = setting.max
		end
		return { row(id, setting.label, control, help), spacing(id) }
	elseif setting.type == "color" then
		-- Picker plus a hex box ("x|..."), linked both ways with SOAP.Set, either one saves
		local r = row(id, setting.label, { type = "coloredit", id = id, value = hexToColor(value), width = 480 }, help)
		table.insert(r.children, { type = "textedit", id = "x" .. id:sub(2), value = value or "", hint = "#rrggbb", width = 160, tooltip = "Hex, paste or type a color" })
		return { r, spacing(id) }
	elseif setting.type == "list" then
		local lines = {}
		for i, item in ipairs(value or {}) do
			lines[i] = tostring(item)
		end
		local tooltip = (help and (help .. "\n") or "") .. "One entry per line"
		return {
			row(id, setting.label, { type = "textedit", id = id, value = table.concat(lines, "\n"), multiline = true, width = CONTROL_WIDTH, height = setting.height or LIST_HEIGHT }, tooltip),
			spacing(id)
		}
	end
	local control = { type = "textedit", id = id, value = value or "", width = CONTROL_WIDTH }
	if setting.multiline then
		control.multiline = true
		control.height = setting.height or LIST_HEIGHT
	end
	return { row(id, setting.label, control, help), spacing(id) }
end

-- Lists what each placeholder in a setting is replaced with
local function placeholderHelp(id, placeholders)
	local lines = {}
	for _, p in ipairs(placeholders) do
		table.insert(lines, p[1] .. "  -  " .. p[2])
	end
	return { row(id .. "|ph", "Placeholders", { type = "text", id = "ph|" .. id, value = table.concat(lines, "\n") }), spacing(id .. "|ph") }
end

local function addAll(target, items)
	for _, item in ipairs(items) do
		table.insert(target, item)
	end
end

-- Pick or type a color, copy the <color=#...> text into any text setting
local function tagHelper(group)
	local t = "t|" .. group .. "|"
	local tag = "<color=" .. ConfigWindow.tagHex .. ">"
	local pick = row(t .. "pick", "Color", { type = "coloredit", id = t .. "pick", value = hexToColor(ConfigWindow.tagHex), width = 480 }, "Pick a color or type its hex")
	table.insert(pick.children, { type = "textedit", id = t .. "hex", value = ConfigWindow.tagHex, hint = "#rrggbb", width = 160 })
	return {
		{ type = "separator", id = "sep|tag|" .. group, label = "Color tag helper" },
		pick,
		spacing(t .. "pick"),
		row(t .. "tag", "Tag", { type = "textedit", id = t .. "tag", value = tag, width = 480 }, "Select and copy (Ctrl+C) into a text setting, close it with </color>"),
		spacing(t .. "tag", 8)
	}
end

-- Colors each character of text on a gradient between two hex colors, spaces stay plain
function gradientText(text, fromHex, toHex)
	local from, to = hexToColor(fromHex), hexToColor(toHex)
	local chars = {}
	-- UTF-8 aware, one entry per character
	for ch in tostring(text or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
		table.insert(chars, ch)
	end
	local out = {}
	for i, ch in ipairs(chars) do
		if ch:match("^%s$") then
			table.insert(out, ch)
		else
			local t = #chars > 1 and (i - 1) / (#chars - 1) or 0
			local hex = colorToHex({
				r = from.r + (to.r - from.r) * t,
				g = from.g + (to.g - from.g) * t,
				b = from.b + (to.b - from.b) * t,
				a = 1
			})
			table.insert(out, "<color=" .. hex .. ">" .. ch .. "</color>")
		end
	end
	return table.concat(out)
end

-- Two colors plus a word make a gradient string, e.g. for the host name
local function gradientHelper()
	local g = ConfigWindow.gradient
	local function colorRow(part, text)
		local r = row("g|" .. part .. "|pick", text, { type = "coloredit", id = "g|" .. part .. "|pick", value = hexToColor(g[part]), width = 480 })
		table.insert(r.children, { type = "textedit", id = "g|" .. part .. "|hex", value = g[part], hint = "#rrggbb", width = 160 })
		return r
	end
	local apply = row("g|apply", "", { type = "button", id = "g|apply", label = "Use as host name" })
	addButton(apply, { type = "button", id = "g|preview", label = "Preview" })
	return {
		{ type = "separator", id = "sep|gradient", label = "Gradient helper" },
		colorRow("from", "Start color"),
		spacing("g|from"),
		colorRow("to", "End color"),
		spacing("g|to"),
		row("g|text", "Text", { type = "textedit", id = "g|text", value = g.text, width = CONTROL_WIDTH }),
		spacing("g|text"),
		row("g|out", "Result", { type = "textedit", id = "g|out", value = gradientText(g.text, g.from, g.to), multiline = true, width = CONTROL_WIDTH, height = LIST_HEIGHT }, "Select and copy (Ctrl+C), or use the button below"),
		spacing("g|out"),
		apply
	}
end

-- Save the current setup under a name, load or delete saved ones
local function presetsSection()
	local children = { { type = "separator", id = "sep|presets", label = "Presets" } }
	if not Storage_Available() then
		table.insert(children, { type = "text", id = "P|none", value = "Needs a RoomService version with SaveData/LoadData, settings are not saved" })
		table.insert(children, spacing("P|none", 8))
		return children
	end
	table.insert(children, row("P|current", "Current preset", { type = "text", id = "P|current", value = Presets_CurrentLabel() }, "Shows (modified) once anything changes after loading or saving it"))
	table.insert(children, spacing("P|current"))
	local save = row("P|name", "Save as", { type = "textedit", id = "P|name", value = ConfigWindow.presetName, hint = "Preset name", width = 480 }, "Saves every setting, module and command toggle. An existing name is replaced")
	addButton(save, { type = "button", id = "P|save", label = "Save" })
	table.insert(children, save)
	table.insert(children, spacing("P|name"))
	local defaults = row("P|defaults", "", { type = "button", id = "P|defaults", label = "Load defaults" }, "Puts back the settings the script ships with, press twice to confirm")
	table.insert(children, defaults)
	table.insert(children, spacing("P|defaults", 8))
	local names = Presets_Names()
	if #names == 0 then
		table.insert(children, { type = "text", id = "P|empty", value = "No presets saved yet" })
	end
	for _, name in ipairs(names) do
		local r = row("P|" .. name, name, { type = "button", id = "P|load|" .. name, label = "Load" })
		addButton(r, { type = "button", id = "P|update|" .. name, label = "Update", tooltip = "Overwrite with the current settings, press twice to confirm" })
		addButton(r, { type = "button", id = "P|delete|" .. name, label = "Delete" })
		table.insert(children, r)
		table.insert(children, spacing("P|" .. name))
	end
	table.insert(children, spacing("P|end", 8))
	return children
end

local function settingsTab(group, tabLabel, moduleName)
	local children = {}
	if moduleName then
		local module = ModuleManager.Get(moduleName)
		if module.description then
			table.insert(children, { type = "text", id = "desc|" .. moduleName, value = module.description })
			table.insert(children, spacing("desc|" .. moduleName, 8))
		end
		table.insert(children, row("m|" .. moduleName, "Enabled", { type = "checkbox", id = "m|" .. moduleName, label = "", value = ModuleManager.IsEnabled(moduleName) }, "Turns the whole module on or off"))
		table.insert(children, spacing("m|" .. moduleName, 8))
	end
	if group == "Core" then
		addAll(children, presetsSection())
	end
	local tagHelperAt = ConfigWindow.tagHelperGroups[group]
	if tagHelperAt == true then
		addAll(children, tagHelper(group))
	end
	local entry = SettingsManager.Groups[group]
	if entry then
		local sectionCount = 0
		for i, setting in ipairs(entry.list) do
			if setting.key == tagHelperAt then
				addAll(children, tagHelper(group))
			end
			-- Settings before the first section still get a separator under the module header
			if setting.section or (i == 1 and (moduleName or group == "Core")) then
				sectionCount = sectionCount + 1
				table.insert(children, { type = "separator", id = "sep|" .. group .. "|" .. sectionCount, label = setting.section or "Settings" })
			end
			addAll(children, settingControls(group, setting))
			local id = "s|" .. group .. "|" .. setting.key
			if setting.placeholders then
				addAll(children, placeholderHelp(id, setting.placeholders))
			end
			if setting.preview then
				local pid = "p|" .. group .. "|" .. setting.key
				table.insert(children, row(pid, "", { type = "button", id = pid, label = setting.previewLabel or "Preview" }, setting.previewHelp or "Shows it in your local chat with sample values"))
				table.insert(children, spacing(pid, 8))
			end
		end
	end
	if group == "Core" then
		addAll(children, gradientHelper())
	end
	return { label = tabLabel, children = children }
end

local function commandsTab()
	local children = {
		{ type = "text", id = "cmdhelp", value = "Commands from a disabled module stay off regardless. Hover a command for its help." },
		spacing("cmdhelp", 8)
	}
	for _, admin in ipairs({ false, true }) do
		table.insert(children, { type = "separator", id = "sep|cmd|" .. tostring(admin), label = admin and "Admin" or "Public" })
		for _, cmd in ipairs(CommandManager.Order) do
			local command = CommandManager.Get(cmd)
			if command.admin == admin and not command.locked then
				local enabled = true
				for _, group in pairs(config.commands) do
					if group[cmd] == false then enabled = false end
				end
				local tooltip = command.help
				if command.module then
					tooltip = "[" .. ModuleManager.Get(command.module).label .. " module]\n" .. (tooltip or "")
				end
				table.insert(children, row("c|" .. cmd, cmd, { type = "checkbox", id = "c|" .. cmd, label = "", value = enabled }, tooltip))
				table.insert(children, spacing("c|" .. cmd))
			end
		end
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

-- Updates a control in the open window, SOAP.Set does not fire an event back
local function setControl(controlId, value)
	if SOAP and SOAP.Set then
		SOAP.Set(ConfigWindow.id, controlId, value)
	end
end

local function isFullHex(value)
	return type(value) == "string" and (value:match("^#%x%x%x%x%x%x$") or value:match("^#%x%x%x%x%x%x%x%x$")) ~= nil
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
	elseif kind == "x" then
		-- Hex box next to a color picker, only full hex codes are applied
		if isFullHex(value) then
			value = value:lower()
			ConfigWindow.pending[controlId] = { group = a, key = b, value = value }
			setControl("s" .. controlId:sub(2), hexToColor(value))
		end
	elseif kind == "t" then
		local t = "t|" .. a .. "|"
		local hex
		if b == "pick" then
			hex = colorToHex(value)
			if hex then setControl(t .. "hex", hex) end
		elseif b == "hex" and isFullHex(value) then
			hex = value:lower()
			setControl(t .. "pick", hexToColor(hex))
		end
		if hex then
			ConfigWindow.tagHex = hex
			setControl(t .. "tag", "<color=" .. hex .. ">")
		end
	elseif kind == "g" then
		local g = ConfigWindow.gradient
		if b == "pick" then
			local hex = colorToHex(value)
			if hex then
				g[a] = hex
				setControl("g|" .. a .. "|hex", hex)
			end
		elseif b == "hex" then
			if isFullHex(value) then
				g[a] = value:lower()
				setControl("g|" .. a .. "|pick", hexToColor(g[a]))
			end
		elseif a == "text" then
			g.text = value or ""
		elseif a == "apply" then
			applySetting("Core", "hostName", gradientText(g.text, g.from, g.to))
			setControl("s|Core|hostName", config.hostName)
			return
		elseif a == "preview" then
			sendLocalMessage("Preview", nil, gradientText(g.text, g.from, g.to))
			return
		end
		setControl("g|out", gradientText(g.text, g.from, g.to))
	elseif kind == "P" then
		if a == "name" then
			ConfigWindow.presetName = value or ""
		elseif a == "save" then
			-- Apply typed edits first so the preset has them
			ConfigWindow_FlushPending()
			local name = Presets_CleanName(ConfigWindow.presetName)
			if name == "" then
				sendLocalMessage("Enter a preset name first", "red")
			elseif Presets_Save(name) then
				sendLocalMessage("Preset saved: " .. name, "green")
				ConfigWindow.presetName = ""
				ConfigWindow.reopen = true
			else
				sendLocalMessage("Preset could not be saved", "red")
			end
		elseif a == "load" then
			ConfigWindow.pending = {}
			local ok, skipped = Presets_Load(b)
			if ok then
				sendLocalMessage("Preset loaded: " .. b .. (skipped > 0 and (" (" .. skipped .. " entries skipped)") or ""), "green")
				ConfigWindow.reopen = true
			else
				sendLocalMessage("Preset not found: " .. b, "red")
			end
		elseif a == "defaults" then
			-- Same two press confirm as Update
			local confirm = ConfigWindow.confirmUpdate
			if confirm and confirm.name == "|defaults" and math.abs(confirm.time - global.time) <= 10 then
				ConfigWindow.confirmUpdate = nil
				ConfigWindow.pending = {}
				Settings_LoadDefaults()
				sendLocalMessage("Default settings loaded", "green")
				ConfigWindow.reopen = true
			else
				ConfigWindow.confirmUpdate = { name = "|defaults", time = global.time }
				sendLocalMessage("Press Load defaults again to replace the current settings", "yellow")
			end
		elseif a == "update" then
			-- First press arms it, a second press on the same preset within 10s saves
			-- global.time is the lobby timer, it counts down
			local confirm = ConfigWindow.confirmUpdate
			if confirm and confirm.name == b and math.abs(confirm.time - global.time) <= 10 then
				ConfigWindow.confirmUpdate = nil
				ConfigWindow_FlushPending()
				if Presets_Save(b) then
					sendLocalMessage("Preset updated: " .. b, "green")
				else
					sendLocalMessage("Preset could not be updated", "red")
				end
			else
				ConfigWindow.confirmUpdate = { name = b, time = global.time }
				sendLocalMessage("Press Update again to overwrite preset '" .. b .. "' with the current settings", "yellow")
			end
		elseif a == "delete" then
			if Presets_Delete(b) then
				sendLocalMessage("Preset deleted: " .. b, "green")
				ConfigWindow.reopen = true
			else
				sendLocalMessage("Preset could not be deleted: " .. b, "red")
			end
		end
	elseif kind == "p" then
		-- Apply typed edits first so the preview shows them
		ConfigWindow_FlushPending()
		local entry = SettingsManager.Groups[a]
		local setting = entry and entry.byKey[b]
		if setting and setting.preview then
			local ok, err = pcall(setting.preview)
			if not ok then
				sendLocalMessage("Preview failed: " .. tostring(err), "red")
			end
			-- The button may have changed the setting, show its current value
			local value = SettingsManager.Get(a, b)
			if setting.type == "list" then
				local lines = {}
				for i, item in ipairs(value or {}) do
					lines[i] = tostring(item)
				end
				value = table.concat(lines, "\n")
			end
			if setting.type ~= "color" then
				setControl("s|" .. a .. "|" .. b, value)
			end
		end
	elseif kind == "s" then
		local entry = SettingsManager.Groups[a]
		local setting = entry and entry.byKey[b]
		if not setting then
			return
		end
		if setting.type == "color" then
			local hex = colorToHex(value)
			if not hex then
				Zua.LogWarning("Config: unreadable color value from SOAP: " .. tostring(value))
				return
			end
			value = hex
			setControl("x" .. controlId:sub(2), hex)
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

-- Refreshes the current preset text in the open window
function ConfigWindow_UpdatePresetLabel()
	setControl("P|current", Presets_CurrentLabel())
end

-- Applies text edits collected since the last tick
function ConfigWindow_FlushPending()
	local pending = ConfigWindow.pending
	ConfigWindow.pending = {}
	for _, change in pairs(pending) do
		applySetting(change.group, change.key, change.value)
	end
	if ConfigWindow.reopen then
		ConfigWindow.reopen = false
		ConfigWindow_Open()
	end
end
