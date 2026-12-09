-- Apteris: professions - registry, level, experience and messages.
--
-- A profession is one table given to P.register(). See mining.lua for a full
-- example; fishing and gathering plug in the same way. Required fields:
--   id, name, icon (item id shown by the client), maxLevel, kvScope,
--   expToNext(level), minigame (settings, see minigame.lua), messages

ApterisProfessions = ApterisProfessions or {}
local P = ApterisProfessions

P.opcode = 50
P.list = {} -- in registration order
P.byId = {}

-- State that must survive /reload scripts
P.sessions = P.sessions or {} -- [playerId] = open minigame
P.targetLocks = P.targetLocks or {} -- [posKey] = playerId working that spot
P.depleted = P.depleted or {} -- [posKey] = original item id of a depleted node
P.reactionStats = P.reactionStats or {}
P.challengeCounter = P.challengeCounter or 0
P.progress = P.progress or {} -- [posKey][guid] = rounds already played on that node
P.lastList = P.lastList or {}
P.pingSentAt = P.pingSentAt or {}

function P.register(def)
	assert(def.id and def.name and def.maxLevel and def.kvScope and def.expToNext and def.messages, "incomplete profession")
	P.byId[def.id] = def
	table.insert(P.list, def)
	logger.info("[Apteris] Profession registered: {}", def.name)
	return def
end

function P.get(id)
	return P.byId[id]
end

function P.posKey(pos)
	return string.format("%d,%d,%d", pos.x, pos.y, pos.z)
end

function P.isAdjacent(player, pos)
	local p = player:getPosition()
	return p.z == pos.z and math.abs(p.x - pos.x) <= 1 and math.abs(p.y - pos.y) <= 1
end

-- ---------------------------------------------------------------- level / exp

local function kv(player, prof)
	return player:kv():scoped(prof.kvScope)
end

function P.getLevel(player, prof)
	return kv(player, prof):get("level") or 1
end

function P.getExp(player, prof)
	return kv(player, prof):get("exp") or 0
end

local function save(player, prof, level, exp)
	kv(player, prof):set("level", level)
	kv(player, prof):set("exp", exp)
	P.sendProfession(player, prof)
end

function P.levelUp(player, prof, level)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You advanced to %s level %d!", prof.name:lower(), level))
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	if prof.onLevelUp then
		prof.onLevelUp(player, level)
	end
end

-- Adds experience and levels up. Returns level, exp left over, levels gained.
function P.addExp(player, prof, amount)
	local level = P.getLevel(player, prof)
	local exp = P.getExp(player, prof) + amount
	local gained = 0
	while level < prof.maxLevel and exp >= prof.expToNext(level) do
		exp = exp - prof.expToNext(level)
		level = level + 1
		gained = gained + 1
	end
	if level >= prof.maxLevel then
		level = prof.maxLevel
		exp = 0
	end
	save(player, prof, level, exp)
	if gained > 0 then
		P.levelUp(player, prof, level)
	end
	return level, exp, gained
end

function P.setLevel(player, prof, level)
	save(player, prof, math.max(1, math.min(prof.maxLevel, math.floor(level))), 0)
end

function P.describe(player, prof)
	local level = P.getLevel(player, prof)
	if level >= prof.maxLevel then
		return string.format("%s: level %d (max).", prof.name, level)
	end
	return string.format("%s: level %d, exp %d/%d.", prof.name, level, P.getExp(player, prof), prof.expToNext(level))
end
