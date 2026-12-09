-- Apteris: professions - resource nodes (veins, plants, ...).
--
-- A node is any map item with the action id of a resource. The item keeps the
-- look chosen in the map editor; when worked it turns into resource.depletedId
-- and comes back after resource.respawnSeconds. Nodes are never spawned by the
-- script, so a restart just loads them from the map again.

local P = ApterisProfessions

P.resources = {} -- [actionId] = resource
P.resourceByKey = {} -- ["mining:iron"] = resource
P.materials = {} -- [itemId] = resource. Hook for the Forge/crafting later.

local function problemWith(res)
	if not res.key or not res.actionId or not res.nodeId or not res.depletedId or not res.respawnSeconds or not res.exp or not res.drops then
		return "missing field"
	end
	if res.nodeId == res.depletedId then
		return "nodeId and depletedId must be different"
	end
	if P.resources[res.actionId] then
		return "action id already used by " .. P.resources[res.actionId].key
	end
	for _, drop in ipairs(res.drops) do
		if not drop.itemId or ItemType(drop.itemId):getId() == 0 then
			return "invalid drop item " .. tostring(drop.itemId)
		end
	end
	return nil
end

function P.registerResource(prof, res)
	if res.enabled == false then
		return
	end
	local problem = problemWith(res)
	if problem then
		logger.error("[Apteris] {}: resource '{}' ignored: {}", prof.name, tostring(res.key), problem)
		return
	end
	res.prof = prof
	P.resources[res.actionId] = res
	P.resourceByKey[prof.id .. ":" .. res.key] = res
	for _, drop in ipairs(res.drops) do
		P.materials[drop.itemId] = P.materials[drop.itemId] or res
	end
	logger.info("[Apteris] {}: resource '{}' on action id {}", prof.name, res.key, res.actionId)
end

local function resourceOf(item, prof)
	if type(item) ~= "userdata" or not item.isItem or not item:isItem() then
		return nil
	end
	local res = P.resources[item:getActionId()]
	return res and res.prof == prof and res or nil
end

-- Looks for a node of the profession: first the target, then the whole square,
-- because the client may aim at another item lying there (grass, plants...).
-- Returns item, resource, depleted.
function P.findNode(prof, target, pos)
	local res = resourceOf(target, prof)
	if res then
		return target, res, target:getId() == res.depletedId
	end
	local tile = pos and Tile(pos)
	if not tile then
		return nil
	end
	local things = { tile:getGround() }
	for _, item in ipairs(tile:getItems() or {}) do
		table.insert(things, item)
	end
	for _, item in ipairs(things) do
		res = resourceOf(item, prof)
		if res then
			return item, res, item:getId() == res.depletedId
		end
	end
	return nil
end

function P.createNode(res, pos)
	local item = Game.createItem(res.nodeId, 1, pos)
	if not item then
		return nil
	end
	item:setActionId(res.actionId)
	pos:sendMagicEffect(CONST_ME_MAGIC_GREEN)
	return item
end

function P.respawnNode(x, y, z, actionId)
	local pos = Position(x, y, z)
	local key = P.posKey(pos)
	local originalId = P.depleted[key]
	local res = P.resources[actionId]
	P.depleted[key] = nil
	if not originalId or not res then
		return
	end
	local item, _, depleted = P.findNode(res.prof, nil, pos)
	if item and depleted then
		item:transform(originalId)
		item:setActionId(actionId)
		pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
end

function P.depleteNode(item, res)
	local pos = item:getPosition()
	P.depleted[P.posKey(pos)] = item:getId()
	item:transform(res.depletedId)
	item:setActionId(res.actionId)
	pos:sendMagicEffect(CONST_ME_BLOCKHIT)
	addEvent(P.respawnNode, res.respawnSeconds * 1000, pos.x, pos.y, pos.z, res.actionId)
end

-- Rolls the drops, gives the experience, depletes the node.
local function harvest(player, item, res, allPerfect)
	local prof = res.prof
	local exp = res.exp
	if allPerfect then
		exp = math.floor(exp * (1 + (prof.perfectBonus or 0)) + 0.5)
	end
	P.depleteNode(item, res)

	local got = {}
	for _, drop in ipairs(res.drops) do
		if math.random() * 100 < (drop.chance or 100) then
			local min = drop.min or 1
			local count = math.random(min, drop.max or min)
			player:addItem(drop.itemId, count)
			table.insert(got, string.format("%dx %s", count, ItemType(drop.itemId):getName()))
		end
	end
	P.addExp(player, prof, exp)

	local loot = #got > 0 and string.format(prof.messages.success, table.concat(got, ", ")) or prof.messages.empty
	return string.format("%s +%d %s exp%s. %s", loot, exp, prof.name:lower(), allPerfect and " (perfect bonus)" or "", P.describe(player, prof))
end

-- Tries to work the node under the target. Returns false if there is none.
function P.useNode(player, prof, target, pos)
	local item, res, depleted = P.findNode(prof, target, pos)
	if not item then
		return false
	end
	if depleted then
		player:sendCancelMessage(prof.messages.depleted)
		return true
	end
	if P.getLevel(player, prof) < (res.level or 1) then
		player:sendCancelMessage(string.format("You need %s level %d for this.", prof.name:lower(), res.level))
		return true
	end

	local nodePos = item:getPosition()
	local function current()
		local found, foundRes, isDepleted = P.findNode(prof, nil, nodePos)
		if found and foundRes == res and not isDepleted then
			return found
		end
		return nil
	end
	return P.startMinigame(player, {
		prof = prof,
		pos = nodePos,
		isValid = function()
			return current() ~= nil
		end,
		onSuccess = function(who, allPerfect)
			return harvest(who, current(), res, allPerfect)
		end,
	})
end

-- NPC files call this to buy every drop of a profession that has a sellPrice.
function P.addToShop(shop, profId)
	local listed = {}
	for _, res in pairs(P.resources) do
		if res.prof.id == profId then
			for _, drop in ipairs(res.drops) do
				if drop.sellPrice and not listed[drop.itemId] then
					listed[drop.itemId] = true
					table.insert(shop, { itemName = ItemType(drop.itemId):getName(), clientId = drop.itemId, sell = drop.sellPrice })
				end
			end
		end
	end
end
