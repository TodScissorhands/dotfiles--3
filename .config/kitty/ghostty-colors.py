#!/usr/bin/env python3
"""Translate Ghostty's generated pywal16 colors for Kitty's geninclude."""

from pathlib import Path
import re


def main():
    source = Path.home() / ".cache/wal/ghostty.conf"
    names = {
        "background": "background",
        "foreground": "foreground",
        "cursor-color": "cursor",
        "cursor-text": "cursor_text_color",
        "selection-background": "selection_background",
        "selection-foreground": "selection_foreground",
        "window-titlebar-background": "wayland_titlebar_color",
    }
    for line in source.read_text().splitlines():
        key, separator, value = line.partition("=")
        if not separator:
            continue
        key, value = key.strip(), value.strip()
        target = names.get(key)
        if key == "palette":
            index, separator, value = value.partition("=")
            if not separator or not index.strip().isdigit():
                continue
            index = int(index.strip())
            target = f"color{index}" if 0 <= index <= 255 else None
        if target and re.fullmatch(r"#[0-9a-fA-F]{6}", value.strip()):
            print(target, value.strip())


if __name__ == "__main__":
    main()
