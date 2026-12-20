# Wonder Lantern Z6

**简体中文** · [English](README.en.md) · [开发文档](CONTRIBUTING.md) · [完整构建指南](docs/build.md) · [许可证](LICENSE)

Nikon Z6 一代 C 3.80 的加载器和功能模块源码，对应 2026 年 12 月 14 日中英文版。用尼康原厂 `Z_6_0380.bin` 在本地构建。

## 安装与换版

[中文套件](cn/) · [英文套件](en/) · [示例声音](SHUTTER/) · [声音要求](声音要求.md)

1. 关机并备份存储卡。保留 `SHUTTER/`、`ShuttersoundMEM.SEL`、`SlowshutterMEM.sel` 和 `GridMEM.SEL`。
2. 从同一语言目录选取文件。首次安装或切换完整套件时，将 `EG162080.BIN` 和需要的功能模块放入卡根。卡根只留一份更新文件。从中文切换到英文时先移走 `WiFi5G.BIN`。
3. 电量充足时进入「设定 → 固件版本」，按机身提示完成更新。更新期间保持供电，存储卡留在机内。完成后重新开机，等待卡灯熄灭。
4. 已装对应加载器时，关机后只换卡上的模块再重启。四项通用功能全部启用时，设定菜单增加快门声、慢门和辅助线三个入口，背屏取景显示电量百分比。

## 功能与源码

| 功能 | 构建参数 | 输出文件 |
| --- | --- | --- |
| [公共加载器与菜单](src/loader/) | `--mode loader` | `EG162080.BIN` |
| [自定义快门声](src/sound/) · 15 个槽位、七档音量 | `sound` | `Shuttersound.bin` |
| [延长慢门](src/slow/) · 最长 900 秒、肩屏倒计时 | `slow` | `Slowshutter.bin` |
| [自定义辅助线](src/grid/) · 构图线、画幅遮挡和 NEF 裁切信息 | `grid` | `Grid.BIN` |
| [背屏电量百分比](src/battery/) | `battery` | `BATDISP.BIN` |
| [Wi-Fi 5 GHz](src/wifi.py) · 中文版选配 | `wifi` | `WiFi5G.BIN` |

## 单独构建慢门模块

将原厂文件放在仓库上一级，在仓库根目录运行以下命令。

```sh
python -m pip install -r src/requirements.txt
python build.py --source ../Z_6_0380.bin --language cn --mode card --features slow --output output/slow-cn
```

生成 `output/slow-cn/card/Slowshutter.bin` 和 `output/slow-cn/SHA256.txt`。将 `--language cn` 换成 `--language en` 即可构建英文版，另选一个新的输出目录。

## 套件配对

| 语言 | 加载器 SHA-256 前缀 | 功能 |
| --- | --- | --- |
| 中文 `cn` | `e05ef59c` | 快门声、慢门、辅助线、背屏电量，另可选 Wi-Fi 5 GHz |
| 英文 `en` | `1e4e572e` | 快门声、慢门、辅助线、背屏电量 |

[构建完整套件](docs/build.md) · [各版本完整哈希](src/expected.json) · [文件校验清单](SHA256.txt)
