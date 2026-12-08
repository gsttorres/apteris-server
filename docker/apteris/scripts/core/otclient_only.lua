-- Apteris: só o nosso OTClient pode jogar.
-- Quem entrar com outro cliente recebe um aviso e é desconectado.

local KICK_DELAY_MS = 3000

local function kick(playerId)
	local player = Player(playerId)
	if player then
		player:remove()
	end
end

local otclientOnly = CreatureEvent("ApterisOTClientOnly")

function otclientOnly.onLogin(player)
	if player:isUsingOtClient() then
		return true
	end
	local client = player:getClient()
	logger.info("[Apteris] {} entrou com cliente nao permitido (os={}, versao={}): desconectando", player:getName(), client and client.os or "?", client and client.version or "?")
	player:popupFYI("O Apteris so pode ser jogado com o cliente oficial do Apteris (OTClient).\nBaixe o cliente do Apteris e entre de novo.")
	player:sendTextMessage(MESSAGE_FAILURE, "Use o cliente oficial do Apteris (OTClient). Voce sera desconectado.")
	addEvent(kick, KICK_DELAY_MS, player:getId())
	return true
end

otclientOnly:register()
