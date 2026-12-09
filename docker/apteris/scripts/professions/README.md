# Profissões do Apteris

Hoje só existe a mineração. Pesca e coleta vão usar a mesma base.

## Adicionar um minério

1. Abra `lib/mining_ores.lua`. Só esse arquivo precisa mudar.
2. Copie um bloco, ou ligue um dos exemplos trocando `enabled = false` por `true`, e preencha:

| Campo | O que é |
|---|---|
| `key` | nome curto, usado em `/minevein <nome>` |
| `actionId` | número do veio no mapa, um por minério (**47001 a 47099** para mineração) |
| `level` | nível de mineração exigido |
| `nodeId` | aparência do veio criado por `/minevein` |
| `depletedId` | aparência do veio esgotado (diferente da do veio cheio) |
| `respawnSeconds` | segundos até o veio voltar |
| `exp` | experiência do veio inteiro (+50% se as 3 batidas forem perfeitas) |
| `drops` | o que cai a cada batida que acha minério: `itemId`, `chance` em %, `min`, `max` e `sellPrice` |

Cada linha de `drops` é sorteada separadamente. Com `sellPrice`, o NPC Uzgod
(Kazordoon) compra o item por esse valor. Sem ele, o Uzgod não compra.

3. Em `~/apteris/docker`, reinicie: `docker compose restart server`.
   O log deve mostrar `[Apteris] Mining: resource '<key>' on action id <número>`.
   Se algo estiver errado, o minério é ignorado e o log diz o motivo.

## Como funciona a extração

- Cada veio leva **3 batidas** (`rounds`, em `lib/minigame.lua`), cada uma mais rápida e com alvo menor.
- Batida certa tem **30%** de chance de achar minério; batida errada não acha nada. Um veio dá de 0 a 3 minérios.
- A chance nunca passa de **60%** (`P.chanceBase` e `P.chanceMax`, em `lib/nodes.lua`). Os bônus futuros entram
  em `P.getOreChanceBonus(player, prof, res)`, que hoje devolve 0.
- A experiência, os minérios e o esgotamento só vêm depois da 3ª batida. A experiência é proporcional
  às batidas certas (ferro: 3, 7 ou 10; 15 com todas perfeitas; nenhuma certa = 0).
- Quem para no meio (cancela, anda ou demora) não ganha nada, e o veio continua cheio. Ao voltar,
  continua da mesma batida, para ninguém cancelar e tentar a sorte de novo.

## Colocar o veio no mapa (RME)

1. Ponha na caverna a pedra que quiser, desde que o jogador não consiga empurrar
   nem pegar (a 1778 serve). Não use a mesma pedra do `depletedId`.
2. Clique nela com o botão direito e abra **Properties**.
3. Em **Action ID**, escreva o número do minério (ferro = `47001`) e confirme.
4. Salve o mapa, troque o arquivo no servidor e reinicie.

Quando minerada, a pedra vira a `depletedId`. Depois do tempo, volta a ser a pedra
que você colocou. Ao reiniciar o servidor, todos os veios voltam cheios.

## Testar no jogo

- `/i 3456` (GM): cria uma picareta.
- `/minevein` ou `/minevein <nome>` (GM): cria um veio à sua frente (some ao reiniciar).
- `/mining 50` (GM): muda seu nível de mineração. `/mining` só mostra.
- `/professions`: lista todas as profissões e abre o painel no cliente.
- `/minetest` (GM): testa a comunicação com o cliente.

## Para quem for programar

- Cada profissão é registrada com `ApterisProfessions.register` (exemplo em `lib/mining.lua`).
- Recursos: `registerResource`. Minigame: `startMinigame`. Protocolo: `lib/opcode.lua`.
- Faixas de action id: mineração 47001-47099, pesca 47101-47199, coleta 47201-47299.
- Forja: `ApterisProfessions.materials[itemId]` diz de qual recurso o item veio. Ainda não é usado.
- Servidor e cliente precisam ser atualizados juntos: o cliente antigo não entende o protocolo novo.
