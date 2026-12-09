# Premium permanente e spells por level

Nada aqui vale antes de reiniciar o servidor e o site.

## O que faz

- **Spells** (`../scripts/spells/spells_by_level.lua`): o jogador aprende sozinho as spells da
  vocação no login, ao subir de level ou magic level e ao mudar de vocação. Antes ninguém tinha
  spell porque o servidor roda com `toggleLearnSpells = true` e `player_spells` estava vazia.
  As spells da Wheel e dos santuários do monk continuam vindo da Wheel e das quests.
- **Premium no servidor** (`../pre-start.sh`): `freePremium = true`.
- **Premium no banco** (`premium_on.sql`): todas as contas, e um trigger para as novas. É o que o
  login-server lê; ele não conhece o `freePremium`.
- **Site** (`~/apteris-site/docker/`): `freePremium` no `myaac-apteris-entrypoint.sh` e
  `patch_premium.php`, que tira os dias de premium das páginas.
- **Store** (`~/apteris-store`, branch `apteris-store`): sem a categoria "Premium Time".

Mudou alguma spell em `data/scripts/spells`? Rode `python3 docker/apteris/tools/gen_spell_list.py`.

## Deploy

Derruba quem estiver jogando por cerca de 30 segundos:

    bash ~/apteris/docker/apteris/premium/deploy.sh

Faz backup do banco em `~/apteris/backups/canary-premium-*.sql.gz`, aplica o SQL e reinicia
`server` e `myaac`.

## Rollback

    bash ~/apteris/docker/apteris/premium/rollback.sh
    cd ~/apteris && git revert --no-edit <commit deste README>
    cp ~/apteris/backups/premium-site-20261209-154945/myaac-apteris-entrypoint.sh ~/apteris-site/docker/
    git -C ~/apteris-store checkout -- data/modules/scripts/gamestore/catalog/init.lua
    cd ~/apteris/docker && docker compose restart server && docker compose up -d --no-deps --force-recreate myaac

O `--force-recreate` do site é para descartar os arquivos que o `patch_premium.php` alterou.
As spells já aprendidas ficam em `player_spells`; para apagar também, com o servidor parado:
`DELETE FROM player_spells`.
