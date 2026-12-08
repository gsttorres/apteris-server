-- Apteris: mineração — comandos de teste
--   /mineveio            (GM) cria um veio no quadrado à sua frente
--   /minerar             mostra seu nível e exp de mineração
--   /minerar <nivel>     (GM) define seu nível de mineração (teste)
--   /minetest            (GM) testa o canal com o cliente (ida e volta)

ApterisMining = ApterisMining or {}
local M = ApterisMining

local createVein = TalkAction("/mineveio")

function createVein.onSay(player, words, param)
	logCommand(player, words, param)
	local pos = player:getPosition()
	pos:getNextPosition(player:getDirection())
	local tile = Tile(pos)
	if not tile or not tile:getGround() then
		player:sendCancelMessage("Nao da para criar um veio ai.")
		return true
	end
	if tile:getTopCreature() then
		player:sendCancelMessage("Tem alguem nesse quadrado.")
		return true
	end
	if M.getVeinAt(pos) then
		player:sendCancelMessage("Ja existe um veio ai.")
		return true
	end
	local vein = M.createVein(pos)
	if not vein then
		player:sendCancelMessage("Nao consegui criar o veio.")
		return true
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Veio criado em %d, %d, %d. Use a picareta nele.", pos.x, pos.y, pos.z))
	return true
end

createVein:separator(" ")
createVein:groupType("gamemaster")
createVein:register()

local miningInfo = TalkAction("/minerar")

function miningInfo.onSay(player, words, param)
	local level = tonumber(param)
	if level and player:getGroup():getAccess() then
		M.setLevel(player, level)
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, M.describe(player))
	return true
end

miningInfo:separator(" ")
miningInfo:groupType("normal")
miningInfo:register()

local opcodeTest = TalkAction("/minetest")

function opcodeTest.onSay(player, words, param)
	if not player:isUsingOtClient() then
		player:sendCancelMessage("Seu cliente nao e o OTClient.")
		return true
	end
	M.pingSentAt = M.pingSentAt or {}
	M.pingSentAt[player:getId()] = systemTime()
	M.send(player, "ping", param ~= "" and param or "ola")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ping enviado ao cliente pelo opcode " .. M.config.opcode .. ".")
	return true
end

opcodeTest:separator(" ")
opcodeTest:groupType("gamemaster")
opcodeTest:register()
