# Apteris: rates

| O quê | Valor | Onde |
|---|---|---|
| Experiência (stage) | 1x em todos os níveis | `stages.lua` |
| Skill / magic | 0.3x / 0.2x | `stages.lua` |
| XP de cada monstro (bosses inclusos) | 0.5 do original | `lib/apteris_config.lua` (`APTERIS_MONSTER_EXP_MULT`) |
| XP Gain Rate no cliente | base 100% | `pre-start.sh` (`experienceDisplayRates = false`) |

O multiplicador é aplicado no registro dos monstros
(`data/scripts/lib/register_monster_type.lua`). Os dois arquivos de lib entram no
container por `docker-compose.override.yml`. O XP de quests não passa por ele.

Para mudar o multiplicador: edite `lib/apteris_config.lua` e rode, em `~/apteris/docker`,
`docker compose restart server`.

## Rollback (voltar para stage 0.5x e monstros com XP cheio)

1. `stages.lua`: `multiplier = 0.5` em `experienceStages`.
2. `lib/apteris_config.lua`: `APTERIS_MONSTER_EXP_MULT = 1`.
3. `pre-start.sh`: apague a linha do `experienceDisplayRates`.
4. Em `~/apteris/docker`: `docker compose up -d --force-recreate server`.
   O `force-recreate` é necessário: o `config.lua` fica dentro do container e um
   `restart` simples manteria o valor antigo.
5. Confira: `docker logs --tail 50 otbr-server-1`.
