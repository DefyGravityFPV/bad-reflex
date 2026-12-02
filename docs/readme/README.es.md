<!-- Source README.md SHA256: 6edede6698b350ded23b33f6737f30757d38ff1ec82be7978b9e21c556302b7a -->

<p align="center">
  <a href="../../README.md">English</a> · <strong>Español</strong> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

**[Descargar el ZIP más reciente para EdgeTX](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)**

[Instalar en EdgeTX](#install) · [Controles de la emisora](#controls) · [Historia](#story) · [Combates contra jefes](#fights) · [Integración con recreativas](#arcade)

<a name="install"></a>

## Juega en EdgeTX

1. [Descarga `BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip) y descomprímelo.
2. Haz una copia de seguridad de la tarjeta SD de la emisora. Copia la carpeta **SCRIPTS** extraída en la **raíz** de la tarjeta. Si te lo pide el sistema, combina las carpetas. Después, expulsa la tarjeta de forma segura.
3. En la emisora, selecciona un modelo dedicado al juego. Comprueba que la **RF interna** y la **RF externa** estén desactivadas en los **ajustes del modelo** (**Model Setup**).
4. Abre **SYS → Herramientas → Bad Reflex** y elige **Empezar capítulo 1**.

[Emisoras y firmware compatibles](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [Configuración común de EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="controls"></a>

## Controles de la emisora

- **Dirige la chispa.** Usa la palanca de dirección. En una emisora en modo 2, de forma predeterminada es la palanca derecha.
- **Usa los menús.** Gira la rueda o mueve un poco la palanca de dirección. Para confirmar, pulsa **Enter** o acciona el interruptor con retorno que indique la pantalla.
- **Pausa o vuelve atrás.** Pulsa **RTN**.
- **Toca notas en los capítulos 2 y 3.** Baja hasta el tope el interruptor correspondiente para tocar y vuelve a subirlo hasta el tope para prepararlo. En una TX15 de fábrica, **SA–SD** corresponden a los carriles **1–4**.

Puedes practicar en **Capítulos 2 y 3 → Mandos de señal**. En la Boca de Campana, acciona el interruptor cuando el centro de la nota llegue a la línea de pulsación. En el capítulo 3, lleva la chispa al anillo y acciona el interruptor cuando aparezca **TOCA YA** (**PLAY NOW**). [Consulta qué interruptores usa tu emisora](../RADIO_COMPATIBILITY.md#four-signal-lanes)

### Ayuda con la emisora

- **Bad Reflex no aparece en Herramientas.** Comprueba que `SCRIPTS/TOOLS/Bad Reflex.lua` esté en la tarjeta SD. Copia la carpeta **SCRIPTS** completa para que el juego encuentre todos sus archivos.
- **La chispa se mueve sola o responde a la palanca equivocada.** Abre **Configurar mandos** (**Input Setup**). Usa **Calibrar centro** (**Calibrate center**) si se mueve sola, o **Dirección X** (**Steer X**) y **Dirección Y** (**Steer Y**) para cambiar los ejes.
- **El Guardián Silencioso indica un problema de RF.** Pulsa **RTN**, desactiva ambos módulos de RF en los **ajustes del modelo** y vuelve a abrir Bad Reflex.

![El Guardián bloquea el juego cuando External RF está activado e indica qué dos ajustes deben estar en Off](../media/bad-reflex-quiet-warden.png)

<a name="story"></a>

## La última luz

![La Garza de Cristal Negro lleva un fusible luminoso sobre los tejados enmarañados de la ciudad](../media/readme-cover.webp)

*Se apagaron todas las luces de la ciudad. Quedó un solo letrero encendido.*

**Bad Reflex** es un extraño juego de jefes para emisoras **EdgeTX** con pantalla a color. Eres una chispa roja en una ciudad donde los relojes mienten, los muebles escuchan y una campana puede pedirte que repitas lo que acaba de tocar.

La Garza de Cristal Negro roba el último fusible. Tiene un número de habitación grabado en el latón. Cuando lo dejas en el suelo, hace tictac.

### Habitación Cero

El Conserje Nocturno desliza una llave por el mostrador. Algo suena una vez debajo del suelo.

![El Conserje Nocturno desliza una llave de latón hacia una chispa roja](../media/readme-room-zero.webp)

### Objetos perdidos bajo el agua

Alguien ha registrado el amanecer como desaparecido. El resguardo dice Andén Menos Uno. El último tren va a ayer.

![Un pasillo inundado de objetos perdidos con escaleras y etiquetas colgantes](../media/readme-flood.webp)

### Departamento del Amanecer

Alguien ensaya un amanecer sobre la ciudad. El del escenario está hecho de latón y papel de aluminio.

![Cortinas de terciopelo y andamios torcidos enmarcan un enorme sol dorado de atrezo](../media/readme-backstage.webp)

### La hora interminable

Vuelve la mañana. Todos los relojes repiten el mismo segundo. Bajo la calle, una campana rajada toca con cuatro voces y espera una respuesta.

![Una grieta dentada y luminosa recorre la cara de bronce de la campana](../media/chapter2-bellmouth.webp)

### La ciudad dentro del fusible

El Conserje abre el fusible. Dentro hay una ciudad más pequeña que una habitación. En los palcos ya saben cuándo aplaudir.

![Una figura velada espera en el escenario bajo palcos llenos de ojos luminosos](../media/chapter3-audience.webp)

<a name="fights"></a>

## Lee las señales

Hay **27 combates contra jefes distintos, nueve por capítulo**. Si los completas sin reintentos, duran unos **cinco minutos por capítulo**. Cada jefe te da una oportunidad de aprender su truco antes de empezar. El tercer golpe pone fin al intento. Al reintentar se repite el patrón y conservas las victorias anteriores.

Derrota a los nueve jefes del capítulo 1 para desbloquear el capítulo 2. Completa el capítulo 2 para desbloquear el capítulo 3. Puedes volver a jugar los capítulos que ya hayas completado. Si sales a mitad de un capítulo, conservas tus victorias y puedes volver a enfrentarte desde el principio al último jefe al que llegaste.

- **La última luz.** Sigue las aberturas azules mientras se mueven, esquiva los barridos rojos y quédate en los círculos iluminados hasta lanzar un golpe. La carga se guarda si necesitas salir. Un candado indica que la placa roja se queda quieta. Cuando sale el Sol Falso, la flecha del borde y la cuenta atrás te indican de dónde viene la sombra y cuándo llegará.
- **La hora interminable.** Cuatro carriles tocan una melodía inquieta. Unas notas son llamadas, otras te toca tocarlas a ti y algunos silencios forman parte de la partitura. La Viuda pide un eco. El reloj a veces lo quiere al revés.
- **La ciudad dentro del fusible.** Una mano dirige la chispa entre aberturas torcidas y círculos móviles. La otra envía una sola señal cuando se abre la marca. En algunas salas tienes que quedarte quieto mientras todo se mueve a tu alrededor.

![La Garza sobre un tejado oscuro, con rombos que descienden, tres círculos de carga y una chispa roja](../media/bad-reflex-heron.png)

| Capítulo 2 · La Boca de Campana | Capítulo 3 · El Cartógrafo de Dientes |
| --- | --- |
| ![Una nota centrada en la línea de pulsación de uno de los cuatro carriles de colores, con las etiquetas fijas SA–SD debajo.](../media/bad-reflex-bellmouth.png) | ![La chispa roja en una calle torcida bajo una mandíbula gigante, con una indicación para pasar por la abertura](../media/bad-reflex-cartographer.png) |

*Capturas de la versión en inglés en el simulador de la TX15.*

<a name="arcade"></a>

## Integración con recreativas

Bad Reflex funciona en una aplicación anfitriona compatible con Cabinet API v1. La exportación contiene el capítulo 1 y un segmento aparte para los capítulos 2 y 3. [Guía de exportación e integración](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## Compila, amplía y contribuye

Dale a la Garza de Cristal Negro un aviso más claro antes de su primera oleada. Juega el inicio y comprueba cómo aparece tu aviso justo cuando la chispa lo necesita.

[Prueba tu primera ampliación jugable](../../CONTRIBUTING.md#one-small-change) · [Consulta la guía para contribuir](../../CONTRIBUTING.md)

Bad Reflex, de **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Créditos](../../NOTICE.md) · [Más juegos](https://github.com/DefyGravityFPV/game-portfolio)
