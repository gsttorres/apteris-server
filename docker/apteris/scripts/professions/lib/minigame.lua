-- Apteris: professions - timing bar minigame.
--
-- The server decides everything: speed, target, width, challenge id and the
-- time it was sent. The client only draws and answers (id, ms elapsed). The
-- server checks the time against its own clock and judges miss/hit/perfect.
--
-- P.startMinigame(player, task), where task has:
--   prof                           profession table
--   pos                            spot being worked (the player stays next to it)
--   isValid()                      is the spot still there? checked on every answer
--   onSuccess(player, allPerfect)  gives the reward, returns the message

local P = ApterisProfessions

P.minigameDefaults = {
	enabled = true, -- false = reward at once, without the minigame (testing)
	barSize = 1000,
	hitsNeeded = 3,
	maxMissesInRow = 3,
	challengeTimeoutMs = 8000, -- expires if nobody answers
	nextChallengeMs = 600,
	pingSlackMs = 400, -- allowance for latency
	futureSlackMs = 60, -- the client cannot have seen more time than went by
	speedMin = 650, -- units per second
	speedMax = 950,
	speedPerHit = 120, -- faster after each hit
	zoneWidths = { 240, 190, 150 }, -- target width for each hit
	perfectFraction = 0.3, -- middle part of the target that counts as "perfect"
	widthPerLevel = 0.6, -- a little wider for each profession level

	-- Reaction log (server data volume). It only records, never punishes.
	logFolder = "/data/apteris/",
	alertMinElapsedMs = 120, -- an answer faster than this is suspicious
	alertWindow = 10, -- last N hits analysed
	alertMaxOffsetStdMs = 6, -- deviation below this = too uniform
}

-- The profession's own settings, with the defaults for the rest
local function cfg(prof)
	if not prof.minigameReady then
		prof.minigameReady = setmetatable(prof.minigame or {}, { __index = P.minigameDefaults })
	end
	return prof.minigameReady
end

-- ---------------------------------------------------------------- bar

-- Pointer position (0..barSize) after elapsedMs, bouncing between both ends.
-- The client uses the same formula.
function P.pointerAt(c, speed, elapsedMs)
	local size = c.barSize
	local d = (speed * elapsedMs / 1000) % (2 * size)
	if d > size then
		d = 2 * size - d
	end
	return d
end

-- "miss", "hit" or "perfect", the distance to the center in ms, the pointer
function P.judge(c, challenge, elapsedMs)
	local p = P.pointerAt(c, challenge.speed, elapsedMs)
	local dist = math.abs(p - challenge.center)
	local offsetMs = dist / challenge.speed * 1000
	if dist <= challenge.width * c.perfectFraction / 2 then
		return "perfect", offsetMs, p
	elseif dist <= challenge.width / 2 then
		return "hit", offsetMs, p
	end
	return "miss", offsetMs, p
end

-- ---------------------------------------------------------------- log

local function appendLine(prof, kind, line)
	local file = cfg(prof).logFolder .. prof.id .. "_" .. kind .. ".log"
	local f = io.open(file, "a")
	if not f then
		logger.warn("[Apteris] Professions: could not open {}", file)
		return
	end
	f:write(line, "\n")
	f:close()
end

local function stddev(list)
	local n = #list
	if n < 2 then
		return math.huge
	end
	local sum = 0
	for _, v in ipairs(list) do
		sum = sum + v
	end
	local mean = sum / n
	local acc = 0
	for _, v in ipairs(list) do
		acc = acc + (v - mean) ^ 2
	end
	return math.sqrt(acc / (n - 1))
end

function P.alert(player, prof, reason)
	local line = string.format("%s ALERT player=%s guid=%d %s", os.date("%Y-%m-%d %H:%M:%S"), player:getName(), player:getGuid(), reason)
	appendLine(prof, "alerts", line)
	logger.warn("[Apteris] {}: {}", prof.name, line)
end

