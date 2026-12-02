#!/usr/bin/env python3
"""
Download, validate, normalize, and publish a DLSS Enabler archive from a Discord
attachment URL (or local .zip path) to GitHub Releases on benjamimgois/OptiScaler-builds,
then atomically update versions.json on branch nightly-action.
"""

import argparse
import base64
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.parse
import zipfile
from pathlib import Path
from typing import Dict, List, Optional, Tuple


DEFAULT_REPO = "benjamimgois/OptiScaler-builds"
DEFAULT_BRANCH = "nightly-action"
MIN_ZIP_SIZE_BYTES = 10 * 1024
USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64) Gecko/20100101 Firefox/135.0"


def run_cmd(cmd: List[str], input_data: Optional[str] = None, check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd,
        input=input_data,
        text=True,
        capture_output=True,
        check=check,
    )


def original_filename_from_source(source: str) -> str:
    if source.startswith(("http://", "https://")):
        parsed = urllib.parse.urlparse(source)
        raw_name = os.path.basename(parsed.path)
        name = urllib.parse.unquote(raw_name)
        if not name:
            raise ValueError(f"Could not extract filename from URL: {source}")
        return name
    return os.path.basename(source)


def detect_channel(filename: str, override: str = "auto") -> str:
    if override != "auto":
        return override
    upper = filename.upper()
    if "STABLE" in upper:
        return "stable"
    if any(tok in upper for tok in ("TRUNK", "RC", "BETA", "PREVIEW", "EDGE")):
        return "edge"
    raise ValueError(
        f"Could not detect channel (stable/edge) from '{filename}'. Pass --channel stable or --channel edge."
    )


def extract_version(filename: str, override: Optional[str] = None) -> str:
    if override:
        ver = override.strip().lstrip("vV")
        if not re.match(r"^\d+(?:\.\d+)+$", ver):
            raise ValueError(f"Invalid --version '{override}'. Expected dotted numeric form like 4.10.0 or 4.8.13.6.")
        return ver

    stem = re.sub(r"\.zip$", "", filename, flags=re.IGNORECASE)
    match = re.search(r"(\d+(?:\.\d+){1,3})", stem)
    if not match:
        raise ValueError(
            f"Could not extract dotted numeric version from '{filename}'. Pass --version X.Y.Z."
        )
    ver = match.group(1)

    # Map RC<N> suffix to 4th numeric segment when <= 3 segments so CompareVersions() orders RC1 < RC2
    parts = ver.split(".")
    if len(parts) <= 3:
        rc_match = re.search(r"(?i)\bRC\s*(\d+)\b", stem)
        if rc_match:
            ver = f"{ver}.{int(rc_match.group(1))}"
    return ver


def download_or_copy(source: str, dest_path: Path) -> None:
    if source.startswith(("http://", "https://")):
        print(f"[dlss-enabler] Downloading {source} ...")
        res = subprocess.run(
            ["curl", "-fSL", "--retry", "2", "-A", USER_AGENT, "-o", str(dest_path), source],
            text=True,
            capture_output=True,
        )
        if res.returncode != 0:
            raise RuntimeError(f"Download failed (curl exit {res.returncode}): {res.stderr.strip()}")
    else:
        src_path = Path(source).expanduser().resolve()
        if not src_path.is_file():
            raise FileNotFoundError(f"Local archive not found: {source}")
        shutil.copy2(src_path, dest_path)


def validate_and_inspect_zip(zip_path: Path) -> Tuple[str, List[Tuple[str, int]]]:
    size = zip_path.stat().st_size
    if size <= MIN_ZIP_SIZE_BYTES:
        raise ValueError(f"Archive too small ({size} bytes <= {MIN_ZIP_SIZE_BYTES}); likely an HTML error or broken link.")

    try:
        with zipfile.ZipFile(zip_path, "r") as zf:
            bad = zf.testzip()
            if bad is not None:
                raise ValueError(f"Corrupted ZIP member: {bad}")
            members: List[Tuple[str, int]] = []
            has_version_dll = False
            for info in zf.infolist():
                if info.is_dir():
                    continue
                members.append((info.filename, info.file_size))
                if os.path.basename(info.filename).lower() == "version.dll":
                    has_version_dll = True
    except zipfile.BadZipFile as exc:
        raise ValueError(f"Invalid ZIP archive: {exc}") from exc

    if not has_version_dll:
        raise ValueError("Validation failed: 'version.dll' not found inside archive.")

    sha256 = hashlib.sha256(zip_path.read_bytes()).hexdigest()
    members.sort(key=lambda item: item[0].lower())
    return sha256, members


def publish_release(
    repo: str,
    tag: str,
    title: str,
    asset_path: Path,
    notes: str,
    is_prerelease: bool,
    force: bool,
) -> None:
    exists = subprocess.run(
        ["gh", "release", "view", tag, "--repo", repo],
        text=True,
        capture_output=True,
    ).returncode == 0

    if exists:
        if not force:
            raise RuntimeError(f"Release tag '{tag}' already exists on {repo}. Pass --force to overwrite.")
        print(f"[dlss-enabler] Updating existing release '{tag}' on {repo}...")
        run_cmd(["gh", "release", "upload", tag, str(asset_path), "--clobber", "--repo", repo])
        run_cmd(["gh", "release", "edit", tag, "--repo", repo, "--title", title, "--notes", notes])
    else:
        print(f"[dlss-enabler] Creating release '{tag}' on {repo}...")
        cmd = [
            "gh", "release", "create", tag, str(asset_path),
            "--repo", repo,
            "--title", title,
            "--notes", notes,
        ]
        if is_prerelease:
            cmd.append("--prerelease")
        run_cmd(cmd)


