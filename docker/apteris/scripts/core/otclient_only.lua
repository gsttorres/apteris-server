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
	logger.info("[Apteris] {} logged in with a client that is not allowed (os={}, version={}): disconnecting", player:getName(), client and client.os or "?", client and client.version or "?")
	player:popupFYI("Apteris can only be played with the official Apteris client (OTClient).\nDownload the Apteris client and log in again.")
	player:sendTextMessage(MESSAGE_FAILURE, "Please use the official Apteris client (OTClient). You will be disconnected.")
	addEvent(kick, KICK_DELAY_MS, player:getId())
	return true
end

otclientOnly:register()
