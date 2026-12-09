#!/bin/bash -e
cd /canary
sed -i 's/^rateUseStages = .*/rateUseStages = true/' config.lua
sed -i 's/^lowLevelBonusExp = .*/lowLevelBonusExp = 0/' config.lua
sed -i 's/^freePremium = .*/freePremium = true/' config.lua
# pasta para os logs do Apteris (fica no volume de dados do servidor)
mkdir -p /data/apteris
exec /canary/start.sh
