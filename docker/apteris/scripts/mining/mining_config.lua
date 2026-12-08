-- Apteris: mineração com minigame (protótipo)
-- Configuração central. Todos os arquivos usam a tabela global ApterisMining,
-- e só leem a configuração em tempo de execução (a ordem de carga não importa).

ApterisMining = ApterisMining or {}

ApterisMining.config = {
	opcode = 50, -- extended opcode usado entre servidor e cliente
	minigame = true, -- false = minera direto, sem minigame (teste)

	-- Itens (Tibia 15.25, já existentes)
	pickId = 3456, -- pick
	veinId = 1778, -- "stone" avermelhada (veio ativo)
	depletedId = 1783, -- "stone" cinza (veio esgotado)
	oreId = 5880, -- "iron ore" (recompensa)
	veinActionId = 47001, -- marca os veios do Apteris

	respawnSeconds = 5 * 60, -- veio esgotado volta depois de 5 minutos

	-- Nível de mineração
	maxLevel = 100,
	expPerVein = 10,
	perfectBonus = 0.5, -- +50% se todos os acertos forem perfeitos

	-- Minigame (barra de 0 a 1000)
	barSize = 1000,
	hitsNeeded = 3,
	maxMissesInRow = 3,
	challengeTimeoutMs = 8000, -- desafio expira se ninguém responder
	pingSlackMs = 400, -- folga para latência
	futureSlackMs = 60, -- cliente não pode dizer que viu mais tempo do que passou
	speedMin = 650, -- unidades por segundo
	speedMax = 950,
	speedPerHit = 120, -- fica mais rápido a cada acerto
	zoneWidths = { 240, 190, 150 }, -- largura da área alvo por acerto
	perfectFraction = 0.3, -- parte central da área que conta como "perfeito"
	widthPerLevel = 0.6, -- +0.6 de largura por nível de mineração (ajuda leve)

	-- Desgaste da picareta
	wearPerMiss = 1,
	wearBreakAt = 40, -- com 40 erros a picareta quebra

	-- Log de tempos de reação (volume de dados do servidor)
	reactionLogFile = "/data/apteris/mining_reactions.log",
	alertLogFile = "/data/apteris/mining_alerts.log",
	alertMinElapsedMs = 120, -- resposta mais rápida que isso é suspeita
	alertWindow = 10, -- últimos N acertos analisados
	alertMaxOffsetStdMs = 6, -- desvio padrão do erro (ms) abaixo disso = uniforme demais
}

logger.info("[Apteris] Mineracao: config carregada (opcode {})", ApterisMining.config.opcode)
