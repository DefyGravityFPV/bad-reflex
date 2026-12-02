<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh-Hans.md">简体中文</a> · <strong>繁體中文（台灣）</strong>
</p>

# Bad Reflex

![黑玻璃蒼鷺叼著一根發光的保險絲，飛過錯綜交疊的屋頂](../media/readme-cover.webp)

*全城的燈都熄了。只剩一塊招牌還亮著。*

**Bad Reflex** 是一款在彩色螢幕 **EdgeTX** 遙控器上玩的古怪頭目戰小品。你化作一簇紅色火花，穿梭在一座鐘錶會說謊、家具會偷聽、連鐘都會要求你把剛才的聲音再奏一遍的城市裡。

[追蹤保險絲](#story) · [看懂攻擊前兆](#fights) · [在 EdgeTX 上玩](#install) · [建置、擴充與參與開發](#contribute) · [更多遊戲](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## 最後一道光

黑玻璃蒼鷺偷走了城裡最後一根保險絲。黃銅外殼上刻著一個房號。把保險絲放下，就會聽見滴答聲。

### 零號房

夜班櫃檯員沿著櫃檯把一把鑰匙推過來。地板底下有什麼響了一聲。

![有著鑰匙臉的夜班櫃檯員隔著櫃檯，把黃銅鑰匙推向紅色火花](../media/readme-room-zero.webp)

### 淹水的失物招領處

有人把日出登記成了失物。領取憑證上寫著「負一號月台」。末班車開往昨天。

![淹水的失物招領處裡有一條帶階梯的通道，上方垂著領取牌](../media/readme-flood.webp)

### 黎明管理局

城市上方，有人正在彩排日出。舞台上的那輪太陽，是用黃銅和金屬箔做的。

![天鵝絨布幕和歪斜的鷹架圍著舞台上一輪巨大的金色太陽](../media/readme-backstage.webp)

### 不肯結束的那一小時

早晨回來了。所有鐘錶卻反覆走過同一秒。街道下方，一口裂開的鐘以四種聲音鳴響，等著回音。

![吞時之鐘的青銅臉上，從上到下裂開一道鋸齒狀的發光裂縫](../media/chapter2-bellmouth.webp)

### 保險絲裡的城市

櫃檯員扳開保險絲。裡頭藏著一座城，比一間房還小。包廂裡的人早就知道什麼時候該鼓掌。

![一道蒙著面紗的人影站在舞台上等候，上方包廂裡滿是發光的小眼睛](../media/chapter3-audience.webp)

<a name="fights"></a>

## 看懂攻擊前兆

遊戲共有 **27 場各不相同的頭目戰，每章 9 場**。順利過關的話，**每章約 5 分鐘**。每場頭目戰一開始，你都有機會熟悉對手的招式。挨三下，本次挑戰就結束。重試會遇到相同的攻擊模式，已經打贏的場次也會保留。

打完第 1 章全部 9 場頭目戰，就能解鎖第 2 章。打完第 2 章，就能解鎖第 3 章。已過關的章節可以重玩。中途離開仍會保留已打贏的場次，下次可從上一次打到的頭目再戰。

- **最後一道光。** 跟著移動的藍色缺口走，閃過紅色橫掃，在發光的圓圈裡停留，直到火花發動攻擊。需要離開圓圈時，已累積的能量會保留。掛鎖圖示表示紅色板塊不會移動。贗品太陽升起時，畫面邊緣的箭頭和倒數計時會告訴你，影子何時會來、從哪裡來。
- **不肯結束的那一小時。** 四條軌道合奏出令人不安的旋律。有些音符是呼喚，有些要由你接奏，還有些沉默本來就是樂譜的一部分。寡婦要你把剛才的聲音再奏一遍。時鐘有時會要你倒著演奏。
- **保險絲裡的城市。** 一手操縱火花穿過歪斜的缺口和移動的圓環，另一手在標記開啟時發出一次訊號。有些房間裡，周遭的一切都在重新排列，你卻得待在原地不動。

![黑玻璃蒼鷺在昏暗的屋頂上方，菱形障礙正往下落，畫面上還有三個蓄能圓圈和一簇紅色火花](../media/bad-reflex-heron.png)

| 第 2 章 · 吞時之鐘 | 第 3 章 · 齒牙繪圖師 |
| --- | --- |
| ![四條彩色節奏軌道中，一條軌道上的音符中心與判定線重合。下方是固定的開關標籤 SA–SD。](../media/bad-reflex-bellmouth.png) | ![紅色火花位在巨大下顎下方的一條彎曲街道上，畫面提示從缺口穿過去](../media/bad-reflex-cartographer.png) |

*遊戲畫面擷取自 TX15 模擬器。*

### 試奏最初幾個音

1. 第 2 章和第 3 章的**低音鎖**以及**訊號輸入**都從檢查四個開關開始。
2. 依編號順序演奏四個音。在 TX15 上，**SA**、**SB**、**SC**、**SD** 對應 **1–4** 號軌道。Windows 版 Grand Theft Drone 的 TX-15 USB 預設也是如此。把開關往下撥到底來演奏，再往上撥回頂端，為下次操作做準備。開啟遙控器上的 **第 2 章和第 3 章 → 訊號輸入（Signal Controls）**，就能在解鎖前練習。進入章節時，選擇**跳過調音**即可繼續。
3. 在吞時之鐘的排練裡，看到 **觀察（WATCH）** 就先看它演奏。輪到你時，在音符中心越過判定線的瞬間撥動該軌道對應的開關。稍早或稍晚撥動也算命中。
4. 碰到休止符時，別動搖桿或開關。錯過時機，就再看一遍同一樂句。第一個樂句是練習。

[查看適合你遙控器的操作方式](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## 在 EdgeTX 上玩

1. 取得 [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases)。先備份遙控器的 SD 卡，再將 ZIP 裡的 **SCRIPTS** 資料夾複製到卡上。請先安全退出 SD 卡，再取出卡片。
2. 在遙控器上選取遊戲用的模型，在 **模型設定（Model Setup）** 裡把 **內部射頻（Internal RF）** 和 **外部射頻（External RF）** 都設為 **關閉（Off）**。[通用 EdgeTX 設定指南](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. 開啟 **SYS → Tools → Bad Reflex**，選擇 **開始第1章（Start Chapter 1）** 或 **繼續第1章（Resume Chapter 1）**。進入 **第2章和第3章（Chapters 2 + 3）**，可以查看各章的解鎖條件，或遊玩已解鎖的章節。劇情畫面會自動切換。

<details>
<summary>遙控器與操作說明</summary>

- 用控制移動的搖桿或滾輪瀏覽選單。按 **Enter**，或用畫面提示的會自動回彈開關確認。戰鬥中按 **RTN** 可以暫停。依畫面提示繼續、返回或重試。
- 如果火花自己飄動，請到 **輸入設定（Input Setup）**，將控制移動的搖桿置中。
- 如果靜默守門人無法驗證存檔進度，選 **查看重設內容（Review reset）**，先確認會清除哪些資料。在確認畫面按 **Enter** 才會執行重設。如果有通過驗證的備份，按 **RTN** 後重新開啟遊戲，即可選擇還原。
- 如果 **Tools** 清單裡找不到遊戲，確認 **SCRIPTS** 資料夾是否位於 SD 卡的根目錄。[支援的 EdgeTX 遙控器](../RADIO_COMPATIBILITY.md)
- Grand Theft Drone 更新後的街機版支援全部三章，並儲存頭目戰檢查點。在 Windows 上可以透過 USB 連接遙控器。較早的街機版包含第 1 章。[設定 USB 遙控器](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![外部射頻開啟時，靜默守門人阻止遊戲開始，並顯示兩項都必須關閉的設定](../media/bad-reflex-quiet-warden.png)

</details>

獨立版遊戲會在啟動時讀取遙控器的選單語言。螢幕文字支援英語、西班牙語、法語、德語、巴西葡萄牙語、義大利語、波蘭語、俄語、烏克蘭語、日語、韓語、簡體中文和繁體中文。如果選單語言不受支援，或記憶體不足以載入翻譯，就會顯示英語。低語提示和街機版均使用英語。

<a name="contribute"></a>

## 建置、擴充與參與開發

試著替黑玻璃蒼鷺的第一波攻擊加上一則更清楚的預警。玩過開場，看看你新增的提示會不會在火花需要的地方出現。

[嘗試第一個可玩的改動](../../CONTRIBUTING.md#one-small-change) · [閱讀貢獻指南](../../CONTRIBUTING.md)

Bad Reflex 由 **DefyGravityFPV / Variable Gravity** 製作。[Free Distribution License 1.0（免費散布授權條款）](../../LICENSE) · [製作名單](../../NOTICE.md)
