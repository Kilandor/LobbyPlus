EventManager = {}

EventManager.LogInfo = Zua.LogInfo
EventManager.LogWarning = Zua.LogWarning
EventManager.LogError = Zua.LogError

-- Lookup of event type -> list of { callback = "FunctionName", module = "ModuleName"|nil }
EventManager.Registries = {}

-- Registers a global function name to be called when an event is invoked
-- moduleName: optional, the listener is skipped while that module is disabled
function EventManager.Register(eventType, callbackName, moduleName)
	if type(callbackName) ~= "string" then
		EventManager.LogWarning("Invalid callback registered for event: " .. eventType)
		return
	end

	if not EventManager.Registries[eventType] then
		EventManager.Registries[eventType] = {}
	end

	for _, existing in ipairs(EventManager.Registries[eventType]) do
		if existing.callback == callbackName then
			return
		end
	end

	table.insert(EventManager.Registries[eventType], { callback = callbackName, module = moduleName })
	EventManager.LogInfo("Registered listener: " .. eventType .. " -> " .. callbackName)
end

function EventManager.CallCallback(eventType, funcName, ...)
	local fullFuncName = _G[funcName]

	if type(fullFuncName) ~= "function" then
		EventManager.LogError("Function not found or invalid: '" .. funcName .. "' for event '" .. eventType .. "'")
		return false
	end

	local success, err = pcall(fullFuncName, ...)

	if not success then
		EventManager.LogError("CRITICAL: Callback failed for event '" .. eventType .. "' (func: " .. funcName .. "). Error: " .. tostring(err))
	end

	return success
end

function EventManager.Invoke(eventType, ...)
	local listeners = EventManager.Registries[eventType]

	if not listeners then
		return
	end

	for _, listener in ipairs(listeners) do
		if ModuleManager.IsEnabled(listener.module) then
			EventManager.CallCallback(eventType, listener.callback, ...)
		end
	end
end
