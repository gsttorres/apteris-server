-- Apteris: mining. The ores are in mining_ores.lua.

local P = ApterisProfessions

local PICK_ID = 3456
local WEAR_PER_MISS = 1
local WEAR_BREAK_AT = 40 -- the pick breaks after 40 misses

local mining = P.register({
	id = "mining",
	name = "Mining",
	icon = PICK_ID,
	kvScope = "mining", -- same as the prototype: nobody loses their level
	maxLevel = 100,
	expToNext = function(level)
		return math.floor(50 * (level ^ 1.5) + 0.5)
	end,
	perfectBonus = 0.5, -- +50% exp when every strike is perfect
	minigame = {}, -- only the values that differ from P.minigameDefaults
	messages = {
		busy = "You are already mining.",
		tooFar = "Get closer to the vein.",
		locked = "Someone else is already mining this vein.",
		timeout = "You took too long and stopped mining. The vein keeps your progress.",
		far = "You moved away from the vein.",
		cancel = "You stopped mining. The vein keeps your progress.",
		depleted = "This vein is depleted. It will come back in a few minutes.",
		success = "%d of %d strikes found ore: %s.",
		empty = "The vein crumbled and left nothing useful.", -- no strike found ore
	},
	-- Each miss wears the pick. Returns a message when the pick broke.
	onMiss = function(player)
		local pick = player:getItemById(PICK_ID, true)
		if not pick then
			return nil
		end
		local wear = (pick:getCustomAttribute("apteris_wear") or 0) + WEAR_PER_MISS
		if wear >= WEAR_BREAK_AT then
			pick:remove(1)
			return "Your pick broke from too many bad strikes."
		end
		pick:setCustomAttribute("apteris_wear", wear)
		return nil
	end,
})

for _, ore in ipairs(dofile(DATA_DIRECTORY .. "/scripts/apteris/professions/lib/mining_ores.lua")) do
	P.registerResource(mining, ore)
end

-- Wraps the global onUsePick (pick and toolgear): a vein is mined, anything
-- else behaves as usual. The original is kept only once, so /reload is safe.
if not P.originalOnUsePick then
	P.originalOnUsePick = onUsePick
end
if P.originalOnUsePick then
	onUsePick = function(player, item, fromPosition, target, toPosition, isHotkey)
		if P.useNode(player, mining, target, toPosition) then
			return true
		end
		return P.originalOnUsePick(player, item, fromPosition, target, toPosition, isHotkey)
	end
else
	logger.error("[Apteris] Mining: onUsePick does not exist, pick NOT bound")
end