function P.logReaction(player, prof, challenge, elapsedMs, serverElapsedMs, result, offsetMs)
	local c = cfg(prof)
	local line = string.format(
		"%s player=%s guid=%d cid=%s hit=%d result=%s elapsed=%d server=%d offset=%.1f speed=%d center=%d width=%d",
		os.date("%Y-%m-%d %H:%M:%S"),
		player:getName(),
		player:getGuid(),
		challenge.id,
		challenge.hitIndex,
		result,
		elapsedMs,
		serverElapsedMs,
		offsetMs,
		challenge.speed,
		challenge.center,
		challenge.width
	)
	appendLine(prof, "reactions", line)

	if elapsedMs < c.alertMinElapsedMs then
		P.alert(player, prof, string.format("answer too fast: %d ms (cid=%s)", elapsedMs, challenge.id))
	end

	if result ~= "miss" then
		local guid = player:getGuid()
		local offsets = P.reactionStats[guid] or {}
		P.reactionStats[guid] = offsets
		table.insert(offsets, offsetMs)
		if #offsets > c.alertWindow then
			table.remove(offsets, 1)
		end
		if #offsets >= c.alertWindow then
			local sd = stddev(offsets)
			if sd < c.alertMaxOffsetStdMs then
				P.alert(player, prof, string.format("hits too uniform: deviation %.1f ms over the last %d hits", sd, #offsets))
				P.reactionStats[guid] = {}
			end
		end
	end
end

-- ---------------------------------------------------------------- session

local function closeSession(playerId, s)
	if s.challenge and s.challenge.timeoutEvent then
		stopEvent(s.challenge.timeoutEvent)
	end
	s.challenge = nil
	if P.targetLocks[s.key] == playerId then
		P.targetLocks[s.key] = nil
	end
	P.sessions[playerId] = nil
end

function P.endSession(player, reason, message)
	local s = P.sessions[player:getId()]
	if not s then
		return
	end
	closeSession(player:getId(), s)
	P.send(player, "end", s.prof.id, reason, message or "")
	if message and message ~= "" then
		player:sendTextMessage(reason == "success" and MESSAGE_EVENT_ADVANCE or MESSAGE_FAILURE, message)
	end
end

-- The player left the game: clean up, send nothing.
function P.dropSession(player)
	local s = P.sessions[player:getId()]
	if s then
		closeSession(player:getId(), s)
	end
end

function P.onTimeout(playerId, challengeId)
	local player = Player(playerId)
	local s = P.sessions[playerId]
	if not s or not s.challenge or s.challenge.id ~= challengeId then
		return
	end
	s.challenge.timeoutEvent = nil
	if player then
		P.endSession(player, "timeout", s.prof.messages.timeout)
	else
		closeSession(playerId, s)
	end
end

function P.sendChallenge(playerId, session)
	local player = Player(playerId)
	local s = P.sessions[playerId]
	if not player or not s or s ~= session then
		return
	end
	if not s.isValid() or not P.isAdjacent(player, s.pos) then
		P.endSession(player, "far", s.prof.messages.far)
		return
	end

	local c = cfg(s.prof)
	local hitIndex = s.hits + 1
	local width = (c.zoneWidths[hitIndex] or c.zoneWidths[#c.zoneWidths]) + c.widthPerLevel * (P.getLevel(player, s.prof) - 1)
	width = math.floor(math.min(width, c.barSize * 0.6))
	local minCenter = math.floor(width / 2) + 150 -- the pointer always travels a little before the target
	local maxCenter = c.barSize - math.ceil(width / 2)

	P.challengeCounter = P.challengeCounter + 1
	local challenge = {
		id = string.format("%d%04d", P.challengeCounter, math.random(0, 9999)),
		hitIndex = hitIndex,
		speed = math.random(c.speedMin, c.speedMax) + c.speedPerHit * (hitIndex - 1),
		width = width,
		center = math.random(minCenter, maxCenter),
		sentAt = systemTime(),
	}
	challenge.timeoutEvent = addEvent(P.onTimeout, c.challengeTimeoutMs, playerId, challenge.id)
	s.challenge = challenge

	P.send(
		player,
		"start",
		s.prof.id,
		challenge.id,
		challenge.speed,
		challenge.center,
		challenge.width,
		math.floor(challenge.width * c.perfectFraction),
		hitIndex,
		c.hitsNeeded,
		s.missesInRow,
		c.maxMissesInRow,
		c.challengeTimeoutMs,
		c.barSize
	)
end

function P.startMinigame(player, task)
	local prof = task.prof
	local playerId = player:getId()

	if P.sessions[playerId] then
		player:sendCancelMessage(P.sessions[playerId].prof.messages.busy)
		return true
	end
	if not P.isAdjacent(player, task.pos) then
		player:sendCancelMessage(prof.messages.tooFar)
		return true
	end
	local key = P.posKey(task.pos)
	if P.targetLocks[key] and P.targetLocks[key] ~= playerId and Player(P.targetLocks[key]) then
		player:sendCancelMessage(prof.messages.locked)
		return true
	end

	if not cfg(prof).enabled then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, task.onSuccess(player, false))
		return true
	end

	if not player:isUsingOtClient() then
		player:sendCancelMessage(prof.name .. " requires the Apteris client.")
		return true
	end

	local session = {
		prof = prof,
		pos = Position(task.pos.x, task.pos.y, task.pos.z),
		key = key,
		isValid = task.isValid,
		onSuccess = task.onSuccess,
		hits = 0,
		missesInRow = 0,
		allPerfect = true,
	}
	P.sessions[playerId] = session
	P.targetLocks[key] = playerId
	session.pos:sendMagicEffect(CONST_ME_POFF)
	P.sendChallenge(playerId, session)
	return true
end

-- Client answer: "hit|<profession>|<challenge id>|<ms elapsed>"
function P.onClientHit(player, profId, challengeId, elapsedText)
	local playerId = player:getId()
	local s = P.sessions[playerId]
	if not s or s.prof.id ~= profId or not s.challenge or s.challenge.id ~= challengeId then
		return -- old, repeated or made-up challenge: ignore
	end

	local prof, challenge = s.prof, s.challenge
	local c = cfg(prof)
	if challenge.timeoutEvent then
		stopEvent(challenge.timeoutEvent)
	end
	s.challenge = nil

	local serverElapsed = systemTime() - challenge.sentAt
	local elapsed = tonumber(elapsedText)
	local result, offsetMs, pointer

	if not elapsed or elapsed ~= elapsed or elapsed < 0 or elapsed > serverElapsed + c.futureSlackMs or elapsed < serverElapsed - c.pingSlackMs - c.futureSlackMs then
		-- impossible time: counts as a miss and gets logged
		P.alert(player, prof, string.format("inconsistent timing: client=%s server=%d (cid=%s)", tostring(elapsedText), serverElapsed, challenge.id))
		result, offsetMs, pointer = "miss", -1, -1
		elapsed = elapsed and math.abs(elapsed) < 1e9 and math.floor(elapsed) or -1
	else
		elapsed = math.floor(elapsed)
		result, offsetMs, pointer = P.judge(c, challenge, elapsed)
	end
	P.logReaction(player, prof, challenge, elapsed, serverElapsed, result, offsetMs)

	if not s.isValid() or not P.isAdjacent(player, s.pos) then
		P.endSession(player, "far", prof.messages.far)
		return
	end

	if result == "miss" then
		s.missesInRow = s.missesInRow + 1
		s.allPerfect = false
		local stop = prof.onMiss and prof.onMiss(player)
		if stop then
			P.endSession(player, "broken", stop)
			return
		end
	else
		s.hits = s.hits + 1
		s.missesInRow = 0
		if result ~= "perfect" then
			s.allPerfect = false
		end
	end

	P.send(player, "result", prof.id, result, s.hits, c.hitsNeeded, s.missesInRow, c.maxMissesInRow, math.floor(pointer))

	if s.hits >= c.hitsNeeded then
		P.endSession(player, "success", s.onSuccess(player, s.allPerfect))
	elseif s.missesInRow >= c.maxMissesInRow then
		P.endSession(player, "fail", prof.messages.fail)
	else
		addEvent(P.sendChallenge, c.nextChallengeMs, playerId, s)
	end
end

function P.onClientCancel(player)
	local s = P.sessions[player:getId()]
	if s then
		P.endSession(player, "cancel", s.prof.messages.cancel)
	end
end
