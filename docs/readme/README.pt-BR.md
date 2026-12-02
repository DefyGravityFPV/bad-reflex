<!-- Source README.md SHA256: 6edede6698b350ded23b33f6737f30757d38ff1ec82be7978b9e21c556302b7a -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <strong>Português (Brasil)</strong> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

**[Baixar o ZIP mais recente para EdgeTX](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)**

[Instalar no EdgeTX](#install) · [Comandos do rádio](#controls) · [História](#story) · [Lutas contra chefes](#fights) · [Integração com fliperama](#arcade)

<a name="install"></a>

## Jogue no EdgeTX

1. [Baixe `BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip) e extraia o arquivo.
2. Faça uma cópia de segurança do cartão SD do rádio. Copie a pasta **SCRIPTS** extraída para a **raiz** do cartão. Se o sistema perguntar, mescle as pastas. Depois, ejete o cartão com segurança.
3. No rádio, escolha um modelo dedicado ao jogo. Em **Configurar modelo** (**Model Setup**), deixe a **RF interna** (**Internal RF**) e a **RF externa** (**External RF**) em **Desligada** (**Off**).
4. Abra **SYS → Ferramentas → Bad Reflex** e escolha **Iniciar capítulo 1**.

[Rádios e firmwares compatíveis](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [Configuração comum do EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="controls"></a>

## Comandos do rádio

- **Conduza a faísca.** Use o stick de direção. No modo 2, o padrão é o stick direito.
- **Navegue pelos menus.** Gire o seletor ou dê um leve toque no stick de direção. Para selecionar, pressione **Enter** ou use a chave com retorno indicada na tela.
- **Pause ou volte.** Pressione **RTN**.
- **Toque notas nos capítulos 2 e 3.** Baixe a chave correspondente até o fim para tocar e levante-a até o fim para rearmá-la. Em um TX15 de fábrica, **SA–SD** correspondem às pistas **1–4**.

Você pode praticar em **Capítulos 2 e 3 → Comandos de sinal**. Na Boca do Sino, acione a chave quando o centro da nota chegar à linha de acerto. No capítulo 3, conduza a faísca até o anel e acione a chave quando aparecer **TOQUE JÁ** (**PLAY NOW**). [Veja quais chaves seu rádio usa](../RADIO_COMPATIBILITY.md#four-signal-lanes)

### Ajuda com o rádio

- **Bad Reflex não aparece em Ferramentas.** Confira se `SCRIPTS/TOOLS/Bad Reflex.lua` está no cartão SD. Copie toda a pasta **SCRIPTS** para o jogo encontrar seus arquivos.
- **A faísca se move sozinha ou responde ao stick errado.** Abra **Configurar comandos** (**Input Setup**). Use **Calibrar centro** (**Calibrate center**) para corrigir o desvio ou **Direção X** (**Steer X**) e **Direção Y** (**Steer Y**) para mudar os eixos.
- **O Guardião Silencioso indica um problema de RF.** Pressione **RTN**, desligue os dois módulos de RF em **Configurar modelo** e abra Bad Reflex de novo.

![O Guardião Silencioso bloqueia o jogo quando a RF externa está ligada e mostra as duas opções que precisam estar desligadas](../media/bad-reflex-quiet-warden.png)

<a name="story"></a>

## A última luz

![A Garça de Vidro Negro carrega um fusível luminoso sobre os telhados emaranhados da cidade](../media/readme-cover.webp)

*Todas as luzes da cidade se apagaram. Só um letreiro ficou aceso.*

**Bad Reflex** é um jogo curto e estranho de batalhas contra chefes, feito para rádios **EdgeTX** com tela colorida. Você é uma faísca vermelha numa cidade onde os relógios mentem, os móveis escutam e um sino pode pedir que você repita o que ele acabou de tocar.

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

<a name="arcade"></a>

## Integração com fliperama

Bad Reflex funciona em um aplicativo anfitrião compatível com Cabinet API v1. A exportação contém o capítulo 1 e um segmento separado para os capítulos 2 e 3. [Guia de exportação e integração](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## Compile, amplie e contribua

Dê à Garça de Vidro Negro um aviso mais claro antes da primeira onda de ataques. Jogue o começo e veja seu aviso aparecer na hora em que a faísca precisa dele.

[Experimente sua primeira extensão jogável](../../CONTRIBUTING.md#one-small-change) · [Leia o guia para contribuir](../../CONTRIBUTING.md)

Bad Reflex, de **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Créditos](../../NOTICE.md) · [Mais jogos](https://github.com/DefyGravityFPV/game-portfolio)
