----------------------------------------
-- Called for every SOAP window event (Click, ValueChanged, TextChanged, SelectionChanged)
function SOAP_OnEvent(windowId, controlId, eventType, value)
	EventManager.Invoke("SOAP_OnEvent", windowId, controlId, eventType, value)
end
