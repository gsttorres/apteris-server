-- Apteris: professions - server <-> client channel (extended opcode 50).
-- Fields are separated by "|". <prof> is the profession id ("mining").
--
-- Server -> client:
--   start|<prof>|id|speed|center|width|perfectWidth|round|rounds|timeoutMs|barSize|chance|results so far (ore,stone,miss)
--   round|<prof>|round|miss/hit/perfect|ore/stone/miss|pointer
--   end|<prof>|reason|message
--   prof|<prof>|name|level|maxLevel|exp|expToNext|iconItemId     one per profession
--   open        opens the professions panel
--   ping|text
-- Client -> server:
--   hit|<prof>|id|ms      cancel|<prof>|id      list      pong|text

local P = ApterisProfessions

function P.send(player, ...)
	local parts = { ... }
	for i = 1, #parts do
		parts[i] = tostring(parts[i]):gsub("|", "/")
	end
	return player:sendExtendedOpcode(P.opcode, table.concat(parts, "|"))
end

function P.sendProfession(player, prof)
	if not player:isUsingOtClient() then
		return
	end
	local level = P.getLevel(player, prof)
	local nextExp = level < prof.maxLevel and prof.expToNext(level) or 0
	P.send(player, "prof", prof.id, prof.name, level, prof.maxLevel, P.getExp(player, prof), nextExp, prof.icon or 0)
end

local opcodeEvent = CreatureEvent("ApterisProfessionsOpcode")

function opcodeEvent.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= P.opcode or #buffer > 200 then
		return
	end
	local parts = buffer:split("|")
	local kind = parts[1]
	local playerId = player:getId()
	if kind == "hit" then
		P.onClientHit(player, parts[2], parts[3], parts[4])
	elseif kind == "cancel" then
		P.onClientCancel(player)
	elseif kind == "list" then
		local now = systemTime()
		if now - (P.lastList[playerId] or 0) < 500 then
			return
		end
		P.lastList[playerId] = now
		for _, prof in ipairs(P.list) do
			P.sendProfession(player, prof)
		end
	elseif kind == "pong" then
		local sentAt = P.pingSentAt[playerId]
		if not sentAt then
			return
		end
		P.pingSentAt[playerId] = nil
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Opcode OK: the client answered '%s' in %d ms.", parts[2] or "", systemTime() - sentAt))
	end
end

opcodeEvent:register()

local loginEvent = CreatureEvent("ApterisProfessionsLogin")

function loginEvent.onLogin(player)
	player:registerEvent("ApterisProfessionsOpcode")
	player:registerEvent("ApterisProfessionsLogout")
	return true
end

loginEvent:register()

local logoutEvent = CreatureEvent("ApterisProfessionsLogout")

function logoutEvent.onLogout(player)
	P.dropSession(player)
	P.lastList[player:getId()] = nil
	P.pingSentAt[player:getId()] = nil
	return true
end

logoutEvent:register()
