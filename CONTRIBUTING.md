# Wonder Lantern Z6 开发指南

**简体中文** · [English](CONTRIBUTING.en.md) · [首页](README.md) · [环境与构建命令](docs/build.md)

本文以 Z6 一代 C 3.80 的中英文版为基线。从[改一处菜单文字](#改一处菜单文字)开始，可以在电脑上走完一次「读入原厂包 → 构建模块 → 检查差异」的流程，全程无需连接相机。

## 改动会影响哪些文件

| 开发任务 | 从这里读 | 需要核对的结果 |
| --- | --- | --- |
| 改声音菜单、试听或音量 | [菜单汇编](src/sound/menu.s)、[菜单数据](src/sound/menus.json)、[资源编码](src/sound/codec.py) | 两种语言的 `Shuttersound.bin`，15 个槽位、七档音量、重启恢复和连拍重新起音 |
| 改慢门菜单或倒计时 | [菜单](src/slow/menu.s)、[倒计时](src/slow/countdown.s)、[模块布局](src/slow/__init__.py) | `Slowshutter.bin` 的开关、肩屏倒计时和设置恢复。修改 `SLOTS` 时还要重建[加载器曝光表](src/loader/tables.py) |
| 改辅助线图案或顺序 | [绘制](src/grid/menu/guides.inc)、[菜单](src/grid/menu/native_menu.c)、[资源](src/grid/resources.py) | `Grid.BIN` 的 LCD、EVF 和十个已保存槽位。裁切逻辑另见 [crop](src/grid/crop/) |
| 改背屏电量 | [绘制](src/battery/render.c)、[模块入口](src/battery/module.c)、[启动逻辑](src/battery/boot.c) | `BATDISP.BIN` 的 0、9、10、99、100 和无效读数回退。改启动逻辑还需核对主固件 |
| 改 Wi-Fi 选项 | [中文加载器扩展与启用文件](src/wifi.py) | 中文 `EG162080.BIN` 和 8 字节的 `WiFi5G.BIN`。英文套件保持原厂无线行为 |
| 改开机挂载或共用菜单 | [加载器构建](src/loader/__init__.py)、[公共菜单](src/loader/menu.s)、[段布局](src/loader/layout.json) | 两份 `EG162080.BIN` 及所有受影响模块 |

## 改一处菜单文字

示例把英文慢门标题 `Long Exposure & Countdown` 中的 `&` 替换为 `+`。两个字符的 UTF-16LE 编码长度相同，菜单内其他字符串的位置保持不变。

1. 在仓库根目录运行 `python -m pip install -r src/requirements.txt`，将原厂文件放在 `../Z_6_0380.bin`。
2. 打开 [slow/menus.json](src/slow/menus.json) 的 `en` 段。键 `0x49c` 是菜单缓冲区偏移，值以 `2600` 开头。字符串值表示十六进制字节，数组表示从原厂 EG 的指定偏移复制指定长度。
3. 在仓库根目录启动 `python -B`，粘贴以下代码。它临时替换模块读取的菜单数据，保留磁盘上的源码、发布文件及预期哈希。

```python
import binascii
import struct
import sys
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, "src")
import slow
from common import source
from firmware import read_stock, sha

stock = read_stock(Path("../Z_6_0380.bin"))
original = slow.build(stock, "en")
assert original == Path("en/Slowshutter.bin").read_bytes()

layout = source("slow/menus.json")
label = layout["en"]["0x49c"]
assert label.startswith("2600")
layout["en"]["0x49c"] = "2b00" + label[4:]
with patch.object(slow, "source", return_value=layout):
    candidate = slow.build(stock, "en")

assert len(candidate) == len(original) == 12320
changes = [i for i, (a, b) in enumerate(zip(original, candidate)) if a != b]
assert changes == [0x14, 0x15, 0x27F8]
assert "Long Exposure + Countdown".encode("utf-16le") in candidate
stored = struct.unpack_from("<I", candidate, 20)[0]
assert stored == binascii.crc_hqx(candidate[:20] + bytes(4) + candidate[24:], 0)
print([hex(i) for i in changes], sha(candidate))
```

预期输出如下。

```text
['0x14', '0x15', '0x27f8'] bd59bb26bc57a6ff4c206cd9ce5f55e44c7bfc97ce0a973f35b49e0494ea77be
```

`0x14`、`0x15` 是包头校验值中变化的两个字节。`0x27f8` 是模块文件里变动的字符字节。它与菜单缓冲区偏移 `0x49c` 使用不同的起点。

要在自己的分支实际修改标题，编辑同一条菜单数据。运行 `slow.build(stock, "en")` 即可在内存中检查新结果。[build.py](build.py) 的发布流程会将成品与 [expected.json](src/expected.json) 逐项比对。新内容在审查通过并登记为新版本前会触发 `SHA-256 mismatch`，不写入输出目录。

## 从构建入口追到相机加载器

1. [firmware.py](src/firmware.py) 的 `read_stock()` 核对原厂包和提取出的 EG。`selected()` 按语言、输出模式和选项确定要生成的文件。
2. [build.py](build.py) 的 `compile_files()` 调用各模块的构建函数。辅助线由[独立进程](src/grid/__main__.py)使用 GCC 13.2.1 编译，加载器和背屏电量使用 GCC 15.2.1。
3. [common.py](src/common.py) 的 `sections()` 按 `.section .text.名称` 拆分汇编。各段独立解析标签。[layout.json](src/loader/layout.json) 每行依次给出路径、段名、虚拟地址、预期长度、汇编方式和可选的前部跳过字节数。EG 文件偏移等于虚拟地址减去 `0x10020000`。
4. 加载器依次写入各段、资源表、转接代码和[固定修改点](src/loader/sites.json)。`thumb` 项在目标地址汇编，其余项写入字节。改动前后检查最终写入范围，特别是偏移 `[0xEA00, 0xEF7C)` 的启动音频和已配对设备菜单使用的样式表。
5. `check_file()` 核对文件身份和校验值，`write_new()` 在新目录发布前读回检查。[构建指南](docs/build.md) 列出了完整命令。

### 卡文件接口

快门声、慢门、辅助线和电量包使用 32 字节小端头部。下表偏移均从文件开头算起。

| 偏移 | 字段 |
| --- | --- |
| `0x00`、`0x04`、`0x08` | 标识 `0x4352365A`、接口版本 `2`、目标 `0x03800600` |
| `0x0C` | 入口偏移。背屏电量为 `0x40`，其余三项为 0 |
| `0x10` | 包体长度，不含头部 |
| `0x14` | 先将此字段的 4 字节清零，再对整包计算 `binascii.crc_hqx(data, 0)` |
| `0x18`、`0x1C` | 保留字段，均为 0 |

Wi-Fi 使用独立的 8 字节启用记录。辅助线还有固定入口 `guide_submit = 0x2C5C`，详见[辅助线组包函数](src/grid/__init__.py)。

## 新增功能

- **扩展现有模块**。先确认包体容量、入口偏移和设置文件格式。移动辅助线菜单行时，同时检查 [resources.py](src/grid/resources.py) 的标签顺序和 [native_menu.c](src/grid/menu/native_menu.c) 的槽位转换。以已保存的图案 ID 验证兼容性。
- **增加独立模块**。在 `src/` 下放置模块源码，在 [firmware.py](src/firmware.py) 的 `FEATURES` 中登记选项和文件名，并在 `compile_files()` 中接入构建。`COMMON` 取当前表的前四项，新选项放在末尾可保持默认组合不变。
- **让机身加载新文件**。为新模块设计文件识别、内存归属、启动时机和缺失或损坏时的回退。需要新入口时同步修改共享加载器。命令行登记只决定生成哪些文件。
- **增加菜单文字**。声音和慢门共用 [text_style.s](src/text_style.s)。改变字符串长度时核对长度、对齐和重定位记录。声音字体由 [font.py](src/sound/font.py) 在构建时读取原厂包和本机字体生成。辅助线用 [locale_block()](src/grid/compile.py) 写入独立的 384 字节区域。

## 验证与提交

1. **主机**。从未修改的版本复现目标文件，保存输入哈希、编译器版本、命令和输出哈希。比较修改前后的长度、差异范围、入口和 CRC。复测中英文及已有设置。
2. **启动与菜单**。改动公共加载器时，从初始化入口测试声音、慢门、辅助线、电量和 CardIO 的 32 种有无组合。重点检查保留设置、前四项开启、CardIO 缺席时，三个菜单同时出现，背屏显示电量。CardIO 是独立兼容模块。中文 Wi-Fi 开关另测。
3. **模拟器和实机**。分别记录测试环境和操作结果。覆盖无模块启动、模块缺失或损坏、重启恢复、「已配对设备」和「固件版本」页面。涉及显示时分别检查 LCD 与 EVF。
4. **提交**。说明修改目标、受影响的文件及是否要更新加载器。新版本经核对后同步更新 [expected.json](src/expected.json)、双语说明和仓库 [SHA256.txt](SHA256.txt)。仓库清单使用相对路径，排除清单自身。提交遵循[项目许可](LICENSE)。