def update_versions_manifest(
    repo: str,
    branch: str,
    channel: str,
    version: str,
    asset_url: str,
) -> Dict[str, object]:
    manifest_key = f"dlssenabler_{channel}"
    last_err = ""

    for attempt in range(1, 4):
        res = run_cmd(
            ["gh", "api", f"repos/{repo}/contents/versions.json?ref={branch}"],
            check=True,
        )
        file_obj = json.loads(res.stdout)
        sha = file_obj["sha"]
        raw_content = base64.b64decode(file_obj["content"]).decode("utf-8")
        manifest = json.loads(raw_content)

        manifest[manifest_key] = {
            "version": version,
            "url": asset_url,
        }

        updated_text = json.dumps(manifest, indent=2) + "\n"
        encoded = base64.b64encode(updated_text.encode("utf-8")).decode("ascii")
        payload = json.dumps({
            "message": f"chore: update {manifest_key} to {version} [skip ci]",
            "content": encoded,
            "sha": sha,
            "branch": branch,
        })

        put_res = subprocess.run(
            ["gh", "api", "-X", "PUT", f"repos/{repo}/contents/versions.json", "--input", "-"],
            input=payload,
            text=True,
            capture_output=True,
        )
        if put_res.returncode == 0:
            print(f"[dlss-enabler] Updated {branch}/versions.json ({manifest_key} = {version})")
            return manifest

        last_err = put_res.stderr.strip()
        if "409" in last_err or "does not match" in last_err:
            print(f"[dlss-enabler] Conflict updating versions.json (attempt {attempt}/3), retrying...")
            continue
        raise RuntimeError(f"Failed to update versions.json: {last_err}")

    raise RuntimeError(f"Failed to update versions.json after 3 attempts: {last_err}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Publish DLSS Enabler archive from Discord URL or local .zip to GitHub Releases and versions.json."
    )
    parser.add_argument("source", help="Discord CDN attachment URL or local .zip file path")
    parser.add_argument("--channel", choices=["auto", "stable", "edge"], default="auto", help="Target channel (default: auto)")
    parser.add_argument("--version", type=str, default=None, help="Explicit dotted numeric version override (e.g. 4.10.0)")
    parser.add_argument("--repo", default=DEFAULT_REPO, help=f"Target GitHub repository (default: {DEFAULT_REPO})")
    parser.add_argument("--branch", default=DEFAULT_BRANCH, help=f"Target manifest branch (default: {DEFAULT_BRANCH})")
    parser.add_argument("--dry-run", action="store_true", help="Download, validate, and print plan without publishing")
    parser.add_argument("--force", action="store_true", help="Overwrite existing release asset if tag already exists")
    args = parser.parse_args()

    orig_name = original_filename_from_source(args.source)
    channel = detect_channel(orig_name, args.channel)
    version = extract_version(orig_name, args.version)

    suffix = "STABLE" if channel == "stable" else "EDGE"
    tag = f"dlssenabler-{channel}-{version}"
    asset_name = f"DLSS-Enabler-{version}-{suffix}.zip"
    asset_url = f"https://github.com/{args.repo}/releases/download/{tag}/{asset_name}"
    title = f"DLSS Enabler {version} ({suffix})"

    with tempfile.TemporaryDirectory(prefix="dlss_enabler_pub_") as tmpdir:
        tmp_path = Path(tmpdir)
        downloaded_zip = tmp_path / "downloaded.zip"
        download_or_copy(args.source, downloaded_zip)
        sha256, members = validate_and_inspect_zip(downloaded_zip)

        print(f"[dlss-enabler] Original filename : {orig_name}")
        print(f"[dlss-enabler] Channel           : {channel}")
        print(f"[dlss-enabler] Normalized version: {version}")
        print(f"[dlss-enabler] Release tag       : {tag}")
        print(f"[dlss-enabler] Asset name        : {asset_name}")
        print(f"[dlss-enabler] SHA256            : {sha256}")
        print(f"[dlss-enabler] Archive contents ({len(members)} files):")
        for name, fsize in members:
            print(f"  - {name} ({fsize} bytes)")

        if args.dry_run:
            print("[dlss-enabler] --dry-run enabled: skipping GitHub Release upload and versions.json update.")
            print(json.dumps({
                f"dlssenabler_{channel}": {
                    "version": version,
                    "url": asset_url,
                }
            }, indent=2))
            return 0

        staged_asset = tmp_path / asset_name
        shutil.copy2(downloaded_zip, staged_asset)

        file_lines = "\n".join(f"- `{name}` ({fsize} bytes)" for name, fsize in members)
        notes = (
            f"DLSS Enabler `{version}` (`{suffix}`)\n\n"
            f"- **Original filename**: `{orig_name}`\n"
            f"- **SHA256**: `{sha256}`\n\n"
            f"### Archive Contents\n{file_lines}\n"
        )

        publish_release(
            repo=args.repo,
            tag=tag,
            title=title,
            asset_path=staged_asset,
            notes=notes,
            is_prerelease=(channel == "edge"),
            force=args.force,
        )
        manifest = update_versions_manifest(
            repo=args.repo,
            branch=args.branch,
            channel=channel,
            version=version,
            asset_url=asset_url,
        )
        print("[dlss-enabler] Current versions.json:")
        print(json.dumps(manifest, indent=2))

    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print(f"[dlss-enabler] ERROR: {exc}", file=sys.stderr)
        sys.exit(1)
