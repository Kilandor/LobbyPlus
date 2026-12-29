-- Generic voting, each vote type can have one vote running at a time
-- A type describes its options and callbacks, the manager tracks votes and the countdown
VoteManager = {
	-- Lookup of vote type name -> definition
	Types = {},
	-- Lookup of vote type name -> running vote
	Active = {}
}

EventManager.Register("RoomService_OnLobbyTimer", "VoteManager_OnLobbyTimer")

-- Registers a vote type
-- name: unique vote type name
-- def: {
--   options = { { id = "yes", label = "Yes" }, ... }, -- in order, ties go to the later option unless tieFirst
--   -- an option can have enabled = function() return true end, while off it can't be voted for or win
--   tieFirst = true|false, -- ties go to the earlier option instead
--   allowChange = true|false, -- players can change their vote, otherwise one vote each
--   needed = function(vote) return 3 end, -- votes needed to pass, default 1
--   onUpdate = function(vote) end, -- after start, every tick and every vote
--   onEnd = function(vote, result) end, -- result = { winner, winnerLabel, total, needed, passed }
--   onCancel = function(vote) end
-- }
function VoteManager.Register(name, def)
	def.name = name
	def.byId = {}
	for i, option in ipairs(def.options) do
		option.index = i
		def.byId[option.id] = option
	end
	VoteManager.Types[name] = def
	return def
end

function VoteManager.OptionEnabled(option)
	return option.enabled == nil or option.enabled() == true
end

-- Returns the running vote of a type, or nil
function VoteManager.Get(name)
	return VoteManager.Active[name]
end

-- Starts a vote that ends after duration seconds
-- data: anything the type wants to keep on the vote (vote.data)
-- Returns the vote, or nil if the type is unknown or already running
function VoteManager.Start(name, duration, data)
	local def = VoteManager.Types[name]
	if not def or VoteManager.Active[name] then
		return nil
	end
	local vote = { type = def, remaining = duration, data = data or {}, voters = {}, counts = {} }
	for _, option in ipairs(def.options) do
		vote.counts[option.id] = 0
	end
	VoteManager.Active[name] = vote
	VoteManager.Update(vote)
	return vote
end

-- Casts a vote, returns true or false and a reason: "none", "option", "voted", "same"
function VoteManager.Cast(name, steamId, optionId)
	local vote = VoteManager.Active[name]
	if not vote then
		return false, "none"
	end
	local option = vote.type.byId[optionId]
	if not option or not VoteManager.OptionEnabled(option) then
		return false, "option"
	end
	local previous = vote.voters[steamId]
	if previous then
		if previous == optionId then
			return false, "same"
		end
		-- A vote for an option that was turned off since can always be changed
		if not vote.type.allowChange and VoteManager.OptionEnabled(vote.type.byId[previous]) then
			return false, "voted"
		end
		vote.counts[previous] = vote.counts[previous] - 1
	end
	vote.counts[optionId] = vote.counts[optionId] + 1
	vote.voters[steamId] = optionId
	VoteManager.Update(vote)
	return true
end

function VoteManager.Total(vote)
	local total = 0
	for _, option in ipairs(vote.type.options) do
		if VoteManager.OptionEnabled(option) then
			total = total + vote.counts[option.id]
		end
	end
	return total
end

function VoteManager.Needed(vote)
	if vote.type.needed then
		return vote.type.needed(vote)
	end
	return 1
end

-- Option with the most votes, nil when nobody voted
function VoteManager.Winner(vote)
	local winner, best = nil, 0
	for _, option in ipairs(vote.type.options) do
		local count = VoteManager.OptionEnabled(option) and vote.counts[option.id] or 0
		if count > best or (count == best and count > 0 and not vote.type.tieFirst) then
			winner, best = option, count
		end
	end
	return winner
end

function VoteManager.Result(vote)
	local winner = VoteManager.Winner(vote)
	local total = VoteManager.Total(vote)
	local needed = VoteManager.Needed(vote)
	return {
		winner = winner and winner.id,
		winnerLabel = winner and winner.label or "",
		total = total,
		needed = needed,
		passed = winner ~= nil and total >= needed
	}
end

function VoteManager.Update(vote)
	if vote.type.onUpdate then
		vote.type.onUpdate(vote)
	end
end

-- Ends a vote now and reports the result, returns the result or nil
function VoteManager.End(name)
	local vote = VoteManager.Active[name]
	if not vote then
		return nil
	end
	VoteManager.Active[name] = nil
	local result = VoteManager.Result(vote)
	if vote.type.onEnd then
		vote.type.onEnd(vote, result)
	end
	return result
end

-- Stops a vote without a result
function VoteManager.Cancel(name)
	local vote = VoteManager.Active[name]
	if not vote then
		return false
	end
	VoteManager.Active[name] = nil
	if vote.type.onCancel then
		vote.type.onCancel(vote)
	end
	return true
end

function VoteManager_OnLobbyTimer()
	local names = {}
	for name, _ in pairs(VoteManager.Active) do
		table.insert(names, name)
	end
	for _, name in ipairs(names) do
		local vote = VoteManager.Active[name]
		vote.remaining = vote.remaining - 1
		if vote.remaining <= 0 then
			VoteManager.End(name)
		else
			VoteManager.Update(vote)
		end
	end
end
