# 构建 Wonder Lantern Z6

[首页](../README.md) · [English](build.en.md)

## 原厂输入

| 项目 | 值 |
| --- | --- |
| 机型 | Nikon Z6 一代 C 3.80 |
| 文件 | `Z_6_0380.bin` |
| 大小 | 34,923,366 字节 |
| SHA-256 | `ff978ffdf77c58c0b861a06e16d432d5886969f3cdd05d62f6c8e82e8a4cea54` |

将文件放在仓库上一级，从仓库根目录运行命令。每次构建使用新的输出目录。

## 构建环境

使用 Python 3.12 或 3.14，保留默认断言检查。运行 `python -m pip install -r src/requirements.txt` 安装 Keystone 和 FontTools。

| 目标 | 所需工具或本地文件 |
| --- | --- |
| 慢门、Wi-Fi 卡文件 | Python 和 Keystone |
| 中英文快门声 | FontTools 和本机的微软雅黑 `msyh.ttc` |
| 加载器、背屏电量 | Arm GNU Toolchain 15.2.Rel1，GCC `15.2.1` |
| 辅助线 | Arm GCC `13.2.1`、binutils、C 头文件和 libgcc |

快门声模块的[字体构建代码](../src/sound/font.py)从原厂包读取字形表，从微软雅黑第一个字面读取「兔」字轮廓，在内存中生成字体。Windows 自动查找系统字体目录。其他环境用 `--font /path/to/msyh.ttc` 指定本地文件。

## 完整构建

### Windows 与 WSL

Windows 的 PATH 使用 GCC 15.2.1。WSL 中使用 Ubuntu 24.04 的 `gcc-arm-none-eabi` 13.2.1 和 `python3-venv`。在 PowerShell 中创建辅助线模块的编译环境。

```powershell
wsl -d Ubuntu-24.04 --exec python3 -m venv .venv
wsl -d Ubuntu-24.04 --exec .venv/bin/python -m pip install keystone-engine==0.9.2
$gridPython = (wsl -d Ubuntu-24.04 --exec realpath -s .venv/bin/python).Trim()
```

以下两条命令分别构建中文五项和英文四项。

```powershell
python build.py --source ../Z_6_0380.bin --language cn --features sound slow grid battery wifi --output output/cn --grid-wsl Ubuntu-24.04 --grid-python "$gridPython"
python build.py --source ../Z_6_0380.bin --language en --output output/en --grid-wsl Ubuntu-24.04 --grid-python "$gridPython"
```

### 同一系统安装两套编译器

`--gcc15-bin` 和 `--gcc13-bin` 分别指定两套工具链的 `bin` 目录。将示例路径替换成本机路径。

```sh
python build.py --source ../Z_6_0380.bin --language cn --output output/cn-default --gcc15-bin /opt/arm-15/bin --gcc13-bin /opt/arm-13/bin --font /path/to/msyh.ttc
```

## 按需构建

```sh
python build.py --source ../Z_6_0380.bin --language cn --mode loader --output output/loader-cn
python build.py --source ../Z_6_0380.bin --language en --mode card --features sound slow --output output/en-pair
```

| 参数 | 含义 |
| --- | --- |
| `--language cn` / `en` | 选择中文或英文套件 |
| `--mode both` / `loader` / `card` | 默认生成加载器和模块，也可单独生成加载器或模块 |
| `--features` | 默认选择 `sound slow grid battery`。指定列表时只生成列出的模块。仅构建加载器时省略此参数 |
| `wifi` | 中文套件的附加选项，向无线配置请求 `US / -1` |

## 输出与源码

`loader/` 存放 `EG162080.BIN`，`card/` 存放功能模块。构建程序按[完整哈希表](../src/expected.json)检查文件，再写入磁盘并读回校验。输出目录中的 `SHA256.txt` 记录本次构建结果。[仓库校验清单](../SHA256.txt)覆盖源码、文档、套件和示例音源。

- [加载器布局](../src/loader/layout.json) 按写入顺序列出源文件、段名、地址、长度、汇编方式和跳过的字节数。[固定修改点](../src/loader/sites.json) 记录指令和数据修改。
- [快门声](../src/sound/)与[慢门](../src/slow/)分别使用各自的 `menus.json`，共用[文字样式](../src/text_style.s)。
- [辅助线菜单和绘制](../src/grid/menu/)与[裁切元数据](../src/grid/crop/)独立编译。[电量](../src/battery/)包含启动和绘制逻辑。[Wi-Fi](../src/wifi.py)包含中文加载器扩展和启用文件的生成逻辑。
