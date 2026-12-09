-- Apteris: every character learns the spells of its vocation automatically.
--
-- O servidor roda com toggleLearnSpells = true: sem aprender, nenhuma spell sai.
-- Aqui o jogador aprende no login, ao subir de level (ou magic level) e ao mudar de
-- vocacao. O requisito (vocacao, level, magic level) vem da propria spell, via canLearnSpell.
--
-- As spells da Wheel of Destiny e dos santuarios do monk (needLearn) ficam de fora:
-- elas continuam vindo da Wheel e das quests.
--
-- A lista SPELLS e gerada por docker/apteris/tools/gen_spell_list.py; nao editar a mao.

-- BEGIN GENERATED
local SPELLS = {
	{ "Swift Jab", "exori infir pug" }, -- 0
	{ "Tiger Clash", "exori infir nia" }, -- 0
	{ "Arrow Call", "exevo infir con" }, -- 1
	{ "Bruise Bane", "exura infir ico" }, -- 1
	{ "Buzz", "exori infir vis" }, -- 1
	{ "Chill Out", "exevo infir frigo hur" }, -- 1
	{ "Lesser Ethereal Spear", "exori infir con" }, -- 1
	{ "Lesser Front Sweep", "exori infir min" }, -- 1
	{ "Light Stone Shower Rune", "adori infir mas tera" }, -- 1
	{ "Lightest Magic Missile", "adori dis min vis" }, -- 1
	{ "Lightest Missile Rune", "adori infir vis" }, -- 1
	{ "Magic Patch", "exura infir" }, -- 1
	{ "Mud Attack", "exori infir tera" }, -- 1
	{ "Practise Fire Wave", "exevo dis flam hur" }, -- 1
	{ "Practise Healing", "exura dis" }, -- 1
	{ "Scorch", "exevo infir flam hur" }, -- 1
	{ "Apprentice's Strike", "exori min flam" }, -- 8
	{ "Find Person", "exiva" }, -- 8
	{ "House Door List", "aleta grav" }, -- 8
	{ "House Guest List", "aleta sio" }, -- 8
	{ "House Kick", "alana sio" }, -- 8
	{ "House Subowner List", "aleta som" }, -- 8
	{ "Light", "utevo lux" }, -- 8
	{ "Light Healing", "exura" }, -- 8
	{ "Wound Cleansing", "exura ico" }, -- 8
	{ "Magic Rope", "exani tera" }, -- 9
	{ "Cure Poison", "exana pox" }, -- 10
	{ "Energy Strike", "exori vis" }, -- 12
	{ "Levitate", "exani hur" }, -- 12
	{ "Conjure Arrow", "exevo con" }, -- 13
	{ "Great Light", "utevo gran lux" }, -- 13
	{ "Terra Strike", "exori tera" }, -- 13
	{ "Cancel Magic Shield", "exana vita" }, -- 14
	{ "Double Jab", "exori pug" }, -- 14
	{ "Flame Strike", "exori flam" }, -- 14
	{ "Food", "exevo pan" }, -- 14
	{ "Haste", "utani hur" }, -- 14
	{ "Magic Shield", "utamo vita" }, -- 14
	{ "Poison Field Rune", "adevo grav pox" }, -- 14
	{ "Cure Poison Rune", "adana pox" }, -- 15
	{ "Fire Field Rune", "adevo grav flam" }, -- 15
	{ "Ice Strike", "exori frigo" }, -- 15
	{ "Intense Healing Rune", "adura gran" }, -- 15
	{ "Light Magic Missile Rune", "adori min vis" }, -- 15
	{ "Brutal Strike", "exori ico" }, -- 16
	{ "Conjure Poisoned Arrow", "exevo con pox" }, -- 16
	{ "Convince Creature Rune", "adeta sio" }, -- 16
	{ "Death Strike", "exori mort" }, -- 16
	{ "Physical Strike", "exori moe ico" }, -- 16
	{ "Conjure Bolt", "exevo con mort" }, -- 17
	{ "Destroy Field Rune", "adito grav" }, -- 17
	{ "Energy Field Rune", "adevo grav vis" }, -- 18
	{ "Fire Wave", "exevo flam hur" }, -- 18
	{ "Greater Tiger Clash", "exori nia" }, -- 18
	{ "Heal Friend", "exura sio" }, -- 18
	{ "Ice Wave", "exevo frigo hur" }, -- 18
	{ "Restore Balance", "exura tio sio" }, -- 18
	{ "Blank Rune", "adori blank" }, -- 20
	{ "Challenge", "exeta res" }, -- 20
	{ "Intense Healing", "exura gran" }, -- 20
	{ "Strong Haste", "utani gran hur" }, -- 20
	{ "Virtue of Harmony", "utori virtu" }, -- 20
	{ "Virtue of Justice", "utito virtu" }, -- 20
	{ "Virtue of Sustain", "utura tio" }, -- 20
	{ "Disintegrate Rune", "adito tera" }, -- 21
	{ "Cure Electrification", "exana vis" }, -- 22
	{ "Creature Illusion", "utevo res ina" }, -- 23
	{ "Energy Beam", "exevo vis lux" }, -- 23
	{ "Ethereal Spear", "exori con" }, -- 23
	{ "Conjure Sniper Arrow", "exevo con hur" }, -- 24
	{ "Stalagmite Rune", "adori tera" }, -- 24
	{ "Ultimate Healing Rune", "adura vita" }, -- 24
	{ "Charge", "utani tempo hur" }, -- 25
	{ "Conjure Explosive Arrow", "exevo con flam" }, -- 25
	{ "Find Fiend", "exiva moe res" }, -- 25
	{ "Heavy Magic Missile Rune", "adori vis" }, -- 25
	{ "Poison Bomb Rune", "adevo mas pox" }, -- 25
	{ "Summon Creature", "utevo res" }, -- 25
	{ "Cancel Invisibility", "exana ina" }, -- 26
	{ "Ignite", "utori flam" }, -- 26
	{ "Ultimate Light", "utevo vis lux" }, -- 26
	{ "Animate Dead Rune", "adana mort" }, -- 27
	{ "Chameleon Rune", "adevo ina" }, -- 27
	{ "Fire Bomb Rune", "adevo mas flam" }, -- 27
	{ "Fireball Rune", "adori flam" }, -- 27
	{ "Holy Missile Rune", "adori san" }, -- 27
	{ "Soulfire Rune", "adevo res flam" }, -- 27
	{ "Wild Growth Rune", "adevo grav vita" }, -- 27
	{ "Icicle Rune", "adori frigo" }, -- 28
	{ "Stone Shower Rune", "adori mas tera" }, -- 28
	{ "Thunderstorm Rune", "adori mas vis" }, -- 28
	{ "Whirlwind Throw", "exori hur" }, -- 28
	{ "Great Energy Beam", "exevo gran vis lux" }, -- 29
	{ "Poison Wall Rune", "adevo mas grav pox" }, -- 29
	{ "Avalanche Rune", "adori mas frigo" }, -- 30
	{ "Cure Burning", "exana flam" }, -- 30
	{ "Great Fireball Rune", "adori mas flam" }, -- 30
	{ "Ultimate Healing", "exura vita" }, -- 30
	{ "Explosion Rune", "adevo mas hur" }, -- 31
	{ "Enchant Party", "utori mas sio" }, -- 32
	{ "Enlighten Party", "utevo mas sio" }, -- 32
	{ "Heal Party", "utura mas sio" }, -- 32
	{ "Magic Wall Rune", "adevo grav tera" }, -- 32
	{ "Protect Party", "utamo mas sio" }, -- 32
	{ "Train Party", "utito mas sio" }, -- 32
	{ "Conjure Piercing Bolt", "exevo con grav" }, -- 33
	{ "Fire Wall Rune", "adevo mas grav flam" }, -- 33
	{ "Groundshaker", "exori mas" }, -- 33
	{ "Electrify", "utori vis" }, -- 34
	{ "Berserk", "exori" }, -- 35
	{ "Divine Healing", "exura san" }, -- 35
	{ "Flurry of Blows", "exori mas pug" }, -- 35
	{ "Invisibility", "utana vid" }, -- 35
	{ "Mass Healing", "exura gran mas res" }, -- 36
	{ "Energy Bomb Rune", "adevo mas vis" }, -- 37
	{ "Energy Wave", "exevo vis hur" }, -- 38
	{ "Great Fire Wave", "exevo gran flam hur" }, -- 38
	{ "Terra Wave", "exevo tera hur" }, -- 38
	{ "Divine Missile", "exori san" }, -- 40
	{ "Inflict Wound", "utori kor" }, -- 40
	{ "Strong Ice Wave", "exevo gran frigo hur" }, -- 40
	{ "Conjure Wand of Darkness", "exevo gran mort" }, -- 41
	{ "Enchant Staff", "exeta vis" }, -- 41
	{ "Energy Wall Rune", "adevo mas grav vis" }, -- 41
	{ "Cure Bleeding", "exana kor" }, -- 45
	{ "Enchant Spear", "exeta con" }, -- 45
	{ "Sudden Death Rune", "adori gran mort" }, -- 45
	{ "Divine Caldera", "exevo mas san" }, -- 50
	{ "Envenom", "utori pox" }, -- 50
	{ "Recovery", "utura" }, -- 50
	{ "Paralyze Rune", "adana ani" }, -- 54
	{ "Lightning", "exori amp vis" }, -- 55
	{ "Protector", "utamo tempo" }, -- 55
	{ "Rage of the Skies", "exevo gran mas vis" }, -- 55
	{ "Swift Foot", "utamo tempo san" }, -- 55
	{ "Wrath of Nature", "exevo gran mas tera" }, -- 55
	{ "Conjure Power Bolt", "exevo con vis" }, -- 59
	{ "Blood Rage", "utito tempo" }, -- 60
	{ "Eternal Winter", "exevo gran mas frigo" }, -- 60
	{ "Hell's Core", "exevo gran mas flam" }, -- 60
	{ "Salvation", "exura gran san" }, -- 60
	{ "Sharpshooter", "utito tempo san" }, -- 60
	{ "Sweeping Takedown", "exori mas nia" }, -- 60
	{ "Chained Penance", "exori med pug" }, -- 70
	{ "Front Sweep", "exori min" }, -- 70
	{ "Holy Flash", "utori san" }, -- 70
	{ "Strong Flame Strike", "exori gran flam" }, -- 70
	{ "Strong Terra Strike", "exori gran tera" }, -- 70
	{ "Curse", "utori mort" }, -- 75
	{ "Cure Curse", "exana mort" }, -- 80
	{ "Intense Wound Cleansing", "exura gran ico" }, -- 80
	{ "Spirit Mend", "exura gran tio" }, -- 80
	{ "Strong Energy Strike", "exori gran vis" }, -- 80
	{ "Strong Ice Strike", "exori gran frigo" }, -- 80
	{ "Fierce Berserk", "exori gran" }, -- 90
	{ "Greater Flurry of Blows", "exori gran mas pug" }, -- 90
	{ "Strong Ethereal Spear", "exori gran con" }, -- 90
	{ "Ultimate Flame Strike", "exori max flam" }, -- 90
	{ "Ultimate Terra Strike", "exori max tera" }, -- 90
	{ "Intense Recovery", "utura gran" }, -- 100
	{ "Ultimate Energy Strike", "exori max vis" }, -- 100
	{ "Ultimate Ice Strike", "exori max frigo" }, -- 100
	{ "Annihilation", "exori gran ico" }, -- 110
	{ "Devastating Knockout", "exori gran nia" }, -- 125
	{ "Chivalrous Challenge", "exeta amp res" }, -- 150
	{ "Conjure Royal Star", "exevo gran con grav" }, -- 150
	{ "Focus Serenity", "utamo tio" }, -- 150
	{ "Mass Spirit Mend", "exura mas nia" }, -- 150
	{ "Mentor Other", "uteta tio" }, -- 150
	{ "Balanced Brawl", "exori mas res" }, -- 175
	{ "Monk familiar", "utevo gran res tio" }, -- 200
	{ "Summon Druid Familiar", "utevo gran res dru" }, -- 200
	{ "Summon Knight Familiar", "utevo gran res eq" }, -- 200
	{ "Summon Paladin Familiar", "utevo gran res sac" }, -- 200
	{ "Summon Sorcerer Familiar", "utevo gran res ven" }, -- 200
	{ "Divine Dazzle", "exana amp res" }, -- 250
	{ "Expose Weakness", "exori moe" }, -- 275
	{ "Sap Strength", "exori kor" }, -- 275
	{ "Fair Wound Cleansing", "exura med ico" }, -- 300
	{ "Nature's Embrace", "exura gran sio" }, -- 300
	{ "Restoration", "exura max vita" }, -- 300
}
-- END GENERATED

