-- Apteris: titles shown above the character name.
--
-- Staff titles come from the tables below, everyone else shows the title chosen in
-- the Cyclopedia (Canary's own title system). The client asks for the players it
-- sees and draws the answer.
--
-- Extended opcode 53:
--   client -> server   get|<creature id>,<creature id>,...
--   server -> client   titles|<creature id>;<style>;<text>|...     empty text = no title
-- Styles: god, adm, gm, player (fonts in the client's modules/game_titles).

local OPCODE = 53
local MAX_IDS = 60
local MIN_INTERVAL_MS = 200

local TEXT = { god = "GOD", adm = "ADM", gm = "GM" }
local BY_NAME = { Samtor = "god" } -- wins over the group
local BY_GROUP = { [4] = "gm", [5] = "gm", [6] = "adm" } -- ids of data/XML/groups.xml

local lastAsk = {}

local function titleOf(player)
	local style = BY_NAME[player:getName()] or BY_GROUP[player:getGroup():getId()]
	if style then
		return style, TEXT[style]
	end
	local current = player:kv():scoped("titles"):get("current-title") or 0
	if current ~= 0 then
		for _, title in ipairs(player:getTitles()) do
			if title.id == current then
				return "player", title.name
			end
		end
	end
	return "player", ""
end

local opcodeEvent = CreatureEvent("ApterisTitlesOpcode")

function opcodeEvent.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE or #buffer > 1000 then
		return
	end
	local ids = buffer:match("^get|([%d,]+)$")
	local now = systemTime()
	if not ids or now - (lastAsk[player:getId()] or 0) < MIN_INTERVAL_MS then
		return
	end
	lastAsk[player:getId()] = now

	local parts = {}
	for id in ids:gmatch("%d+") do
		if #parts >= MAX_IDS then
			break
		end
		local other = Player(tonumber(id))
		if other and player:canSeeCreature(other) then
			local style, text = titleOf(other)
			table.insert(parts, string.format("%s;%s;%s", id, style, (text:gsub("[|;]", " "))))
		end
	end
	if #parts > 0 then
		player:sendExtendedOpcode(OPCODE, "titles|" .. table.concat(parts, "|"))
	end
end

opcodeEvent:register()

local loginEvent = CreatureEvent("ApterisTitlesLogin")

function loginEvent.onLogin(player)
	player:registerEvent("ApterisTitlesOpcode")
	player:registerEvent("ApterisTitlesLogout")
	return true
end

loginEvent:register()

local logoutEvent = CreatureEvent("ApterisTitlesLogout")

function logoutEvent.onLogout(player)
	lastAsk[player:getId()] = nil
	return true
end

logoutEvent:register()
