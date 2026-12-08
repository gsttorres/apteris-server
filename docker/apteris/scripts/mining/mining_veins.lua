-- Apteris: mineração — veios (criar, esgotar, renascer)

ApterisMining = ApterisMining or {}
local M = ApterisMining

local function cfg()
	return M.config
end

function M.isVein(item)
	return type(item) == "userdata" and item.isItem and item:isItem() and item:getId() == cfg().veinId and item:getActionId() == cfg().veinActionId
end

function M.isDepletedVein(item)
	return type(item) == "userdata" and item.isItem and item:isItem() and item:getId() == cfg().depletedId and item:getActionId() == cfg().veinActionId
end

function M.getVeinAt(pos)
	local tile = Tile(pos)
	if not tile then
		return nil
	end
	local item = tile:getItemById(cfg().veinId)
	if M.isVein(item) then
		return item
	end
	return nil
end

function M.getDepletedVeinAt(pos)
	local tile = Tile(pos)
	if not tile then
		return nil
	end
	local item = tile:getItemById(cfg().depletedId)
	if M.isDepletedVein(item) then
		return item
	end
	return nil
end

function M.createVein(pos)
	local item = Game.createItem(cfg().veinId, 1, pos)
	if not item then
		return nil
	end
	item:setActionId(cfg().veinActionId)
	pos:sendMagicEffect(CONST_ME_MAGIC_GREEN)
	return item
end

local function respawn(pos)
	local tile = Tile(pos)
	if not tile then
		return
	end
	local item = tile:getItemById(cfg().depletedId)
	if M.isDepletedVein(item) then
		item:transform(cfg().veinId)
		item:setActionId(cfg().veinActionId)
		pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
end

function M.depleteVein(item)
	local pos = item:getPosition()
	item:transform(cfg().depletedId)
	item:setActionId(cfg().veinActionId)
	pos:sendMagicEffect(CONST_ME_BLOCKHIT)
	addEvent(respawn, cfg().respawnSeconds * 1000, Position(pos.x, pos.y, pos.z))
end

logger.info("[Apteris] Mineracao: veios carregados")