-- Acima disso, uma mensagem unica em vez de uma por spell.
local MAX_MESSAGES = 8

local function teach(player, announce)
	-- god e afins ja usam tudo; canLearnSpell diria "sim" para todas as vocacoes
	if player:getGroup():getAccess() then
		return
	end

	local learned = {}
	for _, spell in ipairs(SPELLS) do
		local name = spell[1]
		if not player:hasLearnedSpell(name) and player:canLearnSpell(name) then
			player:learnSpell(name)
			learned[#learned + 1] = spell
		end
	end

	if #learned == 0 then
		return
	end

	if not announce then
		logger.info("[Apteris] {} learned {} spells", player:getName(), #learned)
		return
	end

	if #learned > MAX_MESSAGES then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You have learned %d new spells.", #learned))
		return
	end
	for _, spell in ipairs(learned) do
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You have learned a new spell: %s (%s).", spell[1], spell[2]))
	end
end

local login = CreatureEvent("ApterisSpellsLogin")

function login.onLogin(player)
	teach(player, false)
	return true
end

login:register()

local advance = CreatureEvent("ApterisSpellsAdvance")

function advance.onAdvance(player, skill, oldLevel, newLevel)
	if (skill == SKILL_LEVEL or skill == SKILL_MAGLEVEL) and newLevel > oldLevel then
		teach(player, true)
	end
	return true
end

advance:register()

-- Sair de Rookgaard/Dawnport ou ser promovido nao dispara evento nenhum: envolve o
-- setVocation uma unica vez (o /reload roda este arquivo de novo).
local function teachById(playerId)
	local player = Player(playerId)
	if player then
		teach(player, true)
	end
end

if not ApterisOriginalSetVocation then
	ApterisOriginalSetVocation = Player.setVocation
end

function Player.setVocation(self, ...)
	local result = ApterisOriginalSetVocation(self, ...)
	if result then
		addEvent(teachById, 200, self:getId())
	end
	return result
end
