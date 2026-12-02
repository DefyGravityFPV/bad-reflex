<!-- Source README.md SHA256: 6edede6698b350ded23b33f6737f30757d38ff1ec82be7978b9e21c556302b7a -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <strong>Français</strong> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

**[Télécharger le dernier ZIP pour EdgeTX](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)**

[Installer sur EdgeTX](#install) · [Commandes de la radio](#controls) · [Histoire](#story) · [Combats de boss](#fights) · [Intégration en borne d’arcade](#arcade)

<a name="install"></a>

## Jouez sur EdgeTX

1. [Téléchargez `BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip) et décompressez-le.
2. Sauvegardez la carte SD de votre radio. Copiez le dossier **SCRIPTS** extrait à la **racine** de la carte. Si le système le demande, fusionnez les dossiers. Éjectez ensuite la carte en toute sécurité.
3. Sur la radio, sélectionnez un modèle dédié au jeu. Dans les **réglages du modèle** (**Model Setup**), vérifiez que la **RF interne** et la **RF externe** sont désactivées.
4. Ouvrez **SYS → Outils → Bad Reflex** et choisissez **Jouer le chapitre 1**.

[Radios et firmwares compatibles](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [Configuration commune EdgeTX](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="controls"></a>

## Commandes de la radio

- **Dirigez l’étincelle.** Utilisez le manche de direction. En mode 2, il s’agit par défaut du manche de droite.
- **Naviguez dans les menus.** Tournez la molette ou poussez légèrement le manche de direction. Validez avec **Enter** ou l’interrupteur à rappel indiqué à l’écran.
- **Mettez en pause ou revenez en arrière.** Appuyez sur **RTN**.
- **Jouez les notes des chapitres 2 et 3.** Abaissez à fond l’interrupteur correspondant pour jouer, puis remontez-le à fond pour le réarmer. Sur une TX15 d’origine, **SA–SD** correspondent aux pistes **1–4**.

Vous pouvez vous exercer dans **Chapitres 2 et 3 → Commandes de signal**. Face à la Gueule de cloche, actionnez l’interrupteur quand le centre de la note atteint la ligne de frappe. Au chapitre 3, dirigez l’étincelle dans le cercle et actionnez l’interrupteur quand **JOUE** (**PLAY NOW**) s’affiche. [Trouvez les interrupteurs de votre radio](../RADIO_COMPATIBILITY.md#four-signal-lanes)

### Aide avec la radio

- **Bad Reflex manque dans Outils.** Vérifiez que `SCRIPTS/TOOLS/Bad Reflex.lua` se trouve sur la carte SD. Copiez le dossier **SCRIPTS** entier pour que le jeu retrouve ses fichiers.
- **L’étincelle dérive ou réagit au mauvais manche.** Ouvrez **Réglage des commandes** (**Input Setup**). En cas de dérive, utilisez **Calibrer le centre** (**Calibrate center**). Pour changer les axes, utilisez **Pilotage X** (**Steer X**) et **Pilotage Y** (**Steer Y**).
- **Le Gardien silencieux signale un problème de RF.** Appuyez sur **RTN**, désactivez les deux modules RF dans les **réglages du modèle**, puis relancez Bad Reflex.

![Le Gardien bloque le jeu quand External RF est activé et indique les deux réglages à passer sur Off](../media/bad-reflex-quiet-warden.png)

<a name="story"></a>

## La dernière lumière

![Le Héron de verre noir emporte un fusible lumineux au-dessus des toits enchevêtrés de la ville](../media/readme-cover.webp)

*Toutes les lumières de la ville se sont éteintes. Une enseigne brille encore.*

**Bad Reflex** est un étrange jeu de boss pour les radios **EdgeTX** à écran couleur. Vous êtes une étincelle rouge dans une ville où les horloges mentent, où les meubles écoutent et où une cloche peut vous demander de lui rejouer son air.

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

<a name="arcade"></a>

## Intégration en borne d’arcade

Bad Reflex fonctionne dans une application hôte compatible avec Cabinet API v1. L’export contient le chapitre 1 et un segment séparé pour les chapitres 2 et 3. [Guide d’export et d’intégration](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## Compilez, enrichissez et contribuez

Donnez au Héron de verre noir un signal plus clair avant sa première vague. Jouez le début du combat et voyez votre signal apparaître au moment où l’étincelle en a besoin.

[Essayez votre premier ajout jouable](../../CONTRIBUTING.md#one-small-change) · [Lisez le guide de contribution](../../CONTRIBUTING.md)

Bad Reflex, par **DefyGravityFPV / Variable Gravity**. [Free Distribution License 1.0](../../LICENSE) · [Crédits](../../NOTICE.md) · [Plus de jeux](https://github.com/DefyGravityFPV/game-portfolio)
