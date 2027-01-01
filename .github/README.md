# 团伙作案 · 跨年夜版

一个人，几轮录制，一伙同犯。每次倒带，过去的你会照原先的按键行动。你能换个位置接住上一轮扔出的东西，也能把当时追在身后的保安引走。

七卷 56 案全部开放。标题画面按 **Enter** 从便利店开始，在「选择案件」中可以直接跳关。游戏内「放映室」收录每案的正片和加映，共 112 条路线。

## 运行

用 Godot 4.7.2 标准版导入 [Street/project.godot](../Street/project.godot)，等素材导入完成后按 F5。项目使用 GDScript 和 Forward+。运行游戏无需 Python 或 FFmpeg。

也可以从仓库根目录运行以下命令。请将 `godot` 换成本机的 Godot 可执行文件路径，或将其加入 PATH。

```sh
godot --headless --path Street --import
godot --path Street
```

导出 Windows x64 版本需要同版本的导出模板。导出预设已启用资源嵌入，输出目录可自行指定。下面的命令会在项目根目录生成一个独立可执行文件。

```sh
godot --headless --path Street --export-release "Windows Desktop" ../OneManGang.exe
```

## 操作

| 键盘 | 动作 |
| --- | --- |
| WASD 或方向键、Shift | 移动、加速 |
| E | 上手、松手、上车、交货。携货人或载货司机到车门旁主动交货 |
| F、空格 | 投出、撞击 |
| R | 留下这一轮，全场倒带，从开头加入 |
| T、Z | 重试当前轮、撤销最近一轮录制 |
| Q | 静止时按住快进 |
| Esc、F11 | 暂停、切换全屏 |

现场只允许整轮倒带。观看影片时可以切换轮次、逐步回看。详见[完整操作表](../说明/操作表.md)。本机档案保存在 Windows 的 `%APPDATA%\Godot\app_userdata\One Man Gang`，工程版和导出版共用。

## 工程与验证

[工程索引](../工程索引.md)列出玩法、关卡、角色、界面、音效的代码位置及录影步骤。完成首次资源导入后，从根目录运行以下命令，分别复测正片和加映。测试脚本通过键盘和模拟手柄事件执行路线。

```sh
godot --headless --path Street --script ../review5/inputs.gd
godot --headless --path Street --script ../review5/inputs.gd -- alt
```

- [发行记录](../review5/发行记录/)保留 229 轮的剪辑单、结案数据和镜头校验值。实机影片和打包程序单独保存，游戏内播放使用工程自带数据。
- [跨年夜版测试记录](../说明/测试记录.md)记录本地交付当时的验证结果和限制，早于本次仓库同步。
- [录影工具](../review5/filmroom/)可重新生成分案影片和离线放映页。`review4/` 留存现场版 16 案的测试档案，当前版本使用 `review5/`。

[素材与许可](../说明/素材与许可.md) · [早期音频制作记录](../AUDIO.md) · [Godot 引擎许可](../说明/Godot-LICENSE.txt)
