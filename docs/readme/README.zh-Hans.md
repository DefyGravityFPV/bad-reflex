<!-- Source README.md SHA256: 9219a9f7c148762187c284a73bb67c87b5f87e0d8fa5d97a7a072a1eee7e4ace -->

<p align="center">
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a>
  <br>
  <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <strong>简体中文</strong> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

# Bad Reflex

![黑玻璃苍鹭叼着一根发光的保险丝，飞过错综交叠的屋顶](../media/readme-cover.webp)

*全城的灯都熄了。只剩一块招牌还亮着。*

**Bad Reflex** 是一款在彩屏 **EdgeTX** 遥控器上玩的古怪小型首领战游戏。你扮演一簇红色火花，穿行在一座连钟表都会骗人、家具会偷听、钟还会要你把刚才的声音再奏一遍的城市里。

[追踪保险丝](#story) · [看懂攻击预兆](#fights) · [在 EdgeTX 上玩](#install) · [构建、扩展与参与开发](#contribute) · [更多游戏](https://github.com/DefyGravityFPV/game-portfolio)

<a name="story"></a>

## 最后一束光

黑玻璃苍鹭偷走了城里最后一根保险丝。黄铜外壳上刻着一个房间号。把保险丝放下，就会听见滴答声。

### 零号房

夜班旅店员把钥匙沿着柜台推过来。地板底下有什么响了一下。

![长着一张钥匙脸的夜班旅店员隔着柜台，把一把黄铜钥匙推向红色火花](../media/readme-room-zero.webp)

### 被淹的失物招领处

有人把日出登记成了失物。领取凭证上写着「负一号站台」。末班车开往昨天。

![被淹的失物招领处里有一条带台阶的通道，上方垂着领取牌](../media/readme-flood.webp)

### 黎明管理局

城的上空，有人正在排练日出。舞台上的那轮太阳，由黄铜和金属箔制成。

![天鹅绒幕布和歪斜的脚手架围着舞台上一轮巨大的金色太阳](../media/readme-backstage.webp)

### 不肯结束的那一小时

早晨回来了。所有钟表却在重复同一秒。街道下方，一口裂开的钟用四种声调鸣响，等着回音。

![吞时之钟的青铜脸上，从上到下裂开一道锯齿状的发光裂缝](../media/chapter2-bellmouth.webp)

### 保险丝里的城市

旅店员掰开保险丝。里面藏着一座城，比一间房还小。包厢里的人早就知道什么时候该鼓掌。

![一名蒙着面纱的人影站在舞台上等候，上方包厢里满是发光的小眼睛](../media/chapter3-audience.webp)

<a name="fights"></a>

## 看懂攻击预兆

游戏共有 **27 场各不相同的首领战，每章 9 场**。顺利通关的话，**每章约 5 分钟**。每场首领战开头都有机会熟悉对手的招数。被击中三次，本次挑战结束。重试时会遇到同样的攻击模式，先前打赢的战斗仍然算数。

打完第 1 章的全部 9 场首领战可解锁第 2 章，通关第 2 章可解锁第 3 章。通关过的章节可以重玩。中途退出会保留已经打赢的场次，下次可以从退出前打到的首领重新开打。

- **最后一束光。** 跟着移动的蓝色缺口走，躲开红色横扫，在发光圆圈里停留，直到火花发出攻击。需要走出圆圈时，已积攒的能量会保留。挂锁图标表示红色板块不会移动。赝品太阳升起时，画面边缘的箭头和倒计时会告诉你，影子何时来、从哪里来。
- **不肯结束的那一小时。** 四条音轨合奏出一段令人不安的旋律。有些音符是呼唤，有些要由你接奏，还有些沉默本来就是乐谱的一部分。寡妇要你把刚才的声音再奏一遍。时钟有时要你倒着演奏。
- **保险丝里的城市。** 一只手操纵火花穿过歪斜的缺口和移动的圆环，另一只手在标记打开时发出一次信号。有些房间里，周围的一切都在重新排列，你却得原地不动。

![黑玻璃苍鹭悬在昏暗的屋顶上方，菱形障碍正在落下，画面上还有三个蓄能圆圈和一簇红色火花](../media/bad-reflex-heron.png)

| 第 2 章 · 吞时之钟 | 第 3 章 · 齿牙绘图师 |
| --- | --- |
| ![四条彩色节奏轨道中，一条轨道上的音符中心与判定线重合。下方是固定的开关标签 SA–SD。](../media/bad-reflex-bellmouth.png) | ![红色火花位于巨大下颚下方的一条弯曲街道上，画面提示从缺口穿过去](../media/bad-reflex-cartographer.png) |

*游戏画面录自 TX15 模拟器。*

### 试奏最初几个音

1. 第 2 章和第 3 章的**低音锁**以及**信号输入**都从检查四个开关开始。
2. 按编号顺序演奏四个音。在 TX15 上，**SA**、**SB**、**SC**、**SD** 对应 **1–4** 号音轨。Windows 版 Grand Theft Drone 的 TX-15 USB 预设也是如此。把开关向下拨到底来演奏，再向上拨回顶端，为下一次操作做准备。打开遥控器上的 **第 2 章和第 3 章 → 信号输入（Signal Controls）**，就能在解锁前练习。进入章节时，选择**跳过调音**即可继续。
3. 在吞时之钟的排练里，看到 **观察（WATCH）** 就先看它演奏。轮到你时，在音符中心越过判定线的瞬间拨动该轨道对应的开关。稍早或稍晚拨动也算命中。
4. 碰到休止符时，什么也别按。错过时机，就再看一遍同一乐句。第一个乐句是练习。

[查看适合你的遥控器的操作方式](../RADIO_COMPATIBILITY.md#four-signal-lanes)

<a name="install"></a>

## 在 EdgeTX 上玩

1. 获取 [`BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases)。先备份遥控器的 SD 卡，再将 ZIP 中的 **SCRIPTS** 文件夹复制到卡上。安全弹出后再取出卡。
2. 在遥控器上选择用于玩游戏的模型，在 **模型设置（Model Setup）** 中将 **内部射频（Internal RF）** 和 **外部射频（External RF）** 都设为 **关闭（Off）**。[通用 EdgeTX 设置指南](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)
3. 打开 **SYS → Tools → Bad Reflex**，选择 **开始第1章（Start Chapter 1）** 或 **继续第1章（Resume Chapter 1）**。在 **第2章和第3章（Chapters 2 + 3）** 中，可以查看各章解锁条件，也能进入已解锁的章节。剧情画面会自动推进。

<details>
<summary>遥控器与操作帮助</summary>

- 用控制移动的摇杆或滚轮浏览菜单。按 **Enter**，或用屏幕提示的带回弹开关确认。战斗中按 **RTN** 可暂停。按屏幕提示继续、返回或重试。
- 如果火花自己飘动，请进入 **输入设置（Input Setup）**，将控制移动的摇杆调回中位。
- 如果静默守门人无法验证存档进度，选 **查看重置内容（Review reset）**，先确认会清除哪些数据。在确认页按 **Enter** 才会执行重置。如果有通过验证的备份，按 **RTN** 后重新打开游戏，即可选择恢复。
- 如果 **Tools** 列表里没有游戏，检查 **SCRIPTS** 文件夹是否放在 SD 卡根目录。[支持的 EdgeTX 遥控器](../RADIO_COMPATIBILITY.md)
- Grand Theft Drone 更新后的街机版支持全部三章，并保存你打到的首领检查点。在 Windows 上可以通过 USB 连接遥控器。较早的街机版包含第 1 章。[USB 遥控器设置](../RADIO_COMPATIBILITY.md#play-with-a-usb-transmitter-on-windows)

![外部射频开启时，静默守门人阻止游戏开始，并指明两项都必须关闭的设置](../media/bad-reflex-quiet-warden.png)

</details>

独立版游戏在启动时读取遥控器的菜单语言。屏幕文字支持英语、西班牙语、法语、德语、巴西葡萄牙语、意大利语、波兰语、俄语、乌克兰语、日语、韩语、简体中文和繁体中文。如果菜单语言不受支持，或内存不足以载入译文，就会显示英语。低语提示和街机版均使用英语。

<a name="contribute"></a>

## 构建、扩展与参与开发

试着给黑玻璃苍鹭第一波攻击加一条更清楚的预警。玩一遍开场，看看你加的提示会不会在火花需要的地方出现。

[尝试第一次可玩的改动](../../CONTRIBUTING.md#one-small-change) · [阅读贡献指南](../../CONTRIBUTING.md)

Bad Reflex 由 **DefyGravityFPV / Variable Gravity** 制作。[Free Distribution License 1.0（免费分发许可证）](../../LICENSE) · [制作名单](../../NOTICE.md)
