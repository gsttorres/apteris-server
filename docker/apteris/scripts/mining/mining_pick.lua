-- Apteris: mineração — picareta e sessão do minigame
--
-- O servidor decide tudo: velocidade, alvo, largura, id do desafio e a hora em
-- que enviou. O cliente só desenha e devolve (id, ms passados). O servidor
-- confere o tempo com o seu próprio relógio e julga erro/acerto/perfeito.

ApterisMining = ApterisMining or {}
local M = ApterisMining

local function cfg()
	return M.config
end

local function isAdjacent(player, pos)
	local p = player:getPosition()
	return p.z == pos.z and math.abs(p.x - pos.x) <= 1 and math.abs(p.y - pos.y) <= 1
end

-- ---------------------------------------------------------------- sessão

local function closeSession(playerId, s)
	if s.challenge and s.challenge.timeoutEvent then
		stopEvent(s.challenge.timeoutEvent)
	end
	s.challenge = nil
	if M.veinLocks[s.veinKey] == playerId then
		M.veinLocks[s.veinKey] = nil
	end
	M.sessions[playerId] = nil
end

function M.endSession(player, reason, message)
	local s = M.sessions[player:getId()]
	if not s then
		return
	end
	closeSession(player:getId(), s)
	M.send(player, "end", reason, message or "")
	if message and message ~= "" then
		player:sendTextMessage(reason == "success" and MESSAGE_EVENT_ADVANCE or MESSAGE_FAILURE, message)
	end
end

-- Chamado quando o jogador sai do jogo: só limpa, sem mandar nada.
function M.dropSession(player)
	local s = M.sessions[player:getId()]
	if s then
		closeSession(player:getId(), s)
	end
end

local function reward(player, vein, allPerfect)
	local exp = cfg().expPerVein
	if allPerfect then
		exp = math.floor(exp * (1 + cfg().perfectBonus) + 0.5)
	end
	M.depleteVein(vein)
	player:addItem(cfg().oreId, 1)
	local oldLevel = M.getLevel(player)
	local level = M.addExp(player, exp)
	local msg = string.format("Voce extraiu um minerio! +%d exp de mineracao%s.", exp, allPerfect and " (bonus perfeito)" or "")
	if level > oldLevel then
		msg = msg .. string.format(" Voce subiu para o nivel %d de mineracao!", level)
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	end
	return msg .. " " .. M.describe(player)
end

function M.onTimeout(playerId, challengeId)
	local player = Player(playerId)
	local s = M.sessions[playerId]
	if not s or not s.challenge or s.challenge.id ~= challengeId then
		return
	end
	s.challenge.timeoutEvent = nil
	if player then
		M.endSession(player, "timeout", "Voce demorou demais e parou de minerar.")
	else
		closeSession(playerId, s)
	end
end

