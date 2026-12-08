#!/bin/bash -e
cd /canary
sed -i 's/^rateUseStages = .*/rateUseStages = true/' config.lua
exec /canary/start.sh
