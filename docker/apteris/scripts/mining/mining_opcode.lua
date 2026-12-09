-- Apteris: mineração — canal servidor <-> cliente (extended opcode)
--
-- Cliente -> servidor:
--   hit|<id>|<ms>      resposta do minigame
--   cancel|<id>        fechou a janela
--   pong|<texto>       resposta do teste /minetest

ApterisMining = ApterisMining or {}
local M = ApterisMining

local opcodeEvent = CreatureEvent("ApterisMiningOpcode")

function opcodeEvent.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= M.config.opcode then
		return
	end
	if #buffer > 200 then
		return
	end
	local parts = buffer:split("|")
	local kind = parts[1]
	if kind == "hit" then
		M.onClientHit(player, parts[2], parts[3])
	elseif kind == "cancel" then
		M.onClientCancel(player, parts[2])
	elseif kind == "pong" then
		local sentAt = M.pingSentAt and M.pingSentAt[player:getId()]
		local rtt = sentAt and (systemTime() - sentAt) or -1
		if M.pingSentAt then
			M.pingSentAt[player:getId()] = nil
		end
		logger.info("[Apteris] Mineracao: pong de {} ({}), ida e volta {} ms", player:getName(), parts[2] or "", rtt)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Opcode OK: the client answered '%s' in %d ms.", parts[2] or "", rtt))
	end
end

opcodeEvent:register()

local loginEvent = CreatureEvent("ApterisMiningLogin")

function loginEvent.onLogin(player)
	player:registerEvent("ApterisMiningOpcode")
	player:registerEvent("ApterisMiningLogout")
	return true
end

loginEvent:register()

local logoutEvent = CreatureEvent("ApterisMiningLogout")

function logoutEvent.onLogout(player)
	M.dropSession(player)
	return true
end

logoutEvent:register()

logger.info("[Apteris] Mineracao: eventos de opcode registrados")
