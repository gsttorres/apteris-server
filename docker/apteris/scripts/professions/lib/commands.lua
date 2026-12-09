-- Apteris: professions - commands
--   /professions                every profession with level and exp, opens the panel
--   /mining (/minerar)          mining level and exp
--   /mining <level>             (GM) sets the mining level
--   /minevein [ore] (/mineveio) (GM) creates a vein in front of you (default: iron)
--   /minetest                   (GM) tests the channel with the client

local P = ApterisProfessions

local createVein = TalkAction("/minevein", "/mineveio")

function createVein.onSay(player, words, param)
	logCommand(player, words, param)
	local res = P.resourceByKey["mining:" .. (param ~= "" and param:lower() or "iron")]
	if not res then
		player:sendCancelMessage("There is no ore with that name.")
		return true
	end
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
	if P.findNode(res.prof, nil, pos) then
		player:sendCancelMessage("There is already a vein there.")
		return true
	end
	if not P.createNode(res, pos) then
		player:sendCancelMessage("Could not create the vein.")
		return true
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Vein '%s' created at %d, %d, %d. Use a pick on it.", res.key, pos.x, pos.y, pos.z))
	return true
end

createVein:separator(" ")
createVein:groupType("gamemaster")
createVein:register()

local professions = TalkAction("/professions")

function professions.onSay(player, words, param)
	for _, prof in ipairs(P.list) do
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, P.describe(player, prof))
	end
	if player:isUsingOtClient() then
		P.send(player, "open")
	end
	return true
end

professions:groupType("normal")
professions:register()

local miningInfo = TalkAction("/mining", "/minerar")

function miningInfo.onSay(player, words, param)
	local mining = P.get("mining")
	local level = tonumber(param)
	if level and player:getGroup():getAccess() then
		P.setLevel(player, mining, level)
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, P.describe(player, mining))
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
	P.pingSentAt[player:getId()] = systemTime()
	P.send(player, "ping", param ~= "" and param or "hello")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ping sent to the client on opcode " .. P.opcode .. ".")
	return true
end

opcodeTest:separator(" ")
opcodeTest:groupType("gamemaster")
opcodeTest:register()
