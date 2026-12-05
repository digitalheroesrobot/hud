#!/usr/bin/env python3
"""Build a native desktop executable bundle with PyInstaller."""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Package a PySide6 desktop application for the current operating system."
    )
    parser.add_argument("--entrypoint", required=True, help="Python application entry-point file.")
    parser.add_argument("--name", required=True, help="Output application name.")
    parser.add_argument("--dist-dir", default="dist", help="Output directory for the executable bundle.")
    parser.add_argument("--work-dir", default="build-work", help="PyInstaller temporary work directory.")
    parser.add_argument("--spec-dir", default="build-spec", help="Directory for the generated spec file.")
    parser.add_argument("--app-requirements", help="Optional application requirements file.")
    parser.add_argument("--wheelhouse", help="Local wheel directory used for offline app dependency installation.")
    parser.add_argument("--add-data", action="append", default=[], metavar="SOURCE=DEST",
                        help="Add a data file or directory; may be repeated.")
    parser.add_argument("--hidden-import", action="append", default=[], help="Hidden import; may be repeated.")
    parser.add_argument("--collect-all", action="append", default=[], help="Collect all package data/binaries; may be repeated.")
    parser.add_argument("--exclude-module", action="append", default=[], help="Exclude a module; may be repeated.")
    parser.add_argument("--icon", help="Application icon (.ico on Windows, .icns on macOS, supported formats on Linux).")
    parser.add_argument("--onefile", action="store_true", help="Create one executable instead of the recommended onedir bundle.")
    parser.add_argument("--console", action="store_true", help="Keep a console window for diagnostics.")
    parser.add_argument("--smoke-test", action="store_true", help="Launch the built application with --smoke-test and verify it exits successfully.")
    parser.add_argument("--clean", action="store_true", help="Remove previous output and temporary build directories.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    entrypoint = Path(args.entrypoint).expanduser().resolve()
    if not entrypoint.is_file():
        raise SystemExit(f"ERROR: Entry-point file does not exist: {entrypoint}")
    if not args.name or any(ch in args.name for ch in '<>:"/\\|?*'):
        raise SystemExit("ERROR: Application name contains unsupported characters.")

    dist_dir = Path(args.dist_dir).expanduser().resolve()
    work_dir = Path(args.work_dir).expanduser().resolve()
    spec_dir = Path(args.spec_dir).expanduser().resolve()
    wheelhouse = Path(args.wheelhouse).expanduser().resolve() if args.wheelhouse else None

    if args.app_requirements:
        requirements = Path(args.app_requirements).expanduser().resolve()
        if not requirements.is_file():
            raise SystemExit(f"ERROR: Requirements file does not exist: {requirements}")
        if wheelhouse is None or not wheelhouse.is_dir():
            raise SystemExit("ERROR: --wheelhouse is required with --app-requirements for offline dependency installation.")
        subprocess.run(
            [sys.executable, "-m", "pip", "install", "--no-index", "--find-links", str(wheelhouse),
             "-r", str(requirements)],
            check=True,
        )

    if args.clean:
        for path in (dist_dir / args.name, work_dir / args.name, spec_dir / args.name):
            if path.is_dir():
                shutil.rmtree(path)
            elif path.is_file():
                path.unlink()
        spec_file = spec_dir / f"{args.name}.spec"
        if spec_file.is_file():
            spec_file.unlink()

    dist_dir.mkdir(parents=True, exist_ok=True)
    work_dir.mkdir(parents=True, exist_ok=True)
    spec_dir.mkdir(parents=True, exist_ok=True)

    command = [
        "--noconfirm",
        "--clean",
        "--name", args.name,
        "--distpath", str(dist_dir),
        "--workpath", str(work_dir),
        "--specpath", str(spec_dir),
    ]
    command.append("--onefile" if args.onefile else "--onedir")
    command.append("--console" if args.console else "--windowed")

    if args.icon:
        icon_path = Path(args.icon).expanduser().resolve()
        if not icon_path.is_file():
            raise SystemExit(f"ERROR: Icon file does not exist: {icon_path}")
        command.extend(["--icon", str(icon_path)])

    for item in args.add_data:
        if "=" not in item:
            raise SystemExit(f"ERROR: Invalid --add-data value '{item}'. Use SOURCE=DEST.")
        source, destination = item.split("=", 1)
        source_path = Path(source).expanduser().resolve()
        if not source_path.exists():
            raise SystemExit(f"ERROR: Data source does not exist: {source_path}")
        command.extend(["--add-data", f"{source_path}{os.pathsep}{destination}"])

    for value in args.hidden_import:
        command.extend(["--hidden-import", value])
    for value in args.collect_all:
        command.extend(["--collect-all", value])
    for value in args.exclude_module:
        command.extend(["--exclude-module", value])
    command.append(str(entrypoint))

    print(f"Building {args.name} for {sys.platform} with Python {sys.version.split()[0]}")
    from PyInstaller.__main__ import run as pyinstaller_run
    pyinstaller_run(command)

    executable = dist_dir / args.name / (args.name + (".exe" if os.name == "nt" else ""))
    if args.onefile:
        executable = dist_dir / executable.name
    if not executable.is_file():
        raise SystemExit(f"ERROR: Expected executable was not created: {executable}")

    if args.smoke_test:
        environment = os.environ.copy()
        environment.setdefault("QT_QPA_PLATFORM", "offscreen")
        subprocess.run([str(executable), "--smoke-test"], env=environment, check=True, timeout=60)

    print(f"Build completed: {executable}")
    print(f"Distribution directory: {dist_dir / args.name if not args.onefile else dist_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
