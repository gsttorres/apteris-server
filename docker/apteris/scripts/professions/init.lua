-- Apteris: professions. Loads the files in a fixed order: the server ignores
-- "lib" folders by itself, so only this file is loaded automatically.

local path = DATA_DIRECTORY .. "/scripts/apteris/professions/lib/"
for _, file in ipairs({ "framework", "minigame", "nodes", "opcode", "mining", "commands" }) do
	dofile(path .. file .. ".lua")
end
