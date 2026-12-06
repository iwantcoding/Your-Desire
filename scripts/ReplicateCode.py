import argparse
import os
import shutil
import time
from pathlib import Path

# hello this is hardcoded to some executor i use, and im not bothered enough to support multiple so add them urself if u need

FILES = ("Icons.lua", "UI.lua", "Main.lua", "YourDesire.lua")
SRC_DIR = Path(__file__).resolve().parent.parent / "src"


def get_target_dir() -> Path:
    home = Path(os.environ.get("HOME") or Path.home())
    return home / ".local" / "share" / "mk" / "mk-0" / "executor_files" / "YourDesire"


def sync_once(src_dir: Path, dst_dir: Path, last_mtimes: dict[str, int]) -> int:
    dst_dir.mkdir(parents=True, exist_ok=True)
    copied = 0
    for name in FILES:
        src_file = src_dir / name
        if not src_file.is_file():
            continue
        mtime_ns = src_file.stat().st_mtime_ns
        dst_file = dst_dir / name
        if last_mtimes.get(name) != mtime_ns or not dst_file.is_file():
            shutil.copy2(src_file, dst_file)
            last_mtimes[name] = mtime_ns
            copied += 1
            print(f"[sync] {name} -> {dst_file}", flush=True)
    return copied


def main() -> None:
    parser = argparse.ArgumentParser(description="repl local files to executor workspace")
    parser.add_argument("--once", action="store_true", help="Sync once and exit.")
    parser.add_argument("--interval", type=float, default=0.3, help="Poll interval in seconds (default: 0.3).")
    args = parser.parse_args()

    dst_dir = get_target_dir()
    last_mtimes: dict[str, int] = {}

    print(f"[watch] Source: {SRC_DIR}", flush=True)
    print(f"[watch] Target: {dst_dir}", flush=True)

    sync_once(SRC_DIR, dst_dir, last_mtimes)
    if args.once:
        return

    try:
        while True:
            time.sleep(args.interval)
            sync_once(SRC_DIR, dst_dir, last_mtimes)
    except KeyboardInterrupt:
        print("\n[watch] Stopped.", flush=True)


if __name__ == "__main__":
    main()
