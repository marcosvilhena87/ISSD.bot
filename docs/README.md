# ISSD.bot

Bot experimental em Lua para International Superstar Soccer Deluxe (USA), SNES, P1 contra CPU. Projetado para EmuHawk 2.11.1. Lê a WRAM e envia comandos ao controle 1. Não escreve na memória do jogo.

## Como jogar

1. Em Code → Download ZIP, baixe e extraia o projeto. Mantenha a pasta `src` ao lado de `main.lua`.
2. Abra a ROM no BizHawk com controle padrão de SNES. Desative outros scripts de controle.
3. Inicie uma partida P1 contra CPU. Em Tools → Lua Console, abra apenas main.lua.
4. Confira as coordenadas no painel. Com a bola em jogo, pressione K. Use U para retomar o controle e H para alternar o painel. Evite atalhos do emulador ou botões do controle mapeados nessas teclas.
5. Se a partida parar, use U, faça a cobrança ou avance o menu e pressione K ao voltar. A automação permanece habilitada após pausas até que seja desligada.

## Decisões

- memory.lua e players.lua leem o campo, a bola e os 22 jogadores. possession.lua prioriza o possuidor físico. ball.lua projeta a trajetória por poucos quadros.
- defense.lua persegue a bola, tenta fechar a linha para o gol e solicita troca com B quando há um companheiro mais próximo. O jogo escolhe o marcador.
- attack.lua conduz em direção ao gol. passing.lua avalia avanço, distância, espaço e adversários na linha de passe. A direção sugere o receptor ao jogo. shooting.lua usa distância e ângulo aproximado para acionar X.
- controller.lua envia os botões. main.lua limita a duração e a frequência das ações. debug.lua exibe o painel. Ajuste `src/config.lua` e reinicie o script para aplicar mudanças.

## Limites e validação

A referência é o [mapa de WRAM](https://github.com/marcosvilhena87/ISSD.mapping/blob/HEAD/docs/RAM_MAP.md) e a [ROM USA](https://github.com/marcosvilhena87/ISSD.mapping/blob/HEAD/TARGET_ROM.md). A ROM não está incluída. As dimensões do campo, o sentido de Y e os parâmetros de movimento precisam de conferência em partida. O bot estima o gol pelo centro e comprimento do campo.

Menus, faltas, impedimentos e pós-gol ficam a cargo do usuário. Na lateral, tenta B em direção ao receptor controlado quando outro jogador do time tem a bola. Se P1 for o cobrador, tenta A para dentro do campo. Na saída pela linha de fundo, só tenta A com P1 em posse física. A posse lógica pode ser imprecisa em bola neutra. O goleiro sem posse fica no controle do jogo ou do usuário. Não há garantia de partida completa sem intervenção.

Execute `lua tests/run.lua` na raiz com Lua 5.4. O teste simula as APIs do BizHawk e os dados de WRAM. Para validar no emulador, confira se o painel acompanha P1, se a direção inverte após o intervalo, se o jogador se aproxima da bola nos dois eixos e se U libera o controle imediatamente.
