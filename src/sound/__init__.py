"""Shutter sound, slot selection, gain and preview."""

from common import localize, menu, packet, source

from . import codec, font


def build(stock, lang, font_path=None):
    layout = source("sound/menus.json")[lang]
    raw = menu(layout["menu"], codec.UI_BYTES, stock)
    data = codec.encode(bytes(raw), layout["relocations"])
    resources = {
        "@LOCAL_FONT@": font.build(stock, font_path),
        "@STARTUP_AUDIO@": bytes.fromhex("".join(source("loader/data.json")["startup"]["frames"])),
    }
    return packet(localize("sound/menu.s", data, 0xC3204000, lang, resources=resources))
