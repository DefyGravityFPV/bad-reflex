<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <strong>Français</strong> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

![Le Héron de verre noir emporte un fusible lumineux au-dessus des toits enchevêtrés de la ville](../media/readme-cover.webp)

*Toutes les lumières de la ville se sont éteintes. Une enseigne brille encore.*

**Bad Reflex** est un étrange jeu de boss pour les radios **EdgeTX** à écran couleur. Vous êtes une étincelle rouge dans une ville où les horloges mentent, où les meubles écoutent et où une cloche peut vous demander de lui rejouer son air.

[Suivez le fusible](#story) · [Lisez les signes](#fights) · [Jouez sur EdgeTX](#install) · [Compilez, enrichissez et contribuez](#contribute) · [Plus de jeux](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## La dernière lumière

Le Héron de verre noir vole le dernier fusible. Un numéro de chambre est gravé dans le laiton. Posez le fusible et il se met à faire tic-tac.

### La Chambre Zéro

Le Réceptionniste de nuit fait glisser une clé sur le comptoir. Une sonnerie retentit sous le plancher. Une seule fois.

![Le Réceptionniste au visage de clé fait glisser une clé en laiton vers une étincelle rouge](../media/readme-room-zero.webp)

### Les objets trouvés sous les eaux

Quelqu’un a déclaré l’aube disparue. Le reçu indique Quai Moins Un. Le dernier train part pour hier.

![Un couloir inondé aux objets trouvés, avec des escaliers et des étiquettes suspendues](../media/readme-flood.webp)

### Le Bureau de l’aube

Au-dessus de la ville, quelqu’un répète un lever de soleil. Celui sur scène est en laiton et en papier d’aluminium.

![Des rideaux de velours et des échafaudages de travers encadrent un immense soleil de théâtre doré](../media/readme-backstage.webp)

### L’heure interminable

Le matin revient. Toutes les horloges répètent la même seconde. Sous la chaussée, une cloche fendue sonne à quatre voix et attend une réponse.

![Une fente lumineuse et dentelée traverse le visage de bronze de la cloche](../media/chapter2-bellmouth.webp)

### La ville à l’intérieur du fusible

Le Réceptionniste fend le fusible. Il y a une ville plus petite qu’une pièce à l’intérieur. Aux balcons, le public sait déjà quand applaudir.

![Une silhouette voilée attend sur scène sous des balcons remplis de petits yeux lumineux](../media/chapter3-audience.webp)

<a name="fights"></a>

## Lisez les signes

Le jeu propose **27 combats contre des boss différents, neuf par chapitre**, à raison d’environ **cinq minutes par chapitre** si vous les terminez d’une traite. Chaque boss vous laisse découvrir son piège. Au troisième coup encaissé, la tentative prend fin. Rejouez la même séquence en gardant vos victoires précédentes.

Battez les neuf boss du chapitre 1 pour débloquer le chapitre 2. Terminez le chapitre 2 pour débloquer le chapitre 3. Vous pouvez rejouer les chapitres terminés. Si vous quittez en cours de chapitre, vos victoires sont sauvegardées et vous reprenez au début du dernier combat atteint.

- **La dernière lumière.** Suivez les ouvertures bleues quand elles bougent, esquivez les balayages rouges et restez dans les cercles éclairés pour lancer une frappe. La charge reste acquise quand vous sortez. Un cadenas indique qu’une plaque rouge reste fixe. Au lever du Faux Soleil, la flèche sur le bord et le compte à rebours indiquent d’où vient l’ombre et quand elle arrivera.
- **L’heure interminable.** Quatre pistes jouent un air inquiétant. Certaines notes vous appellent, d’autres sont à vous, et certains silences font partie de la partition. La Veuve demande un écho. L’horloge le veut parfois à l’envers.
- **La ville dans le fusible.** Une main pilote l’étincelle entre des ouvertures de travers et des cercles mobiles. L’autre envoie un seul signal quand le repère s’ouvre. Certaines salles vous demandent de rester immobile pendant que tout se déplace autour de vous.

![Le Héron au-dessus d’un toit sombre, avec des losanges qui descendent, trois cercles de charge et une étincelle rouge](../media/bad-reflex-heron.png)

| Chapitre 2 · La Gueule de cloche | Chapitre 3 · Le Cartographe des dents |
| --- | --- |
| ![Une note centrée sur la ligne de frappe dans l’une des quatre pistes colorées, avec les repères fixes SA–SD en dessous.](../media/bad-reflex-bellmouth.png) | ![L’étincelle rouge dans une rue de travers sous une mâchoire géante, avec une consigne pour franchir l’ouverture](../media/bad-reflex-cartographer.png) |

*Captures de la version anglaise dans le simulateur de la TX15.*

### Vos premières notes

1. La **Serrure des graves** des chapitres 2 et 3 et les **Commandes de signal** commencent par la vérification des quatre interrupteurs.
2. Jouez les quatre notes dans l’ordre des numéros. Sur la TX15, **SA**, **SB**, **SC** et **SD** correspondent aux pistes **1–4**, y compris avec le profil USB TX-15 de Grand Theft Drone sous Windows. Abaissez chaque interrupteur à fond pour jouer, puis remontez-le à fond pour le réarmer. Sur la radio, ouvrez **Chapitres 2 et 3 → Commandes de signal** pour vous exercer avant de débloquer les chapitres. À l’entrée d’un chapitre, **Passer l’accord** permet de franchir la serrure.
3. Pendant la répétition de la cloche, regardez la séquence quand **OBSERVE** s’affiche. À votre tour, actionnez l’interrupteur de la voie où descend la note quand le centre de celle-ci franchit la ligne de frappe. Un geste légèrement en avance ou en retard compte aussi.
4. Laissez les commandes au repos pendant un silence. Si vous ratez une note, observez de nouveau la même phrase. La première sert d’entraînement.

[Retrouvez les commandes de votre radio](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## Jouez sur EdgeTX

1. Récupérez le [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases). Sauvegardez la carte SD de votre radio, puis copiez-y le dossier **SCRIPTS** du ZIP. Éjectez la carte en toute sécurité.
2. Sur la radio, choisissez un modèle de jeu. Dans les réglages du modèle, vérifiez que la **RF interne** et la **RF externe** sont désactivées. [Configuration commune EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. Ouvrez **SYS → Outils → Bad Reflex**. Choisissez **Jouer le chapitre 1** ou **Reprendre le chapitre 1**. Ouvrez **Chapitres 2 et 3** pour voir comment débloquer chaque chapitre ou pour jouer à un chapitre déjà débloqué. Les scènes défilent toutes seules.

<details>
<summary>Aide avec la radio et les commandes</summary>

- Parcourez les menus au manche de direction ou à la molette. Validez avec **Enter** ou l’interrupteur à rappel indiqué à l’écran. **RTN** met le combat en pause. Suivez les indications pour reprendre, revenir ou réessayer.
- Si l’étincelle dérive, utilisez **Réglage des commandes** en gardant le manche de direction au centre.
- Si le Gardien ne peut pas vérifier votre progression, choisissez **Voir la réinitialisation** pour voir ce qui sera effacé. Confirmez sur l’écran suivant avec **Enter**. Si une copie vérifiée est disponible, appuyez sur **RTN**, puis relancez le jeu pour la récupérer.
- Si le jeu manque dans **Outils**, vérifiez que le dossier **SCRIPTS** se trouve à la racine de la carte SD. [Radios EdgeTX compatibles](../RADIO_COMPATIBILITY.md)
- La borne mise à jour de Grand Theft Drone propose les trois chapitres et mémorise le dernier boss atteint. Sous Windows, vous pouvez jouer avec une radiocommande branchée en USB. Les anciennes versions de la borne proposent le chapitre 1. [Brancher la radio en USB](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![Le Gardien bloque le jeu quand External RF est activé et indique les deux réglages à passer sur Off](../media/bad-reflex-quiet-warden.png)

</details>

Au lancement, le jeu sur radio reprend la langue des menus de la radio. Les textes à l’écran sont disponibles en anglais, espagnol, français, allemand, portugais du Brésil, italien, polonais, russe, ukrainien, japonais, coréen, chinois simplifié et chinois traditionnel. Si la langue de la radio n’est pas prise en charge ou que la mémoire manque pour charger la traduction, le jeu s’affiche en anglais. Les indications murmurées et la version pour borne d’arcade sont en anglais.

<a name="contribute"></a>

## Compilez, enrichissez et contribuez

Donnez au Héron de verre noir un signal plus clair avant sa première vague. Jouez le début du combat et voyez votre signal apparaître au moment où l’étincelle en a besoin.

[Essayez votre premier ajout jouable](../../CONTRIBUTING.md#one-small-change) · [Lisez le guide de contribution](../../CONTRIBUTING.md)

Bad Reflex, par **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Crédits](../../NOTICE.md)
