<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <strong>Português (Brasil)</strong> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

![A Garça de Vidro Negro carrega um fusível luminoso sobre os telhados emaranhados da cidade](../media/readme-cover.webp)

*Todas as luzes da cidade se apagaram. Só um letreiro ficou aceso.*

**Bad Reflex** é um jogo curto e estranho de batalhas contra chefes, feito para rádios **EdgeTX** com tela colorida. Você é uma faísca vermelha numa cidade onde os relógios mentem, os móveis escutam e um sino pode pedir que você repita o que ele acabou de tocar.

[Siga o fusível](#story) · [Aprenda a ler os sinais](#fights) · [Jogue no EdgeTX](#install) · [Compile, amplie e contribua](#contribute) · [Mais jogos](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## A última luz

A Garça de Vidro Negro rouba o último fusível da cidade. Há um número de quarto gravado no latão. Quando você o põe no chão, ele começa a fazer tique-taque.

### Quarto Zero

O Porteiro da Noite desliza uma chave pelo balcão. Debaixo do assoalho, alguma coisa toca uma vez.

![O Porteiro da Noite, com rosto em forma de chave, desliza uma chave de latão em direção a uma faísca vermelha no balcão do hotel](../media/readme-room-zero.webp)

### Achados e Perdidos inundado

Alguém arquivou o nascer do sol como desaparecido. No comprovante de retirada está escrito Plataforma Menos Um. O último trem vai para ontem.

![Corredor inundado no Achados e Perdidos com escadarias e etiquetas de retirada penduradas](../media/readme-flood.webp)

### Departamento do Amanhecer

Acima da cidade, alguém ensaia um nascer do sol. O sol no palco é feito de latão e folha metálica.

![Cortinas de veludo e andaimes tortos emolduram um enorme sol dourado de cenário](../media/readme-backstage.webp)

### A hora que não acabava

A manhã volta. Todos os relógios repetem o mesmo segundo. Debaixo da rua, um sino rachado toca com quatro vozes e espera uma resposta.

![Uma rachadura irregular e luminosa atravessa o rosto de bronze da Boca do Sino](../media/chapter2-bellmouth.webp)

### A cidade dentro do fusível

O Porteiro abre o fusível à força. Dentro dele há uma cidade menor que um quarto. Nas sacadas, as pessoas já sabem a hora de aplaudir.

![Uma figura de véu espera no palco sob sacadas cheias de pequenos olhos brilhantes](../media/chapter3-audience.webp)

<a name="fights"></a>

## Aprenda a ler os sinais

São **27 batalhas contra chefes diferentes, nove por capítulo**. Se passar de primeira, cada capítulo dura **cerca de cinco minutos**. No começo de cada luta, você tem uma chance de entender o truque do chefe. Três golpes encerram a tentativa. Ao tentar de novo, você encontra o mesmo padrão e mantém as vitórias anteriores.

Derrote os nove chefes do capítulo 1 para desbloquear o capítulo 2. Termine o capítulo 2 para desbloquear o capítulo 3. Você pode rejogar um capítulo concluído. Se sair no meio, as suas vitórias ficam salvas, e você pode recomeçar a luta com o último chefe a que chegou.

- **A última luz.** Acompanhe as passagens azuis quando elas se moverem, desvie das varreduras vermelhas e fique nos círculos iluminados até a faísca atacar. Se precisar sair do círculo, você mantém a carga. Um cadeado indica que a placa vermelha fica parada. Quando o Sol Falso nascer, a seta na borda e a contagem regressiva mostram de onde a sombra vem e quando ela vai se mover.
- **A hora que não acabava.** Quatro pistas compõem uma melodia inquietante. Algumas notas chamam por você. Outras você mesmo toca, e certos silêncios fazem parte da partitura. A Viúva pede um eco. Às vezes, o relógio quer ouvi-lo de trás para a frente.
- **A cidade dentro do fusível.** Uma mão guia a faísca por passagens tortas e anéis em movimento. A outra envia um único sinal quando a marca abre. Em algumas salas, você precisa ficar imóvel enquanto tudo ao redor muda de lugar.

![A Garça sobre um telhado escuro, com losangos caindo, três círculos de carga e uma faísca vermelha](../media/bad-reflex-heron.png)

| Capítulo 2 · A Boca do Sino | Capítulo 3 · O Cartógrafo dos Dentes |
| --- | --- |
| ![Uma nota centralizada na linha de acerto em uma das quatro pistas coloridas, com as etiquetas fixas SA–SD abaixo.](../media/bad-reflex-bellmouth.png) | ![A faísca vermelha numa rua torta sob uma mandíbula gigante, com uma indicação para passar pela abertura](../media/bad-reflex-cartographer.png) |

*Imagens do jogo capturadas no simulador do TX15.*

### Suas primeiras notas

1. A **Fechadura dos Graves** dos capítulos 2 e 3 e os **Comandos de sinal** começam com a verificação das quatro chaves.
2. Toque as quatro notas na ordem dos números. No TX15, **SA**, **SB**, **SC** e **SD** correspondem às pistas **1–4**, inclusive com o perfil USB TX-15 do Grand Theft Drone para Windows. Abaixe cada chave até o fim para tocar e suba até o fim para prepará-la de novo. No rádio, abra **Capítulos 2 e 3 → Comandos de sinal** para praticar antes de desbloquear os capítulos. Ao entrar em um capítulo, escolha **Pular afinação** para passar pela fechadura.
3. No ensaio da Boca do Sino, observe a sequência quando aparecer **OBSERVE**. Na sua vez, acione a chave da faixa da nota quando o centro dela cruzar a linha de acerto. Acionar um pouco antes ou depois também conta.
4. Durante uma pausa, deixe os comandos parados. Se errar, observe a mesma frase musical de novo. A primeira frase é de treino.

[Encontre os comandos do seu rádio](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## Jogue no EdgeTX

1. Obtenha o [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases). Faça uma cópia de segurança do cartão SD do seu rádio e copie para o cartão a pasta **SCRIPTS** que está no ZIP. Ejete o cartão com segurança.
2. No rádio, escolha um modelo para jogar. Em **Configurar modelo** (**Model Setup**), deixe a **RF interna** (**Internal RF**) e a **RF externa** (**External RF**) em **Desligada** (**Off**). [Configuração comum do EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. Abra **SYS → Ferramentas → Bad Reflex**. Escolha **Iniciar capítulo 1** ou **Continuar capítulo 1**. Abra **Capítulos 2 e 3** para ver como desbloquear cada capítulo ou jogar um que já esteja liberado. As cenas avançam sozinhas.

<details>
<summary>Ajuda com o rádio e os comandos</summary>

- Percorra os menus com o stick de direção ou com o seletor giratório. Para selecionar, pressione **Enter** ou use a chave com retorno indicada na tela. **RTN** pausa a luta. Siga a indicação na tela para retomar, voltar ou tentar de novo.
- Se a faísca se mover sozinha, abra **Configurar comandos** e deixe o stick de direção no centro.
- Se o Guardião Silencioso não conseguir verificar seu progresso, escolha **CONFERIR REINÍCIO** para ver o que será apagado. Pressione **Enter** na tela de revisão para confirmar. Se houver uma cópia de segurança verificada, pressione **RTN** e reabra o jogo para recuperá-la.
- Se o jogo não aparecer em **Ferramentas** (**Tools**), confira se a pasta **SCRIPTS** está na raiz do cartão SD. [Radiocontroles EdgeTX compatíveis](../RADIO_COMPATIBILITY.md)
- O fliperama atualizado de Grand Theft Drone inclui os três capítulos e salva o último chefe alcançado. No Windows, você pode usar um radiocontrole via USB. Versões anteriores do fliperama incluem o capítulo 1. [Como configurar um rádio via USB](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![O Guardião Silencioso bloqueia o jogo quando a RF externa está ligada e mostra as duas opções que precisam estar desligadas](../media/bad-reflex-quiet-warden.png)

</details>

Ao iniciar, o jogo independente segue o idioma do menu do rádio. Os textos na tela estão disponíveis em inglês, espanhol, francês, alemão, português do Brasil, italiano, polonês, russo, ucraniano, japonês, coreano, chinês simplificado e chinês tradicional. O jogo usa inglês se o idioma do rádio não for compatível ou se não houver memória suficiente para carregar a tradução. Os avisos sussurrados e o fliperama estão em inglês.

<a name="contribute"></a>

## Compile, amplie e contribua

Dê à Garça de Vidro Negro um aviso mais claro antes da primeira onda de ataques. Jogue o começo e veja seu aviso aparecer na hora em que a faísca precisa dele.

[Experimente sua primeira extensão jogável](../../CONTRIBUTING.md#one-small-change) · [Leia o guia para contribuir](../../CONTRIBUTING.md)

Bad Reflex, de **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Créditos](../../NOTICE.md)