function M.sendChallenge(playerId)
	local player = Player(playerId)
	local s = M.sessions[playerId]
	if not player or not s then
		return
	end
	local vein = M.getVeinAt(s.veinPos)
	if not vein or not isAdjacent(player, s.veinPos) then
		M.endSession(player, "far", "Voce se afastou do veio.")
		return
	end

	local c = cfg()
	local hitIndex = s.hits + 1
	local level = M.getLevel(player)
	local width = (c.zoneWidths[hitIndex] or c.zoneWidths[#c.zoneWidths]) + c.widthPerLevel * (level - 1)
	width = math.floor(math.min(width, c.barSize * 0.6))
	local minCenter = math.floor(width / 2) + 150 -- o ponteiro sempre anda um pouco antes da área
	local maxCenter = c.barSize - math.ceil(width / 2)

	M.challengeCounter = M.challengeCounter + 1
	local challenge = {
		id = string.format("%d%04d", M.challengeCounter, math.random(0, 9999)),
		hitIndex = hitIndex,
		speed = math.random(c.speedMin, c.speedMax) + c.speedPerHit * (hitIndex - 1),
		width = width,
		center = math.random(minCenter, maxCenter),
		sentAt = systemTime(),
	}
	challenge.timeoutEvent = addEvent(M.onTimeout, c.challengeTimeoutMs, playerId, challenge.id)
	s.challenge = challenge

	M.send(
		player,
		"start",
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

function M.startMining(player, vein)
	local c = cfg()
	local pos = vein:getPosition()
	local playerId = player:getId()

	if M.sessions[playerId] then
		player:sendCancelMessage("Voce ja esta minerando.")
		return true
	end
	if not isAdjacent(player, pos) then
		player:sendCancelMessage("Chegue mais perto do veio.")
		return true
	end
	local key = M.posKey(pos)
	if M.veinLocks[key] and M.veinLocks[key] ~= playerId and Player(M.veinLocks[key]) then
		player:sendCancelMessage("Outra pessoa ja esta minerando esse veio.")
		return true
	end

	if not c.minigame then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, reward(player, vein, false))
		return true
	end

	if not player:isUsingOtClient() then
		player:sendCancelMessage("A mineracao precisa do cliente do Apteris.")
		return true
	end

	M.sessions[playerId] = {
		veinPos = Position(pos.x, pos.y, pos.z),
		veinKey = key,
		hits = 0,
		missesInRow = 0,
		allPerfect = true,
	}
	M.veinLocks[key] = playerId
	pos:sendMagicEffect(CONST_ME_POFF)
	M.sendChallenge(playerId)
	return true
end

-- Resposta do cliente: "hit|<id do desafio>|<ms passados>"
function M.onClientHit(player, challengeId, elapsedText)
	local c = cfg()
	local playerId = player:getId()
	local s = M.sessions[playerId]
	if not s or not s.challenge or s.challenge.id ~= challengeId then
		return -- desafio velho, repetido ou inventado: ignora
	end

	local challenge = s.challenge
	if challenge.timeoutEvent then
		stopEvent(challenge.timeoutEvent)
	end
	s.challenge = nil

	local serverElapsed = systemTime() - challenge.sentAt
	local elapsed = tonumber(elapsedText)
	local result, offsetMs, pointer

	if not elapsed or elapsed ~= elapsed or elapsed < 0 or elapsed > serverElapsed + c.futureSlackMs or elapsed < serverElapsed - c.pingSlackMs - c.futureSlackMs then
		-- tempo impossível: conta como erro e anota
		M.alert(player, string.format("tempo inconsistente: cliente=%s servidor=%d (cid=%s)", tostring(elapsedText), serverElapsed, challenge.id))
		result, offsetMs, pointer = "miss", -1, -1
		elapsed = tonumber(elapsed) or -1
	else
		elapsed = math.floor(elapsed)
		result, offsetMs, pointer = M.judge(challenge, elapsed)
	end
	M.logReaction(player, challenge, elapsed, serverElapsed, result, offsetMs)

	local vein = M.getVeinAt(s.veinPos)
	if not vein or not isAdjacent(player, s.veinPos) then
		M.endSession(player, "far", "Voce se afastou do veio.")
		return
	end

	if result == "miss" then
		s.missesInRow = s.missesInRow + 1
		s.allPerfect = false
		if M.wearPick(player) then
			M.endSession(player, "broken", "Sua picareta quebrou.")
			return
		end
	else
		s.hits = s.hits + 1
		s.missesInRow = 0
		if result ~= "perfect" then
			s.allPerfect = false
		end
	end

	M.send(player, "result", result, s.hits, c.hitsNeeded, s.missesInRow, c.maxMissesInRow, math.floor(pointer))

	if s.hits >= c.hitsNeeded then
		local allPerfect = s.allPerfect
		local msg = reward(player, vein, allPerfect)
		M.endSession(player, "success", msg)
	elseif s.missesInRow >= c.maxMissesInRow then
		M.endSession(player, "fail", "Voce errou demais e o veio resistiu. Tente de novo.")
	else
		addEvent(M.sendChallenge, 600, playerId)
	end
end

function M.onClientCancel(player, challengeId)
	local s = M.sessions[player:getId()]
	if s then
		M.endSession(player, "cancel", "Voce parou de minerar.")
	end
end

-- ---------------------------------------------------------------- picareta

-- Envolve a função global onUsePick (usada pela pick e pela toolgear):
-- se o alvo é um veio do Apteris, minera; senão, comportamento normal.
local function apterisOnUsePick(player, item, fromPosition, target, toPosition, isHotkey)
	-- O cliente pode mandar como alvo outro item do mesmo quadrado (grama,
	-- planta etc.), então procuramos o veio no quadrado inteiro.
	local vein = M.isVein(target) and target or (toPosition and M.getVeinAt(toPosition))
	if vein then
		return M.startMining(player, vein)
	end
	local depleted = M.isDepletedVein(target) and target or (toPosition and M.getDepletedVeinAt(toPosition))
	if depleted then
		player:sendCancelMessage("Esse veio esta esgotado. Ele volta em alguns minutos.")
		return true
	end
	return M.originalOnUsePick(player, item, fromPosition, target, toPosition, isHotkey)
end

-- Guarda a função original só uma vez; num /reload troca só o envoltório.
if not M.originalOnUsePick and onUsePick and onUsePick ~= M.pickWrapper then
	M.originalOnUsePick = onUsePick
end
if M.originalOnUsePick then
	M.pickWrapper = apterisOnUsePick
	onUsePick = apterisOnUsePick
	logger.info("[Apteris] Mineracao: picareta ligada aos veios")
else
	logger.error("[Apteris] Mineracao: onUsePick nao existe, picareta NAO ligada")
end
