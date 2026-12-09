-- Apteris: ORE TIERS. To add an ore, edit only this table (see ../README.md)
-- and restart the server. Place the vein in the map editor with the actionId.

return {
	{
		key = "iron", -- name used by /minevein iron
		actionId = 47001, -- put this action id on the vein in the map editor
		level = 1, -- mining level required
		nodeId = 1778, -- look of the vein created by /minevein (on the map any item works)
		depletedId = 1783, -- look while depleted
		respawnSeconds = 5 * 60,
		exp = 10,
		drops = {
			-- rolled for each strike that finds ore (30% to 60%, see P.getOreChance in nodes.lua)
			-- chance in %; sellPrice = gold paid by Uzgod (without it, Uzgod does not buy)
			{ itemId = 5880, chance = 100, min = 1, max = 1, sellPrice = 100 }, -- iron ore
		},
	},

	-- Placeholders: fill in the item ids (itemId = 0) and set enabled = true.
	{
		key = "tier2",
		enabled = false,
		actionId = 47002,
		level = 20,
		nodeId = 1778,
		depletedId = 1783,
		respawnSeconds = 10 * 60,
		exp = 25,
		drops = {
			{ itemId = 0, chance = 100, min = 1, max = 1, sellPrice = 250 },
			{ itemId = 5880, chance = 25, min = 1, max = 2, sellPrice = 100 }, -- 25% for 1-2 extra iron ore
		},
	},
	{
		key = "tier3",
		enabled = false,
		actionId = 47003,
		level = 50,
		nodeId = 1778,
		depletedId = 1783,
		respawnSeconds = 20 * 60,
		exp = 60,
		drops = {
			{ itemId = 0, chance = 100, min = 1, max = 1, sellPrice = 800 },
		},
	},
}
