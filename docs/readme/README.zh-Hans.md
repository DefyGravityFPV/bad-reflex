<!-- Source README.md SHA256: d9af2fe0cec7fe1d44baf622019a169a6f647b2983e74a3213ec8b2020d27166 -->

<details>
<summary>🌐 语言 · <strong>简体中文</strong></summary>

<p>
  <a href="../../README.md">English</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pl.md">Polski</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <strong>简体中文</strong> · <a href="README.zh-Hant.md">繁體中文（台灣）</a>
</p>

</details>

<p align="center"><img src="../media/readme-cover.webp" alt="黑玻璃苍鹭叼着一根发光的保险丝，飞过错综交叠的屋顶"></p>

<h1 align="center">Bad Reflex</h1>

<p align="center">一款在彩屏 EdgeTX 遥控器上玩的古怪小型首领战游戏。</p>

**[下载最新版 EdgeTX ZIP](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)** &ensp;│&ensp; **[更多游戏](https://github.com/DefyGravityFPV/game-portfolio)**

[在 EdgeTX 上安装](#install) · [剧情](#story) · [首领战](#fights) · [遥控器操作](#controls) · [街机集成](#arcade)

<a name="install"></a>

## 在 EdgeTX 上玩

1. [下载 `BadReflex-EdgeTX.zip`](https://github.com/DefyGravityFPV/bad-reflex/releases/latest/download/BadReflex-EdgeTX.zip)并解压。
2. 备份遥控器的 SD 卡。将解压得到的 **SCRIPTS** 文件夹复制到 SD 卡的**根目录**。如果系统提示合并文件夹，请合并。复制完成后安全弹出 SD 卡。
3. 在遥控器上选择游戏专用模型，在 **模型设置（Model Setup）** 中将 **内部射频（Internal RF）** 和 **外部射频（External RF）** 都设为 **关闭（Off）**。
4. 打开 **SYS → Tools → Bad Reflex**，选择 **开始第1章（Start Chapter 1）**。

[支持的遥控器和固件](../RADIO_COMPATIBILITY.md#firmware-floors-and-stock-confirm-controls) · [通用 EdgeTX 设置指南](https://github.com/DefyGravityFPV/game-portfolio/blob/main/edgetx/README.md)

<a name="story"></a>

## 最后一束光

*全城的灯都熄了。只剩一块招牌还亮着。*

你扮演一簇红色火花，穿行在一座连钟表都会骗人、家具会偷听、钟还会要你把刚才的声音再奏一遍的城市里。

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

<a name="controls"></a>

## 遥控器操作

- **操控。** Mode 2 使用右摇杆。
- **菜单。** 用滚轮或摇杆移动选项，按 **Enter** 或用屏幕提示的开关确认。按 **RTN** 暂停或返回。
- **音符。** 在第 2、3 章，把提示的开关向下拨到底来演奏，再向上拨到底以备下次操作。出厂配置的 TX15 上，**1–4 号轨道**对应 **SA–SD**。

前往 **第2章和第3章 → 信号输入** 练习。对阵吞时之钟时，在音符中心到达判定线时拨动开关。第 3 章则在出现 **现在演奏** (**PLAY NOW**) 提示时拨动。 [查找遥控器的开关配置](../RADIO_COMPATIBILITY.md#four-signal-lanes)

## 遥控器故障排查

- **Tools 中找不到 Bad Reflex。** 检查 SD 卡中是否有 `SCRIPTS/TOOLS/Bad Reflex.lua`。请复制整个 **SCRIPTS** 文件夹，这样游戏才能找到所需文件。
- **火花自行飘动，或由错误的摇杆控制。** 打开 **输入设置（Input Setup）**。用 **校准中点** (**Calibrate center**) 修正漂移，或用 **转向 X 轴** (**Steer X**) 和 **转向 Y 轴** (**Steer Y**) 更改控制轴。
- **静默守门人提示射频问题。** 按 **RTN**，在**模型设置**中关闭两个射频模块，再重新打开 Bad Reflex。

![外部射频开启时，静默守门人阻止游戏开始，并指明两项都必须关闭的设置](../media/bad-reflex-quiet-warden.png)

<a name="arcade"></a>

## 街机集成

Bad Reflex 可以在兼容 Cabinet API v1 的宿主程序中运行。导出内容包含第 1 章，以及供第 2 章和第 3 章使用的独立分段。 [导出和集成指南](../../CONTRIBUTING.md#export-the-arcade-cabinet)

<a name="contribute"></a>

## 构建、扩展与参与开发

试着给黑玻璃苍鹭第一波攻击加一条更清楚的预警。玩一遍开场，看看你加的提示会不会在火花需要的地方出现。

[尝试第一次可玩的改动](../../CONTRIBUTING.md#one-small-change) · [阅读贡献指南](../../CONTRIBUTING.md)

Bad Reflex 由 **DefyGravityFPV / Variable Gravity** 制作。[Free Distribution License 1.0（免费分发许可证）](../../LICENSE) · [制作名单](../../NOTICE.md)
