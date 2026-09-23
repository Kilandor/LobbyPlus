local EventManager = {}

EventManager.LogInfo = Zua.LogInfo
EventManager.LogWarning = Zua.LogWarning
EventManager.LogError = Zua.LogError

EventManager.Registries = {}

function EventManager.Register(eventType, callbackName)
	if not EventManager.Registries[eventType] then
		EventManager.Registries[eventType] = {}
	end
	
	local exists = false
	for _, existing in ipairs(EventManager.Registries[eventType]) do
		if callbackName == existing then
			exists = true
			break
		end
	end
	
	if not exists and type(callbackName) == "string" then
		table.insert(EventManager.Registries[eventType], callbackName)
		EventManager.LogInfo("Registered listener: " .. eventType .. " -> " .. callbackName)
	elseif not exists then
		EventManager.LogWarning("Duplicate or invalid string registered for event: " .. eventType)
	end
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
	
	if not listeners or #listeners == 0 then
		EventManager.LogInfo("No listeners registered for event: " .. eventType)
		return
	end
	
	for _, funcName in ipairs(listeners) do
		EventManager.CallCallback(eventType, funcName, ...)
	end
end
