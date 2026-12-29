-- Describes settings so the GUI can build itself and changes can be validated
SettingsManager = {}

-- Lookup of group name ("Core" or a module name) -> { root = table, list = { setting, ... } }
SettingsManager.Groups = {}
-- Group names in registration order
SettingsManager.Order = {}

SettingsManager.Types = { bool = true, int = true, number = true, text = true, color = true, list = true }

-- Registers settings for a group
-- root: the table the keys live in (config for Core, config.modules.<Name> for modules)
-- list: { { key = "a.b", type = "bool|int|number|text|color|list", label = "", help = "", min = 0, max = 10, onChange = function(value) end }, ... }
-- section = "Name" starts a new labeled section in the config window at this setting
-- list settings can set itemType = "int"|"number" to hold numbers instead of text
-- oldDefaults = { ... } earlier shipped values, saves still holding one get the current default
-- key can be a dotted path into nested tables, e.g. "welcome.enabled"
function SettingsManager.Register(group, root, list)
	if not SettingsManager.Groups[group] then
		SettingsManager.Groups[group] = { root = root, list = {}, byKey = {} }
		table.insert(SettingsManager.Order, group)
	end
	local entry = SettingsManager.Groups[group]
	for _, setting in ipairs(list) do
		if not SettingsManager.Types[setting.type] then
			Zua.LogWarning("Invalid setting type '" .. tostring(setting.type) .. "' for " .. group .. "." .. tostring(setting.key))
		else
			setting.label = setting.label or setting.key
			table.insert(entry.list, setting)
			entry.byKey[setting.key] = setting
		end
	end
end

-- Walks a dotted key, returns the parent table and the last key part
local function resolve(root, key)
	local parent = root
	local parts = {}
	for part in key:gmatch("[^%.]+") do
		table.insert(parts, part)
	end
	for i = 1, #parts - 1 do
		parent = parent[parts[i]]
		if type(parent) ~= "table" then
			return nil
		end
	end
	return parent, parts[#parts]
end

function SettingsManager.Get(group, key)
	local entry = SettingsManager.Groups[group]
	if not entry then return nil end
	local parent, last = resolve(entry.root, key)
	return parent and parent[last]
end

-- Checks and converts a value for a setting, returns the value or nil and an error
function SettingsManager.Validate(setting, value)
	local t = setting.type
	if t == "bool" then
		if type(value) ~= "boolean" then return nil, "expected true/false" end
	elseif t == "int" or t == "number" then
		value = tonumber(value)
		if not value then return nil, "expected a number" end
		if t == "int" then value = math.floor(value + 0.5) end
		if setting.min and value < setting.min then return nil, "minimum is " .. setting.min end
		if setting.max and value > setting.max then return nil, "maximum is " .. setting.max end
	elseif t == "text" then
		if value ~= nil and type(value) ~= "string" then return nil, "expected text" end
	elseif t == "color" then
		if type(value) ~= "string" or not value:match("^#%x%x%x%x%x%x$") and not value:match("^#%x%x%x%x%x%x%x%x$") then
			return nil, "expected a color like #ff00aa"
		end
	elseif t == "list" then
		if type(value) ~= "table" then return nil, "expected a list" end
		if setting.itemType == "int" or setting.itemType == "number" then
			local converted = {}
			for i, item in ipairs(value) do
				converted[i] = tonumber(item)
				if not converted[i] then return nil, "'" .. tostring(item) .. "' is not a number" end
				if setting.itemType == "int" then converted[i] = math.floor(converted[i] + 0.5) end
			end
			value = converted
		end
	end
	return value
end

-- Compares two values, lists item by item
function SettingsManager.Same(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	if #a ~= #b then
		return false
	end
	for i = 1, #a do
		if a[i] ~= b[i] then
			return false
		end
	end
	return true
end

-- Sets a setting after validating it, then calls its onChange (skipped when silent)
-- Returns true, or false and an error message
function SettingsManager.Set(group, key, value, silent)
	local entry = SettingsManager.Groups[group]
	local setting = entry and entry.byKey[key]
	if not setting then
		return false, "Unknown setting " .. tostring(group) .. "." .. tostring(key)
	end
	local checked, err = SettingsManager.Validate(setting, value)
	if err then
		return false, setting.label .. ": " .. err
	end
	local parent, last = resolve(entry.root, key)
	if not parent then
		return false, "Invalid path " .. key
	end
	local changed = not SettingsManager.Same(parent[last], checked)
	parent[last] = checked
	if changed and Settings_MarkDirty then
		Settings_MarkDirty()
	end
	if setting.onChange and not silent then
		local success, cbErr = pcall(setting.onChange, checked)
		if not success then
			Zua.LogError("CRITICAL: onChange failed for " .. group .. "." .. key .. ". Error: " .. tostring(cbErr))
		end
	end
	return true
end
