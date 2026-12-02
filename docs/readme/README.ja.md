<!-- Source README.md SHA256: d9af2fe0cec7fe1d44baf622019a169a6f647b2983e74a3213ec8b2020d27166 -->

<details>
<summary>🌐 言語 · <strong>日本語</strong></summary>

<p>
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <strong>日本語</strong> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

</details>

<p align="center"><img src="../media/readme-cover.webp" alt="黒ガラスのサギが入り組んだ街の屋根の上を、光るヒューズをくわえて飛ぶ"></p>

<h1 align="center">Bad Reflex</h1>

<p align="center">カラー画面を備えた EdgeTX 送信機で遊ぶ、ちょっと奇妙なボス戦ゲーム。</p>

**[EdgeTX 用の最新版 ZIP をダウンロード](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)** &ensp;│&ensp; **[ほかのゲーム](https://github.com/DefyGravityFPV/game-portfolio)**

[EdgeTX にインストール](#install) · [ストーリー](#story) · [ボス戦](#fights) · [送信機の操作](#controls) · [アーケード筐体への組み込み](#arcade)

<a name="install"></a>

## EdgeTXで遊ぶ

1. [`BadReflex-EdgeTX.zip` をダウンロード](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)して解凍します。
2. 送信機の SD カードをバックアップします。解凍した **SCRIPTS** フォルダーを SD カードの**ルート**にコピーします。確認が表示されたらフォルダーを統合し、コピー後はカードを安全に取り外してください。
3. 送信機でゲーム専用のモデルを選び、**モデル設定（Model Setup）**で**内部 RF（Internal RF）**と**外部 RF（External RF）**を両方 **Off** にします。
4. **SYS → Tools → Bad Reflex** を開き、**第1章を始める（Start Chapter 1）**を選びます。

[対応する送信機とファームウェア](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [共通のEdgeTX設定ガイド](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="story"></a>

## 最後の明かり

*街じゅうの明かりが消えた。看板ひとつだけが、まだ光っていた。*

時計はうそをつき、家具は聞き耳を立て、鐘は鳴らした音を返せとせがむ。そんな街を、小さな赤い火花になって進みます。

黒ガラスのサギが、街に残った最後のヒューズを盗んだ。真鍮の表面には部屋番号が刻まれている。置くと、カチ、カチと音がする。

### ゼロ号室

夜番がカウンター越しに鍵を滑らせてよこす。床の下で、何かが一度だけ鳴る。

![顔が鍵になったホテルの夜番が、カウンター越しに赤い火花へ真鍮の鍵を滑らせる](../media/readme-room-zero.webp)

### 水没した忘れ物預かり所

誰かが日の出を「行方不明」の欄に入れた。引換券には「マイナス1番ホーム」とある。終電の行き先は、昨日だ。

![水没した忘れ物預かり所の通路に階段があり、引換札がぶら下がっている](../media/readme-flood.webp)

### 夜明け局

街の上では、誰かが日の出のリハーサルをしている。舞台にかかる太陽は、真鍮と金属箔でできている。

![ベルベットの幕とゆがんだ足場に囲まれた、舞台の巨大な金色の太陽](../media/readme-backstage.webp)

### 終わらない一時間

朝は戻った。どの時計も、同じ一秒を繰り返している。通りの下では、ひび割れた鐘が四つの声で鳴り、返事を待っている。

![鐘の喉の青銅の顔を、光るギザギザの亀裂が縦に走る](../media/chapter2-bellmouth.webp)

### ヒューズの中の街

夜番がヒューズを割って開く。部屋より小さな街が、中にある。桟敷席の人々は、いつ拍手すればいいか、もう知っている。

![小さな光る目でいっぱいの桟敷席の下で、ヴェールをかぶった人影が舞台に立って待っている](../media/chapter3-audience.webp)

<a name="fights"></a>

## 攻撃の前兆を読む

**全27種類のボス戦、各章に9戦ずつ**。順調にクリアすれば、**1章あたり約5分**です。どのボス戦も、最初は相手の仕掛けを覚えるところから始まります。3回攻撃を受けるとその挑戦は終了です。再挑戦では同じパターンに挑めます。それまでに倒したボスの記録は残ります。

第1章のボスを9体すべて倒すと第2章が解放されます。第2章をクリアすれば第3章へ。クリア済みの章も繰り返し遊べます。章の途中でやめても勝利は記録され、最後にたどり着いたボスから再開できます。

- **最後の明かり。** 動く青い隙間を追い、赤いなぎ払いをよけ、火花が攻撃を放つまで光る円の中にとどまります。途中で円から出ても、ためた力は残ります。鍵のマークが付いた赤い板は動きません。にせの太陽が昇るときは、画面端の矢印とカウントダウンが、影の来る方向とタイミングを知らせます。
- **終わらない一時間。** 四つのレーンが、不穏な旋律を奏でます。呼びかける音、こちらが返す音、楽譜に含まれる休符。寡婦はこだまを求めます。時計はときどき、逆の順番で返事を求めます。
- **ヒューズの中の街。** 片手で火花を操り、ゆがんだ隙間や動く輪をくぐります。もう片方の手で、印が開いた瞬間に合図を一度送ります。部屋によっては、周りが組み替わっていくあいだ、じっとしていなければなりません。

![暗い屋根の上にいる黒ガラスのサギ、降ってくるひし形の障害物、三つのチャージ用の円、赤い火花](../media/bad-reflex-heron.png)

| 第2章 · 鐘の喉 | 第3章 · 歯の地図師 |
| --- | --- |
| ![色分けされた四つのレーンの一つで、音符の中心が判定ラインに重なっています。下には固定のスイッチ名 SA〜SD が並びます。](../media/bad-reflex-bellmouth.png) | ![巨大なあごの下の曲がった通りに赤い火花がいる。隙間を抜けるよう表示されている](../media/bad-reflex-cartographer.png) |

*TX15シミュレーターで撮影したプレイ画面。*

<a name="controls"></a>

## 送信機の操作

- **操縦。** モード 2 では右スティックを使います。
- **メニュー。** ホイールか移動用スティックで移動し、**Enter** または画面に表示されたスイッチで選びます。一時停止や戻る操作は **RTN**。
- **音符。** 第2章・第3章では、表示されたスイッチを下まで倒して音を鳴らし、上まで戻すと再入力できます。標準の TX15 では、レーン **1–4** が **SA–SD** に対応します。

**第2章・第3章 → 合図操作の設定**で練習できます。鐘の喉では音符の中心が判定ラインに達したらスイッチを操作し、第3章では **今だ** (**PLAY NOW**) の合図で操作します。 [送信機のスイッチ割り当てを確認](../RADIO_COMPATIBILITY.md#four-signal-lanes)

## 送信機のトラブル対処

- **Tools に Bad Reflex が表示されない。** SD カードに `SCRIPTS/TOOLS/Bad Reflex.lua` があるか確認してください。ゲームに必要なファイルをそろえるには、**SCRIPTS** フォルダーごとコピーします。
- **火花が勝手に動く、または別のスティックに反応する。** **操作設定（Input Setup）**を開きます。勝手に動く場合は **中央を調整** (**Calibrate center**)、軸を変える場合は **移動 X** (**Steer X**) と **移動 Y** (**Steer Y**) を使います。
- **静寂の番人が RF の問題を知らせる。** **RTN** を押し、**モデル設定**で RF モジュールを両方ともオフにしてから Bad Reflex を開き直します。

![外部RFがオンの間、静寂の番人がプレイを止め、オフにする必要がある二つの設定を表示する](../media/bad-reflex-quiet-warden.png)

<a name="arcade"></a>

## アーケード筐体への組み込み

Bad Reflex は Cabinet API v1 対応のホストアプリケーションで動作します。エクスポートには第1章と、第2章・第3章をまとめた別セグメントが含まれます。 [エクスポートと組み込みのガイド](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## ビルド・拡張・開発への参加

黒ガラスのサギの最初の攻撃を、もっと分かりやすく予告してみましょう。冒頭をプレイし、火花が必要とする場所で自分の合図が出ることを確認できます。

[はじめてのゲーム改造を試す](../../CONTRIBUTING.md#one-small-change) · [開発参加ガイドを読む](../../CONTRIBUTING.md)

Bad Reflex 制作 **DefyGravityFPV / Variable Gravity**。[Free Distribution License 1.0（無償配布ライセンス）](../../LICENSE) · [クレジット](../../NOTICE.md)
