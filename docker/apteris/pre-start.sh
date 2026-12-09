#!/bin/bash -e
cd /canary
sed -i 's/^rateUseStages = .*/rateUseStages = true/' config.lua
sed -i 's/^lowLevelBonusExp = .*/lowLevelBonusExp = 0/' config.lua
sed -i 's/^freePremium = .*/freePremium = true/' config.lua
# XP Gain Rate do cliente mostra 100% de base (sem embutir a rate)
sed -i 's/^experienceDisplayRates = .*/experienceDisplayRates = false/' config.lua
# pasta para os logs do Apteris (fica no volume de dados do servidor)
mkdir -p /data/apteris
exec /canary/start.sh
