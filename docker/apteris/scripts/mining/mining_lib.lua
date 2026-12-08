-- Apteris: mineração — biblioteca (nível, exp, log, matemática da barra)

ApterisMining = ApterisMining or {}
local M = ApterisMining

M.sessions = M.sessions or {} -- [playerGuid] = sessão de mineração aberta
M.veinLocks = M.veinLocks or {} -- [posKey] = playerGuid minerando aquele veio
M.reactionStats = M.reactionStats or {} -- [playerGuid] = { offsets = {}, elapsed = {} }
M.challengeCounter = M.challengeCounter or 0

local function cfg()
	return M.config
end

function M.posKey(pos)
	return string.format("%d,%d,%d", pos.x, pos.y, pos.z)
end

-- ---------------------------------------------------------------- nível / exp

function M.expToNext(level)
	return math.floor(50 * (level ^ 1.5) + 0.5)
end

local function kv(player)
	return player:kv():scoped("mining")
end

function M.getLevel(player)
	return kv(player):get("level") or 1
end

function M.getExp(player)
	return kv(player):get("exp") or 0
end

-- Soma exp e sobe de nível. Retorna (nível, exp atual, níveis ganhos).
function M.addExp(player, amount)
	local level = M.getLevel(player)
	local exp = M.getExp(player) + amount
	local gained = 0
	while level < cfg().maxLevel and exp >= M.expToNext(level) do
		exp = exp - M.expToNext(level)
		level = level + 1
		gained = gained + 1
	end
	if level >= cfg().maxLevel then
		level = cfg().maxLevel
		exp = 0
	end
	kv(player):set("level", level)
	kv(player):set("exp", exp)
	return level, exp, gained
end

function M.setLevel(player, level)
	level = math.max(1, math.min(cfg().maxLevel, level))
	kv(player):set("level", level)
	kv(player):set("exp", 0)
end

function M.describe(player)
	local level = M.getLevel(player)
	if level >= cfg().maxLevel then
		return string.format("Mineracao: nivel %d (maximo).", level)
	end
	return string.format("Mineracao: nivel %d, exp %d/%d.", level, M.getExp(player), M.expToNext(level))
end

-- ---------------------------------------------------------------- opcode

function M.send(player, ...)
	local parts = { ... }
	for i = 1, #parts do
		parts[i] = tostring(parts[i]):gsub("|", "/")
	end
	return player:sendExtendedOpcode(cfg().opcode, table.concat(parts, "|"))
end

-- ---------------------------------------------------------------- barra

-- Posição do ponteiro (0..barSize) depois de elapsedMs, começando em 0 e indo
-- para a direita, batendo e voltando nas pontas. O cliente usa a mesma fórmula.
function M.pointerAt(speed, elapsedMs)
	local size = cfg().barSize
	local d = (speed * elapsedMs / 1000) % (2 * size)
	if d > size then
		d = 2 * size - d
	end
	return d
end

-- "miss", "hit" ou "perfect", e a distância até o centro em ms (para o log)
function M.judge(challenge, elapsedMs)
	local p = M.pointerAt(challenge.speed, elapsedMs)
	local dist = math.abs(p - challenge.center)
	local offsetMs = dist / challenge.speed * 1000
	if dist <= challenge.width * cfg().perfectFraction / 2 then
		return "perfect", offsetMs, p
	elseif dist <= challenge.width / 2 then
		return "hit", offsetMs, p
	end
	return "miss", offsetMs, p
end

-- ---------------------------------------------------------------- log

local function appendLine(file, line)
	local f = io.open(file, "a")
	if not f then
		logger.warn("[Apteris] Mineracao: nao consegui abrir {}", file)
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

function M.alert(player, reason)
	local line = string.format("%s ALERTA player=%s guid=%d %s", os.date("%Y-%m-%d %H:%M:%S"), player:getName(), player:getGuid(), reason)
	appendLine(cfg().alertLogFile, line)
	logger.warn("[Apteris] Mineracao: {}", line)
end

-- Registra o tempo de reação de cada resposta e procura padrões estranhos.
-- Só registra: nenhuma punição automática.
function M.logReaction(player, challenge, elapsedMs, serverElapsedMs, result, offsetMs)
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
	appendLine(cfg().reactionLogFile, line)

	local guid = player:getGuid()
	local stats = M.reactionStats[guid] or { offsets = {}, elapsed = {} }
	M.reactionStats[guid] = stats

	if elapsedMs < cfg().alertMinElapsedMs then
		M.alert(player, string.format("resposta rapida demais: %d ms (cid=%s)", elapsedMs, challenge.id))
	end

	if result ~= "miss" then
		table.insert(stats.offsets, offsetMs)
		if #stats.offsets > cfg().alertWindow then
			table.remove(stats.offsets, 1)
		end
		if #stats.offsets >= cfg().alertWindow then
			local sd = stddev(stats.offsets)
			if sd < cfg().alertMaxOffsetStdMs then
				M.alert(player, string.format("acertos uniformes demais: desvio %.1f ms nos ultimos %d acertos", sd, #stats.offsets))
				stats.offsets = {}
			end
		end
	end
end

-- ---------------------------------------------------------------- picareta

function M.wearPick(player)
	local pick = player:getItemById(cfg().pickId, true)
	if not pick then
		return false
	end
	local wear = (pick:getCustomAttribute("apteris_wear") or 0) + cfg().wearPerMiss
	if wear >= cfg().wearBreakAt then
		pick:remove(1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Sua picareta quebrou de tanto bater errado.")
		return true
	end
	pick:setCustomAttribute("apteris_wear", wear)
	return false
end

logger.info("[Apteris] Mineracao: biblioteca carregada")
