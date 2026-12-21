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
- defense.lua fecha o caminho para o gol e pede a troca com R quando um jogador de linha tem vantagem na posição atual e na posição prevista da bola. O jogo escolhe o marcador. Perto do adversário com posse, usa B para disputar de frente ou de lado. Não aciona carrinhos. Veja o [manual do SNES, página 17](https://bdjogos.com.br/manuais/288-international-superstar-soccer-deluxe-super-nintendo-manual-bra.pdf#page=17).
- attack.lua conduz em direção ao gol. passing.lua avalia avanço, distância, espaço e adversários na linha de passe. A direção sugere o receptor ao jogo. shooting.lua usa distância e ângulo aproximado para acionar X.
- controller.lua envia os botões. main.lua limita a duração e a frequência das ações. debug.lua exibe o painel. Ajuste `src/config.lua` e reinicie o script para aplicar mudanças.

## Limites e validação

A referência é o [mapa de WRAM](https://github.com/marcosvilhena87/ISSD.mapping/blob/HEAD/docs/RAM_MAP.md) e a [ROM USA](https://github.com/marcosvilhena87/ISSD.mapping/blob/HEAD/TARGET_ROM.md). A ROM não está incluída. As dimensões do campo, o sentido de Y e os parâmetros de movimento precisam de conferência em partida. O bot estima o gol pelo centro e comprimento do campo.

Menus, impedimentos e pós-gol ficam a cargo do usuário. Na lateral, tenta B em direção ao receptor controlado quando outro jogador do time tem a bola. Se P1 for o cobrador, tenta A para dentro do campo. Na saída pela linha de fundo, distingue o escanteio pela posição da bola e exige posse física do time para cruzar. A posse lógica pode ser imprecisa em bola neutra. O goleiro sem posse fica no controle do jogo ou do usuário. Não há garantia de partida completa sem intervenção.

Execute `lua tests/run.lua` na raiz com Lua 5.4. O teste simula as APIs do BizHawk e os dados de WRAM. Para validar no emulador, confira se o painel acompanha P1, se a direção inverte após o intervalo, se o jogador se aproxima da bola nos dois eixos e se U libera o controle imediatamente.

## Ajuste da recuperação de bola

Em `src/config.lua`, as distâncias usam coordenadas do jogo e os intervalos contam quadros.

- `contato` (14) limita a distância da bola para usar B. `pausaContato` (20) limita a repetição.
- `distanciaTroca` (72) e `vantagemTroca` (34) definem quando pedir R. Aumente `troca` (30) se o cursor mudar com frequência excessiva.
- `previsao` (5) limita a projeção de bola solta. A previsão diminui com a aproximação do jogador.

Para comparar versões, repita as mesmas jogadas a partir de estados salvos e registre o tempo até a posse física do seu time, as faltas e as trocas de marcador. A posição relativa ao gol apenas estima se o contato vem por trás.

## Telemetria

Ao pressionar **K**, o bot abre três arquivos em `relatorios/`. **U** encerra a sessão e grava a linha final. O encerramento normal pelo Lua Console também solicita a gravação se o emulador oferecer `event.onexit`. Cada nova ativação gera outro conjunto, com data, hora e sufixo numérico. Para separar partidas, use U ao terminar cada uma e K no início da próxima.

- **eventos.csv** registra mudanças de estado, possuidor físico, perdas, recuperações e início de comandos com posição da bola e do P1. Filtre a coluna `evento` por `comando` para contar tentativas. Os botões indicam ordens enviadas, sem confirmação de sucesso pelo jogo.
- **resumo.csv** contém totais acumulados. Use a última linha de cada arquivo, sem somar as linhas intermediárias. O registro `fim` indica encerramento normal. Os dados são gravados no primeiro quadro e a cada 300 quadros por padrão. Uma saída abrupta pode perder o trecho recente.

Os arquivos usam ponto e vírgula como delimitador. Os quadros contam iterações em AUTO, incluindo interrupções. Os três contadores de posse incluem apenas jogo corrido com dados válidos. P1 representa o time inteiro. Uma recuperação começa na primeira posse física de um jogador de linha da CPU e termina na posse física do nosso time. Bolas livres preservam a última equipe. Passes internos não contam como recuperação. Pausa, troca de lado, dados inválidos e reposições interrompem a sequência. A média é arredondada em quadros e fica vazia sem recuperações. Carregar um estado salvo pode alterar as métricas. Reinicie a sessão ao comparar tentativas.

Em `src/config.lua`, use `telemetria = false` para desligar ou ajuste `intervaloCSV` para um inteiro positivo. Se a escrita falhar, o console informa o erro e o bot continua jogando. Verifique permissões e reinicie o script. Para testar o gerador sem gravar arquivos, execute `lua tests/telemetry.lua`. O teste integrado `lua tests/run.lua` cria CSVs simulados com a configuração padrão. Execute-o em uma cópia separada.

## Diagnóstico de orientação

Quando 0x106E sai de 0/1, o painel preserva a posse e exibe o byte bruto. GK indica direção estimada pelos goleiros quando ambos estão dentro do campo em quartos opostos. Com fonte ? o bot suspende os comandos e continua registrando a posse. A retomada é automática. O CSV de eventos inclui orientacao, lado_106E, fonte e direcao (1 para direita, -1 para esquerda ou vazio quando incerta).

## Recuperação em jogo corrido

A posse do goleiro adversário (0x1000) interrompe a sequência defensiva. O bot não envia comandos durante essa posse. A contagem recomeça quando um jogador de linha da CPU domina a bola. Se a bola ficar livre, a interceptação pode ocorrer antes do início da contagem.

Os estados 1 (escanteio ou tiro de meta) e 2 (lateral) continuam fora da métrica. Quando o estado volta a 0, o bot aguarda deslocamento de pelo menos 6 unidades desde a última posição da reposição ou posse física do nosso time. Essa estimativa depende de o script observar a reposição. As cobranças do nosso time continuam habilitadas.

No resumo, quadros_goleiro_cpu e quadros_espera_reposicao separam os quadros excluídos no estado 0. Esses quadros não entram em quadros_cpu, quadros_p1 ou quadros_livres. Compare as médias apenas entre versões que usam o mesmo critério.

## Qualidade da finalização

A nota de 0 a 100 é uma heurística inspirada no xG. Não é probabilidade de gol e não deve ser somada como gols esperados. Com posse de P1 no último quarto do campo, o bot estima distância, abertura entre as traves, pressão, bloqueios e cobertura do goleiro. Compara três alvos, com mira limitada às direções do controle. A meia largura da baliza é estimada em 6% da largura do campo.

Fora da zona final, a regra por nota exige 48 pontos, abertura de 0,20 radiano e trajetória sem bloqueio. Ajustes em src/config.lua. Se a passagem estiver fechada, o bot tenta passar ou abrir o ângulo. Após X, mantendo a mesma posse contínua e posição dentro de 16 unidades, tenta outra jogada em vez de repetir o chute.

No CSV de eventos, filtre comando e botão X para tentativas. A coluna nota_chute acompanha distancia_gol e distancia_marcador em unidades do jogo, abertura_graus, bloqueios e cobertura_gk (0 a 100, alinhamento estimado do goleiro). O evento avaliacao amostra decisões sem botão a cada 15 quadros no máximo. Para calibrar xG, confirme visualmente cada chute efetivo e seu resultado, separe partidas para validação e compare a frequência de gols por faixa de nota. O estado pós-gol isolado não identifica quem marcou.

Execute `lua tests/shooting.lua` na raiz para comparar situações sintéticas.

## xG por contexto da finalização

O terceiro CSV, com sufixo `_chutes.csv`, registra uma linha por comando X do bot, inclusive quando o jogo não executa a finalização. A linha é concluída após um indício, nova posse, nova tentativa, fim de sessão ou 180 quadros. Os contadores candidatos 0x0DA2 (gols), 0x0DAC (escanteios) e 0x0DAA (chutes no alvo) são comparados antes e depois. Mudanças podem ser tardias ou de outra jogada. O campo indicio nunca vira rótulo automaticamente.

1. Revise as jogadas no replay. Na coluna confirmado, marque cada tentativa como `gol`, `escanteio` se o chute gerou diretamente esse resultado, `defesa_sem_rebote` se o goleiro segurou diretamente, `outro` para todos os demais chutes reais, inclusive bloqueados e para fora, ou `ignorar` para comandos sem chute ou casos incertos. Preserve o separador ponto e vírgula. Evite selecionar apenas lances bem-sucedidos.
2. Separe partidas inteiras para validação. Na raiz, execute `python tools/calibrar.py --validar relatorios/partida4_chutes.csv` com os nomes reais de treino. Sem argumentos, lê todos os arquivos correspondentes. O programa exige revisão completa e substitui src/modelo.lua com os coeficientes locais. Guarde a tabela ao atualizar o projeto.
3. O treino exige 50 chutes reais revisados, pelo menos 5 gols e 5 não gols em pelo menos 3 sessões de treino. Esses mínimos experimentais não garantem precisão. Com --validar, os arquivos reservados ficam fora do treino e o programa compara o erro de Brier do xG com a frequência constante de gols do treino. Menor é melhor. Verifique também a calibração em várias partidas independentes. Reinicie main.lua para carregar os pesos.
   A regressão logística multinomial regularizada estima gol, escanteio, defesa sem rebote e demais resultados a partir da distância ao gol, abertura, cobertura do goleiro e distância do marcador. A coluna amostras indica o total de treino. Modelos antigos continuam por faixa. O arquivo distribuído não contém pesos treinados.
4. Em src/config.lua, `usarVE=true` permite usar VE = xG + xC × valorCanto − P(defesa sem rebote) × custoDefesa. O valor do escanteio começa em zero. Só altere com uma estimativa própria de gols por cobrança. O corte inicial minimoVE de 0.15 é experimental. O bot ainda exige trajetória livre e ângulo mínimo. Sem amostra suficiente ou com usarVE desligado, permanece a regra de nota. Os campos xG, xC e VE ficam vazios sem modelo aplicável.

Teste com `lua tests/xg.lua`. Não misture os CSV dos testes com partidas reais.

### Defesa sem rebote

Se o goleiro adversário mantiver a posse por seis quadros consecutivos em jogo corrido após X, o CSV sinaliza `possivel_defesa_sem_rebote`. Isso também pode ocorrer após um rebote seguido de domínio. Confirme pelo replay e use `defesa_sem_rebote` apenas para defesas diretas sem sobra. Revise os antigos registros `outro` antes de recalibrar.

O desconto no VE é uma preferência tática. O peso experimental custoDefesa começa em 0,05 e pode ser zerado. Com 40 defesas seguras em 100 chutes na faixa, o desconto é 0,02. O desconto afeta apenas o VE. Modelos antigos sem contagem de defesas não recebem desconto. Só há efeito na decisão com usarVE ligado e amostra suficiente.

## Passes em velocidade

Em jogo corrido o bot primeiro avalia o chute. A cada decisão disponível, procura companheiros que reduzam em pelo menos 32 unidades a distância até o centro do gol. Considera avanço, espaço, extensão do passe e obstáculos. Em jogo corrido, usa B até 140 unidades e exige pelo menos 20 unidades de espaço no destino. Sem opção segura, prefere conduzir. O botão A continua disponível nas reposições. A linha de impedimento é estimada pela bola e pelo penúltimo adversário. O jogo escolhe o receptor efetivo.

Sob pressão, na saída ou com o chute fechado, aceita também um apoio curto que perca até 30 unidades em relação ao gol. Fora da saída do centro e do goleiro, evita apertar B sem opção identificada. Um novo portador pode decidir imediatamente. Para o mesmo portador, o intervalo entre tentativas de passe é de 32 quadros, sem impedir uma finalização. Ajuste ganhoPasse, alcancePasse e intervaloPasse em src/config.lua.

No CSV de eventos, os comandos com receptor_previsto identificam passes direcionados. O evento recepcao registra a primeira posse observada de outro companheiro e passe_cpu indica posse adversária. Compare possuidor com receptor_previsto. ganho_previsto usa posições dos jogadores e ganho_observado usa a redução da distância da bola ao gol. quadros_passe inclui a preparação do passe. Esses eventos são indícios e podem incluir desvios. Interrupção, nova ação antes de recepção ou mais de 150 quadros geram passe_incerto. Ao encerrar a sessão o último passe pode ficar sem desfecho. Rode lua tests/passing.lua para testar as duas direções.

## Agressividade próxima ao gol

A zona final abrange uma distância ao centro do gol de até 15% do comprimento do campo. O corte cai para 35 pontos e para 30 sob pressão de um marcador. O corte de 30 também vale em duelo com o goleiro à frente, a até 10% do comprimento do campo, se a distância ao gol for de até 20%. Exige abertura de pelo menos 10 graus e trajetória sem bloqueios de jogadores de linha. A nota original permanece intacta. Se usarVE estiver ativo e houver modelo aplicável, o VE continua decidindo no lugar da nota.

Na zona final o bot tenta chutar antes de passar. Se houver bloqueio, procura passe progressivo ou muda o ângulo. Fora dela, pode avançar em diagonal para se aproximar. No CSV de eventos, zona_final e duelo_gk identificam as situações e corte_nota registra o limite heurístico. Teste os dois sentidos com lua tests/shooting.lua.

## Tiro livre no estado 3

Em AUTO, o bot aguarda 45 quadros de bola estável, posse lógica P1 e provável cobrador a até 40 unidades da bola. Perto do gol e em posição central, usa X. Mais longe, busca passe curto com B ou levanta a bola com A. A tecla J antecipa ou confirma a tentativa durante o estado 3, inclusive com posse indefinida. Não atua com orientação desconhecida, posse física da CPU ou bola livre com posse lógica da CPU. U devolve o controle manual.

O estado 3 também pode indicar cartão, preparação ou pênalti. As condições de cobrança são estimativas. O evento comando identifica a jogada no CSV de eventos e o resumo conta cada tentativa como reposição. Essas cobranças ficam fora da calibração dos chutes de jogo corrido.

## Evitar devoluções sucessivas e aproveitar espaço para chutar

O bot memoriza o último companheiro com posse física, inclusive durante o voo da bola. Por 90 quadros de domínio do receptor, exclui esse companheiro da seleção de passes. Ainda permite chutar ou tocar para um terceiro jogador. A posse da CPU e as interrupções reiniciam a sequência. No campo de ataque, um passe de apoio de jogador de linha precisa reduzir a distância ao gol em pelo menos 15 unidades e não pode recuar no eixo do ataque. O jogo determina quem recebe o passe na prática.

Uma exceção aos cortes gerais de nota permite chutar a partir de 29 pontos quando a distância ao gol é de até 18% do comprimento do campo, a abertura é de pelo menos 13 graus, a cobertura estimada do goleiro é de até 65% e não há bloqueio. A decisão por VE, quando ativa e com amostra suficiente, mantém prioridade. Ajustes em src/config.lua nos campos bloqueioRetorno, zonaRemate e notaRemate.

## Auditoria das finalizações

No CSV de chutes, bola_livre indica se o vínculo físico desapareceu durante a observação e incremento_alvo registra a variação do contador candidato. Nenhum dos dois confirma sozinho o chute. Se outra tentativa ocorrer em até 120 quadros com bola livre observada e incremento unitário antes da nova tentativa, o primeiro lance recebe possivel_segunda_bola e o seguinte referencia o quadro anterior em segunda_bola_de. Revise o vídeo antes de rotular. Não atribua o gol aos dois chutes. O modelo não usa os contadores posteriores ao chute como entradas.

## Finalizações, sobras e escanteios

- O bot compara cinco alvos entre as traves e, em empate, prefere o mais afastado do goleiro. Em lances de maior cobertura, sem pressão próxima e fora do duelo, exige uma nota maior. Os alvos são aproximações, pois o controle só envia oito direções.
- A duração planejada de X é de 7 quadros para chutes curtos ou sobras próximas, 10 para os demais e 12 para os distantes. São parâmetros experimentais em src/config.lua. Uma mudança de posse pode encurtar o comando.
- Após X, o bot acompanha a bola livre por até 120 quadros, tolera até dois quadros seguidos de pausa e abandona a perseguição se o adversário dominar. Quando a bola volta, estima onde interceptá-la. Nos primeiros 12 quadros após recuperar a sobra, admite nota 26 se estiver perto do gol, com cobertura inferior a 50%, ângulo suficiente e sem bloqueio. O VE continua prioritário quando habilitado e disponível.
- Em escanteios a favor, procura um receptor livre na área ou cruza para uma zona central. Aguarda 150 quadros antes de repetir no mesmo ponto. A identificação usa o estado 1 e a proximidade da bandeirinha adversária. A posição efetiva do cruzamento depende do jogo.
- O modelo contextual inclui uma sexta variável, segunda_bola. Para linhas antigas, usa segunda_bola_de quando disponível. Registros sem esses campos são tratados como primeira tentativa. Revise os lances antes de treinar. Tabelas antigas e modelos de cinco coeficientes continuam funcionando.
- No CSV de chutes, alvo_vertical vai de -1 (parte superior) a 1 (inferior). direcional_X mostra o comando enviado, E ou D com eventual componente vertical. duracao_prevista_X e duracao_real_X contam quadros planejados e enviados pelo script. Não medem a força física no jogo. auditoria_alvo destaca possíveis defesas ou gols sem incremento. O CSV de eventos registra contadores a cada mudança dos candidatos 0x0DA2, 0x0DAC e 0x0DAA, inclusive fora da janela de um chute.

Execute `python tools/auditar_chutes.py` para agrupar os CSV por direção e duração real. ND significa ausência de dados. Os totais são indícios e não devem rotular automaticamente um chute. Compare grupos com distâncias e ângulos semelhantes antes de alterar parâmetros.

### Bloqueio de Y no escanteio

O bot desliga a corrida junto à bandeirinha de ataque. Mesmo com estado 0, reconhece a cobrança se o portador controlado estiver fora do campo junto à bola ou se a bola continuar no ponto de reposição. O cruzamento usa A. A coluna estado_wram preserva a leitura original quando o estado usado pelo bot é corrigido. Em jogo corrido, a corrida também pode ficar desativada nos 12 pontos de coordenadas mais próximos da bandeirinha em cada eixo.
