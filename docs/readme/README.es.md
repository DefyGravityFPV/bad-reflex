<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <strong>Español</strong> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

![La Garza de Cristal Negro lleva un fusible luminoso sobre los tejados enmarañados de la ciudad](../media/readme-cover.webp)

*Se apagaron todas las luces de la ciudad. Quedó un solo letrero encendido.*

**Bad Reflex** es un extraño juego de jefes para emisoras **EdgeTX** con pantalla a color. Eres una chispa roja en una ciudad donde los relojes mienten, los muebles escuchan y una campana puede pedirte que repitas lo que acaba de tocar.

[Sigue el fusible](#story) · [Lee las señales](#fights) · [Juega en EdgeTX](#install) · [Compila, amplía y contribuye](#contribute) · [Más juegos](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## La última luz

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

### Tus primeras notas

1. La **Cerradura de graves** de los capítulos 2 y 3 y los **Mandos de señal** empiezan con la comprobación de los cuatro interruptores.
2. Toca las cuatro notas en orden numérico. En la TX15, **SA**, **SB**, **SC** y **SD** corresponden a los carriles **1–4**, también con el perfil USB TX-15 en Grand Theft Drone para Windows. Baja cada interruptor hasta el tope para tocar y vuelve a subirlo hasta el tope para prepararlo. En la emisora, abre **Capítulos 2 y 3 → Mandos de señal** para practicar antes de desbloquear los capítulos. Al entrar en un capítulo, elige **Omitir ajuste** para pasar la cerradura.
3. Durante el ensayo de la campana, fíjate en el patrón cuando aparezca **OBSERVA**. Cuando sea tu turno, acciona el interruptor del carril de la nota en el momento en que su centro cruce la línea de pulsación. Si lo accionas un poco antes o después, también cuenta.
4. Deja quietos los controles durante un silencio. Si fallas, vuelve a observar la misma frase. La primera sirve de práctica.

[Encuentra los controles de tu emisora](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## Juega en EdgeTX

1. Consigue el [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases). Haz una copia de seguridad de su tarjeta SD. Copia la carpeta **SCRIPTS** del ZIP a la tarjeta y expúlsala de forma segura.
2. En la emisora, elige un modelo para el juego. Comprueba en los ajustes del modelo que la **RF interna** y la **RF externa** estén desactivadas. [Configuración común de EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. Abre **SYS → Herramientas → Bad Reflex**. Elige **Empezar capítulo 1** o **Continuar capítulo 1**. Abre **Capítulos 2 y 3** para ver qué exige cada capítulo o para jugar uno que ya hayas desbloqueado. Las escenas avanzan solas.

<details>
<summary>Ayuda con la emisora y los controles</summary>

- **RTN** pausa el combate. **Enter** lo reanuda. Sigue la indicación en pantalla para volver o reintentar.
- Recorre los menús con la palanca de dirección o la rueda. Pulsa **Enter** o acciona el interruptor con retorno que indique la pantalla para elegir. Si la chispa se mueve sola, usa **Configurar mandos** con la palanca de dirección centrada.
- Si el Guardián no puede verificar tu progreso, elige **Revisar borrado** para ver qué se eliminará. Pulsa **Enter** en la siguiente pantalla para confirmar. Si hay una copia verificada, puedes recuperarla pulsando **RTN** y volviendo a abrir el juego.
- Si el juego no aparece en **Herramientas**, comprueba que la carpeta **SCRIPTS** esté en la raíz de la tarjeta SD. [Emisoras EdgeTX compatibles](../RADIO_COMPATIBILITY.md)
- La recreativa actualizada de Grand Theft Drone incluye los tres capítulos y guarda el último jefe al que has llegado. En Windows puedes usar una emisora por USB. Las versiones anteriores de la recreativa incluyen el capítulo 1. [Cómo conectar la emisora por USB](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![El Guardián bloquea el juego cuando External RF está activado e indica qué dos ajustes deben estar en Off](../media/bad-reflex-quiet-warden.png)

</details>

Al iniciarse, el juego para emisoras usa el idioma de los menús de la emisora. Los textos en pantalla están disponibles en inglés, español, francés, alemán, portugués de Brasil, italiano, polaco, ruso, ucraniano, japonés, coreano, chino simplificado y chino tradicional. El juego usa el inglés si el idioma de la emisora no está disponible o si no hay suficiente memoria para cargar la traducción. Los avisos susurrados y la versión para máquina recreativa están en inglés.

<a name="contribute"></a>

## Compila, amplía y contribuye

Dale a la Garza de Cristal Negro un aviso más claro antes de su primera oleada. Juega el inicio y comprueba cómo aparece tu aviso justo cuando la chispa lo necesita.

[Prueba tu primera ampliación jugable](../../CONTRIBUTING.md#one-small-change) · [Consulta la guía para contribuir](../../CONTRIBUTING.md)

Bad Reflex, de **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Créditos](../../NOTICE.md)
