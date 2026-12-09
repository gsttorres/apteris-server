-- Apteris: mineração — comandos de teste
--   /minevein (/mineveio) (GM) cria um veio no quadrado à sua frente
--   /mining (/minerar)    mostra seu nível e exp de mineração
--   /mining <nivel>       (GM) define seu nível de mineração (teste)
--   /minetest            (GM) testa o canal com o cliente (ida e volta)

ApterisMining = ApterisMining or {}
local M = ApterisMining

local createVein = TalkAction("/minevein", "/mineveio")

function createVein.onSay(player, words, param)
	logCommand(player, words, param)
	local pos = player:getPosition()
	pos:getNextPosition(player:getDirection())
	local tile = Tile(pos)
	if not tile or not tile:getGround() then
		player:sendCancelMessage("You cannot create a vein there.")
		return true
	end
	if tile:getTopCreature() then
		player:sendCancelMessage("Someone is standing on that square.")
		return true
	end
	if M.getVeinAt(pos) then
		player:sendCancelMessage("There is already a vein there.")
		return true
	end
	local vein = M.createVein(pos)
	if not vein then
		player:sendCancelMessage("Could not create the vein.")
		return true
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Vein created at %d, %d, %d. Use a pick on it.", pos.x, pos.y, pos.z))
	return true
end

createVein:separator(" ")
createVein:groupType("gamemaster")
createVein:register()

local miningInfo = TalkAction("/mining", "/minerar")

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
		player:sendCancelMessage("Your client is not OTClient.")
		return true
	end
	M.pingSentAt = M.pingSentAt or {}
	M.pingSentAt[player:getId()] = systemTime()
	M.send(player, "ping", param ~= "" and param or "hello")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ping sent to the client on opcode " .. M.config.opcode .. ".")
	return true
end

opcodeTest:separator(" ")
opcodeTest:groupType("gamemaster")
opcodeTest:register()
