#!/home/tod/.local/share/pipx/venvs/pywal16/bin/python
"""Privately generate and atomically install one pywal16 scheme cache entry."""

import argparse
import ctypes
import errno
import fcntl
import hashlib
import json
import os
from pathlib import Path
import tempfile

from pywal import colors, theme, util
from pywal.settings import CACHE_DIR


def scheme_path(image: str, cache_dir: Path) -> Path:
    """Ask pywal16 itself for the cache path matching the foreground command."""
    return Path(
        os.path.join(
            *colors.cache_fname(
                image, None, False, str(cache_dir), None, c16="darken"
            )
        )
    )


def valid_scheme(path: Path, image: str) -> bool:
    """Require a complete pywal16 scheme for this exact image."""
    try:
        data = theme.parse(str(path))
    except (OSError, ValueError, json.JSONDecodeError):
        return False

    return (
        data.get("checksum") == util.get_img_checksum(image)
        and data.get("wallpaper") == colors.normalize_img_path(image)
        and isinstance(data.get("special"), dict)
        and isinstance(data.get("colors"), dict)
        and all(f"color{number}" in data["colors"] for number in range(16))
    )


def lock_path(runtime_dir: Path, target: Path) -> Path:
    """Use the actual pywal16 target path to make a per-image lock identity."""
    identity = hashlib.sha256(os.fsencode(str(target))).hexdigest()
    locks_dir = runtime_dir / "wallpaper-prewarm"
    locks_dir.mkdir(mode=0o700, exist_ok=True)
    return locks_dir / f"{identity}.lock"


def try_lock(path: Path, blocking: bool) -> int | None:
    descriptor = os.open(path, os.O_CREAT | os.O_RDWR, 0o600)
    flags = fcntl.LOCK_EX if blocking else fcntl.LOCK_EX | fcntl.LOCK_NB
    try:
        fcntl.flock(descriptor, flags)
    except BlockingIOError:
        os.close(descriptor)
        return None
    return descriptor


def install_if_absent(source: Path, target: Path) -> bool:
    """Atomically publish a complete file across the runtime/cache FS boundary."""
    target.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    if not hasattr(os, "O_TMPFILE"):
        return False

    descriptor = os.open(
        str(target.parent), os.O_WRONLY | os.O_TMPFILE, 0o600
    )
    try:
        with source.open("rb") as private_file:
            while chunk := private_file.read(1024 * 1024):
                os.write(descriptor, chunk)
        os.fsync(descriptor)

        # linkat(AT_EMPTY_PATH) gives the unnamed, complete inode its final
        # name without first creating a visible staging file in ~/.cache/wal.
        libc = ctypes.CDLL(None, use_errno=True)
        linked = libc.linkat(
            descriptor,
            ctypes.c_char_p(b""),
            -100,  # AT_FDCWD
            ctypes.c_char_p(os.fsencode(target)),
            0x1000,  # AT_EMPTY_PATH
        )
        if linked == 0:
            return True
        if ctypes.get_errno() == errno.EEXIST:
            return False
        return False
    finally:
        os.close(descriptor)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image")
    arguments = parser.parse_args()

    image = os.path.abspath(arguments.image)
    if not os.path.isfile(image):
        return 0

    try:
        os.nice(19)
    except OSError:
        pass

    runtime_value = os.environ.get("XDG_RUNTIME_DIR")
    if not runtime_value or not os.path.isdir(runtime_value):
        return 0
    runtime_dir = Path(runtime_value)
    target_cache = Path(CACHE_DIR)
    target = scheme_path(image, target_cache)

    if valid_scheme(target, image):
        return 0

    image_lock = try_lock(lock_path(runtime_dir, target), blocking=False)
    if image_lock is None:
        return 0

    try:
        # Another completed job may have populated it while this job waited.
        if valid_scheme(target, image):
            return 0

        with tempfile.TemporaryDirectory(
            prefix="pywal16-prewarm-", dir=runtime_dir
        ) as temporary:
            temporary_cache = Path(temporary) / "cache"
            colors.get(
                image,
                light=False,
                backend=None,
                cache_dir=str(temporary_cache),
                sat=None,
                c16="darken",
                cst=None,
            )
            private_scheme = scheme_path(image, temporary_cache)
            if not valid_scheme(private_scheme, image):
                return 0

            merge_lock_path = runtime_dir / "wallpaper-prewarm" / "merge.lock"
            merge_lock = try_lock(merge_lock_path, blocking=True)
            if merge_lock is None:
                return 0
            try:
                if valid_scheme(target, image):
                    return 0
                install_if_absent(private_scheme, target)
            finally:
                os.close(merge_lock)
    finally:
        os.close(image_lock)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
