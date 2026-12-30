# 团伙作案 · 现场版

一个人，几轮录制，一伙同犯。每轮结束，现场回到第零秒。过去的你按原先的按键重新行动，新加入的你可以改变结果。16 个案件全部开放。

## 运行

使用 Godot 4.7.2 标准版，导入 [Street/project.godot](../Street/project.godot)，等待资源导入完成，按 F5 启动。项目使用 GDScript 和 Forward+，音频与场景资源已随源码提交。运行游戏无需安装 Python 或 FFmpeg。

也可以在仓库根目录执行以下命令。

```sh
godot --headless --path Street --import
godot --path Street
```

导出 Windows x64 版本时，先安装与编辑器匹配的导出模板，然后执行 `godot --headless --path Street --export-release "Windows Desktop"`。生成的可执行文件位于 `现场版/`。

## 操作

| 按键 | 动作 |
| --- | --- |
| WASD 或方向键、Shift | 移动、加速 |
| E | 拿放、操作、搭手、上下车。持货人或载货司机到接应车尾再次按 E 交货 |
| F、空格 | 抛掷、推撞 |
| R | 保存本轮，全场倒带，下一名同伙加入 |
| T、Z | 重试当前轮、整条撤销最近一条录制 |
| Q、H | 站定时按住快进、按住查看线索 |
| Esc、F11 | 暂停、全屏 |

## 开发与验证

- `Street/sim.gd` 和 `Street/tempo.gd` 负责固定步长模拟、协作规则与交互判定。
- `Street/plans.gd` 定义关卡。 `Street/routes.gd` 保存官方操作路线。
- `Street/stage*.gd`、`Street/cast*.gd` 和 `Street/scene.gd` 生成场景、角色与动态反馈。
- `review4/` 包含自动化测试、实机录制与放映页生成脚本。 `recordings/` 中的 JSON 用于比对本版的 52 轮输入、事件、分数及源码摘要。

从仓库根目录运行以下测试。

```sh
godot --headless --path Street --script ../review4/solve.gd -- all
godot --headless --path Street --script ../review4/discovery.gd
```

安装 Python 3.13 或更新版本后，可用 `python review4/recheck.py` 对照已归档的录制数据复跑全部案件。修改源码后，可用 `python review4/recheck.py --sim-only` 只检查当前模拟。录制视频另需 FFmpeg 和可用的图形环境，可用 `GODOT` 与 `FFMPEG` 环境变量指定程序路径。运行 `python review4/movies.py all` 生成录像及新记录，运行 `python review4/finals.py` 生成后四案合剪。

[音频制作说明](../AUDIO.md) · [Godot 引擎许可](../现场版/Godot-LICENSE.txt)
