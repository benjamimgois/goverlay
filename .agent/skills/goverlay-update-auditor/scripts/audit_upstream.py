#!/usr/bin/env python3
"""
Goverlay Upstream Update Auditor
================================
Monitors upstream GitHub repositories for tools integrated with Goverlay.
Detects new releases, analyzes release notes for breaking changes and deprecations,
and compares upstream configuration options with Goverlay's Pascal source code.
"""

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Dict, List, Optional, Set, Any, Tuple

ROOT_DIR = Path(__file__).resolve().parents[4]  # /mnt/NVME/Software/goverlay
SKILL_DIR = Path(__file__).resolve().parent.parent
CATALOG_FILE = SKILL_DIR / "references" / "repositories.json"


def run_command(cmd: List[str], timeout: int = 30) -> Tuple[int, str, str]:
    """Execute a system command and return (returncode, stdout, stderr)."""
    try:
        proc = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=timeout,
        )
        return proc.returncode, proc.stdout.strip(), proc.stderr.strip()
    except Exception as e:
        return 1, "", str(e)


def fetch_github_api(endpoint: str) -> Optional[Any]:
    """Fetch JSON from GitHub API using gh CLI with curl fallback."""
    # Try gh first
    rc, stdout, _ = run_command(["gh", "api", endpoint])
    if rc == 0 and stdout:
        try:
            return json.loads(stdout)
        except json.JSONDecodeError:
            pass

    # Fallback to curl
    url = f"https://api.github.com/{endpoint.lstrip('/')}"
    rc, stdout, _ = run_command([
        "curl", "-sSL",
        "-H", "Accept: application/vnd.github.v3+json",
        "-H", "User-Agent: Goverlay-Update-Auditor",
        url
    ])
    if rc == 0 and stdout:
        try:
            return json.loads(stdout)
        except json.JSONDecodeError:
            pass
    return None


def fetch_raw_file(repo: str, branch: str, filepath: str) -> Optional[str]:
    """Fetch raw file content from a GitHub repository."""
    url = f"https://raw.githubusercontent.com/{repo}/{branch}/{filepath.lstrip('/')}"
    rc, stdout, _ = run_command([
        "curl", "-sSL",
        "-H", "User-Agent: Goverlay-Update-Auditor",
        url
    ])
    return stdout if rc == 0 and stdout else None


def get_latest_release_or_tag(repo: str) -> Dict[str, Any]:
    """Fetch the latest release information or latest tag if no release exists."""
    release_data = fetch_github_api(f"repos/{repo}/releases/latest")
    if isinstance(release_data, dict) and "tag_name" in release_data:
        return {
            "type": "release",
            "tag": release_data.get("tag_name"),
            "name": release_data.get("name") or release_data.get("tag_name"),
            "published_at": release_data.get("published_at"),
            "html_url": release_data.get("html_url"),
            "body": release_data.get("body", "")
        }

    # If no latest release, try tags
    tags_data = fetch_github_api(f"repos/{repo}/tags?per_page=1")
    if isinstance(tags_data, list) and len(tags_data) > 0:
        tag_info = tags_data[0]
        return {
            "type": "tag",
            "tag": tag_info.get("name"),
            "name": tag_info.get("name"),
            "published_at": None,
            "html_url": f"https://github.com/{repo}/releases/tag/{tag_info.get('name')}",
            "body": ""
        }

    return {
        "type": "unknown",
        "tag": "unknown",
        "name": "unknown",
        "published_at": None,
        "html_url": f"https://github.com/{repo}",
        "body": ""
    }


def get_recent_releases(repo: str, limit: int = 5) -> List[Dict[str, Any]]:
    """Fetch the most recent releases for a repository, falling back to latest release/tag."""
    releases_data = fetch_github_api(f"repos/{repo}/releases?per_page={max(1, limit)}")
    if isinstance(releases_data, list) and len(releases_data) > 0:
        results: List[Dict[str, Any]] = []
        for rel in releases_data:
            if not isinstance(rel, dict) or "tag_name" not in rel:
                continue
            results.append({
                "type": "release",
                "tag": rel.get("tag_name"),
                "name": rel.get("name") or rel.get("tag_name"),
                "published_at": rel.get("published_at"),
                "html_url": rel.get("html_url"),
                "body": rel.get("body") or ""
            })
        if results:
            return results
    return [get_latest_release_or_tag(repo)]


def parse_sample_config_keys(content: str, config_type: str = "generic") -> Dict[str, str]:
    """Extract configuration keys and descriptions from sample config file content."""
    keys: Dict[str, str] = {}
    lines = content.splitlines()
    doc_buffer: List[str] = []

    for line in lines:
        stripped = line.strip()
        if not stripped:
            doc_buffer = []
            continue

        if stripped.startswith("#") or stripped.startswith(";"):
            # Clean comments
            clean_comment = re.sub(r"^[#;]+\s*", "", stripped)
            # Check if this comment is actually a commented out key assignment (e.g. # fps_limit=0)
            m = re.match(r"^([a-zA-Z0-9_.-]+)\s*(=|\s|$)(.*)", clean_comment)
            if m and "=" in stripped:
                k = m.group(1).strip()
                if len(k) > 1 and not k.lower() in ("warning", "note", "example", "todo", "see", "default"):
                    desc = " ".join(doc_buffer[-2:]) if doc_buffer else "Sample config option"
                    keys[k] = desc
                    continue
            doc_buffer.append(clean_comment)
        else:
            # Uncommented key line (e.g. key = value)
            m = re.match(r"^([a-zA-Z0-9_.-]+)\s*=", stripped)
            if m:
                k = m.group(1).strip()
                desc = " ".join(doc_buffer[-2:]) if doc_buffer else "Config option"
                keys[k] = desc
                doc_buffer = []
    return keys


def extract_goverlay_keys(goverlay_files: List[str]) -> Set[str]:
    """Extract known keys and identifiers from Goverlay Pascal files."""
    known_keys: Set[str] = set()
    for rel_path in goverlay_files:
        full_path = ROOT_DIR / rel_path
        if not full_path.exists():
            continue
        try:
            content = full_path.read_text(encoding="utf-8", errors="ignore")
            # Look for string constants (e.g. 'something', 'something=1', or 'something=val')
            matches = re.findall(r"'([a-zA-Z0-9_.-]+(?:=[^']*)?)'", content)
            for m in matches:
                cleaned = m.strip().lower()
                known_keys.add(cleaned)
                if "=" in cleaned:
                    known_keys.add(cleaned.split("=", 1)[0].strip())
        except Exception:
            pass
    return known_keys


ENV_VAR_BLOCKS = ("PROTON_*", "WINE_*", "DXVK_*", "VKD3D_*", "Other")
IGNORED_ENV_PREFIXES = (
    "VK_", "GL_", "EGL_", "GLX_", "D3D_", "DXGI_", "WIN32_",
    "STATUS_", "ERROR_", "ERR_", "FIXME_", "WARN_", "TRACE_",
    "CMAKE_", "MESON_", "GITHUB_", "CI_",
)
ENV_VAR_PATTERN = re.compile(r"\b([A-Z][A-Z0-9]*_[A-Z0-9_]+)(?:=([^\s`\"',;)]+))?\b")
URL_PATTERN = re.compile(r"https?://\S+")


def classify_env_var(var_name: str) -> str:
    """Classify an environment variable into a display block by prefix."""
    upper = var_name.upper()
    if upper.startswith("PROTON_"):
        return "PROTON_*"
    if upper.startswith("WINE_") or upper.startswith("WINEDLL"):
        return "WINE_*"
    if upper.startswith("DXVK_"):
        return "DXVK_*"
    if upper.startswith("VKD3D_"):
        return "VKD3D_*"
    return "Other"


def extract_env_vars_from_releases(releases: List[Dict[str, Any]]) -> List[Dict[str, str]]:
    """Extract environment variables and line context from a list of releases (newest first)."""
    seen_base: Set[str] = set()
    extracted: List[Dict[str, str]] = []

    for rel in releases:
        body = rel.get("body") or ""
        tag = rel.get("tag") or "unknown"
        for raw_line in body.splitlines():
            line = raw_line.strip()
            if not line:
                continue
            # Strip URLs before matching so path/query tokens are not mistaken for env vars
            searchable = URL_PATTERN.sub(" ", line)
            for match in ENV_VAR_PATTERN.finditer(searchable):
                base_var = match.group(1)
                val = match.group(2)
                if base_var.startswith(IGNORED_ENV_PREFIXES):
                    continue
                if base_var in seen_base:
                    continue
                seen_base.add(base_var)

                display_key = f"{base_var}={val}" if val else base_var
                context = re.sub(r"^[-*•]\s*", "", line)
                context = re.sub(r"\s+", " ", context).strip()
                if len(context) > 180:
                    context = context[:177] + "..."

                extracted.append({
                    "key": display_key,
                    "base_key": base_var,
                    "category": classify_env_var(base_var),
                    "release_tag": tag,
                    "desc": context,
                })
    return extracted


def analyze_release_body(body: str) -> List[str]:
    """Detect potential breaking changes, deprecations, or major feature additions in release body."""
    flags: List[str] = []
    if not body:
        return flags

    patterns = [
        (r"(?i)\b(break|breaking change|incompatible)\b", "⚠️ Breaking change announced"),
        (r"(?i)\b(deprecat(ed|ion))\b", "⚠️ Deprecation notice"),
        (r"(?i)\b(renamed?|syntax changed?)\b", "⚠️ Option/syntax rename"),
        (r"(?i)\b(removed? option|deleted)\b", "⚠️ Option removed"),
        (r"(?i)\b(new option|added support|new feature)\b", "✨ New feature/option introduced"),
        (r"(?i)\b(wayland|hdr|vulkan|dxgi|present mode)\b", "🔧 Core graphics/windowing change"),
    ]

    for regex, desc in patterns:
        if re.search(regex, body):
            flags.append(desc)
    return list(dict.fromkeys(flags))


def parse_version_tuple(version: str) -> Tuple[int, ...]:
    """Parse a dotted numeric version string (stripping leading 'v') into a comparable tuple."""
    if not version:
        return ()
    cleaned = version.strip().lstrip("vV")
    m = re.match(r"^(\d+(?:\.\d+)*)", cleaned)
    if not m:
        return ()
    return tuple(int(part) for part in m.group(1).split("."))


def read_goverlay_constant(const_name: str, rel_path: str = "constants.pas") -> Optional[str]:
    """Read a Pascal string constant from a Goverlay source file."""
    target = ROOT_DIR / rel_path
    if not target.exists():
        return None
    try:
        content = target.read_text(encoding="utf-8", errors="ignore")
    except Exception:
        return None
    m = re.search(rf"\b{re.escape(const_name)}\s*=\s*'([^']+)'", content)
    return m.group(1) if m else None


def parse_reshade_me_html(html: str) -> Tuple[Optional[str], Optional[str], List[str]]:
    """Mirror Goverlay's ParseReShadeMeHtml logic and collect all ReShade_Setup_ links."""
    prefix = "ReShade_Setup_"
    suffix = "_Addon.exe"
    all_setup_links = list(dict.fromkeys(re.findall(r"ReShade_Setup_[^\s\"'<>]+", html or "")))

    if not html:
        return None, None, all_setup_links

    pos = html.find(prefix)
    while pos != -1:
        p_start = pos + len(prefix)
        p_end = p_start
        while p_end < len(html) and html[p_end] in "0123456789.":
            p_end += 1
        if (
            p_end > p_start
            and html[p_start].isdigit()
            and html[p_end:p_end + len(suffix)].lower() == suffix.lower()
        ):
            ver = html[p_start:p_end]
            return ver, f"https://reshade.me/downloads/ReShade_Setup_{ver}{suffix}", all_setup_links
        pos = html.find(prefix, p_start)

    return None, None, all_setup_links


def fetch_url_with_status(url: str, timeout: int = 15) -> Tuple[int, str, str]:
    """Fetch a URL via curl and return (http_status, body, stderr)."""
    rc, stdout, stderr = run_command(
        [
            "curl", "-sSL",
            "--max-time", str(timeout),
            "-H", "User-Agent: Goverlay-Update-Auditor",
            "-w", "\n%{http_code}",
            url,
        ],
        timeout=timeout + 5,
    )
    if rc != 0 and not stdout:
        return 0, "", stderr
    lines = stdout.rsplit("\n", 1)
    if len(lines) == 2 and lines[1].strip().isdigit():
        return int(lines[1].strip()), lines[0], stderr
    if stdout.strip().isdigit():
        return int(stdout.strip()), "", stderr
    return 0, stdout, stderr


def find_7z_executable() -> Optional[str]:
    """Find 7z/7za/7zr using the same lookup order as ExtractArchive7z in optiscaler_update.pas."""
    return shutil.which("7z") or shutil.which("7za") or shutil.which("7zr")


def inspect_reshade_installer(
    url: str, required_files: List[str], optional_files: List[str]
) -> Dict[str, Any]:
    """Download and 7z-extract the ReShade Add-on installer to verify Goverlay install compatibility."""
    result: Dict[str, Any] = {
        "skipped": False,
        "url": url,
        "http_status": 0,
        "size_bytes": 0,
        "is_pe_executable": False,
        "seven_zip_bin": None,
        "extraction_ok": None,
        "root_files": [],
        "nested_files": [],
        "missing_required": [],
        "missing_optional": [],
        "blockers": [],
        "warnings": [],
    }

    with tempfile.TemporaryDirectory(prefix="goverlay_reshade_audit_") as tmpdir:
        tmp_path = Path(tmpdir)
        exe_path = tmp_path / "ReShade_Setup_Addon.exe"
        extract_dir = tmp_path / "extracted"
        extract_dir.mkdir(parents=True, exist_ok=True)

        rc, stdout, stderr = run_command(
            [
                "curl", "-sSL",
                "--max-time", "45",
                "-H", "User-Agent: Goverlay-Update-Auditor",
                "-w", "%{http_code}",
                "-o", str(exe_path),
                url,
            ],
            timeout=55,
        )
        http_status = int(stdout.strip()) if stdout.strip().isdigit() else 0
        result["http_status"] = http_status

        if rc != 0 or http_status != 200 or not exe_path.exists():
            detail = stderr or f"curl rc={rc}"
            result["blockers"].append(
                f"Failed to download ReShade Add-on installer from {url} (HTTP {http_status}; {detail})"
            )
            return result

        size_bytes = exe_path.stat().st_size
        result["size_bytes"] = size_bytes
        with exe_path.open("rb") as fh:
            magic = fh.read(2)
        is_pe = magic == b"MZ"
        result["is_pe_executable"] = is_pe

        if size_bytes < 100_000 or not is_pe:
            result["blockers"].append(
                f"Downloaded ReShade installer is invalid (size={size_bytes} bytes, MZ_header={is_pe})"
            )
            return result

        seven_zip = find_7z_executable()
        result["seven_zip_bin"] = seven_zip
        if not seven_zip:
            result["warnings"].append(
                "No 7z/7za/7zr binary found on PATH; skipped local installer extraction check"
            )
            return result

        ext_rc, ext_out, ext_err = run_command(
            [seven_zip, "x", "-y", f"-o{extract_dir}", str(exe_path)],
            timeout=60,
        )
        result["extraction_ok"] = ext_rc == 0
        if ext_rc != 0:
            err_msg = (ext_err or ext_out or f"exit {ext_rc}").splitlines()[-1]
            result["blockers"].append(
                f"7z extraction of ReShade installer failed ({err_msg}) — ExtractArchive7z in optiscaler_update.pas would fail"
            )
            return result

        root_files: List[str] = []
        nested_files: List[str] = []
        for item in sorted(extract_dir.rglob("*")):
            if item.is_file():
                rel = item.relative_to(extract_dir).as_posix()
                if "/" not in rel:
                    root_files.append(rel)
                else:
                    nested_files.append(rel)

        result["root_files"] = root_files
        result["nested_files"] = nested_files

        root_set = set(root_files)
        root_lower = {f.lower(): f for f in root_files}
        nested_lower = {Path(f).name.lower(): f for f in nested_files}

        missing_req: List[str] = []
        for req_name in required_files:
            if req_name in root_set:
                continue
            missing_req.append(req_name)
            if req_name.lower() in root_lower:
                result["blockers"].append(
                    f"Required file '{req_name}' changed casing to '{root_lower[req_name.lower()]}' at extraction root (Linux FileExists check is case-sensitive)"
                )
            elif req_name.lower() in nested_lower:
                result["blockers"].append(
                    f"Required file '{req_name}' moved into subdirectory '{nested_lower[req_name.lower()]}' (CheckAndInstallReShade expects flat extraction root)"
                )
            else:
                result["blockers"].append(
                    f"Required file '{req_name}' missing from extracted ReShade installer payload"
                )
        result["missing_required"] = missing_req

        missing_opt: List[str] = []
        for opt_name in optional_files:
            if opt_name not in root_set:
                missing_opt.append(opt_name)
                result["warnings"].append(
                    f"Optional Vulkan manifest '{opt_name}' not found at extraction root"
                )
        result["missing_optional"] = missing_opt

    return result


def check_reshade_shaders_source(
    shaders_repo: str, branch: str, expected_headers: List[str]
) -> Dict[str, Any]:
    """Verify crosire/reshade-shaders slim tarball and core headers required by Goverlay."""
    tarball_url = f"https://github.com/{shaders_repo}/archive/refs/heads/{branch}.tar.gz"
    rc, stdout, stderr = run_command(
        [
            "curl", "-sSLI",
            "--max-time", "15",
            "-H", "User-Agent: Goverlay-Update-Auditor",
            "-o", "/dev/null",
            "-w", "%{http_code}",
            tarball_url,
        ],
        timeout=20,
    )
    tarball_status = int(stdout.strip()) if stdout.strip().isdigit() else 0
    blockers: List[str] = []
    if rc != 0 or tarball_status != 200:
        detail = stderr or f"curl rc={rc}"
        blockers.append(
            f"ReShade shaders archive {tarball_url} returned HTTP {tarball_status} ({detail})"
        )

    headers_status: Dict[str, int] = {}
    for header in expected_headers:
        raw_url = f"https://raw.githubusercontent.com/{shaders_repo}/{branch}/{header.lstrip('/')}"
        h_rc, h_out, _ = run_command(
            [
                "curl", "-sSLI",
                "--max-time", "15",
                "-H", "User-Agent: Goverlay-Update-Auditor",
                "-o", "/dev/null",
                "-w", "%{http_code}",
                raw_url,
            ],
            timeout=20,
        )
        h_status = int(h_out.strip()) if h_out.strip().isdigit() else 0
        headers_status[header] = h_status
        if h_rc != 0 or h_status != 200:
            blockers.append(
                f"Core shader header '{header}' missing on {shaders_repo}@{branch} (HTTP {h_status}) — AreReShadeCoreHeadersPresent will fail"
            )

    return {
        "repo": shaders_repo,
        "branch": branch,
        "tarball_url": tarball_url,
        "tarball_http_status": tarball_status,
        "headers_status": headers_status,
        "blockers": blockers,
    }


def scan_reshade_recent_commits(repo: str, limit: int = 15) -> List[Dict[str, str]]:
    """Scan recent commits on crosire/reshade for installer, Vulkan layer, or path changes."""
    commits_data = fetch_github_api(f"repos/{repo}/commits?per_page={limit}")
    if not isinstance(commits_data, list):
        return []
    keyword_re = re.compile(
        r"(?i)\b(setup|installer|reshade64|reshade32|reshade\.ini|effectsearchpaths|"
        r"texturesearchpaths|vulkan|layer|addon|add-on|breaking|deprecat|remove|rename)\b"
    )
    matches: List[Dict[str, str]] = []
    for entry in commits_data:
        if not isinstance(entry, dict):
            continue
        sha = entry.get("sha", "")
        commit_obj = entry.get("commit") or {}
        message = commit_obj.get("message") or ""
        first_line = message.splitlines()[0].strip() if message else ""
        date = ((commit_obj.get("author") or {}).get("date") or "")[:10]
        if keyword_re.search(message):
            matches.append({
                "sha": sha[:8],
                "date": date,
                "message": first_line,
            })
    return matches


def audit_tool(
    tool: Dict[str, Any],
    check_keys: bool = True,
    releases_limit: int = 5,
    skip_download: bool = False,
) -> Dict[str, Any]:
    """Audit a single tool."""
    tool_id = tool["id"]
    repo = tool["repo"]
    name = tool["name"]
    audit_mode = tool.get("audit_mode", "sample_config")
    upstream_sample = tool.get("upstream_sample_config")
    goverlay_files = tool.get("goverlay_files", [])

    missing_keys: List[Dict[str, str]] = []
    missing_env_vars: List[Dict[str, str]] = []
    scanned_releases: List[str] = []
    manifest_versions: Optional[Dict[str, Dict[str, str]]] = None
    reshade_audit: Optional[Dict[str, Any]] = None
    all_blockers: List[str] = []

    if audit_mode == "discord_manifest":
        manifest_url = tool.get(
            "manifest_url",
            f"https://raw.githubusercontent.com/{repo}/nightly-action/versions.json",
        )
        manifest_data: Dict[str, Any] = {}
        try:
            req = urllib.request.Request(
                manifest_url,
                headers={"User-Agent": "goverlay-update-auditor"},
            )
            with urllib.request.urlopen(req, timeout=15) as resp:
                manifest_data = json.loads(resp.read().decode("utf-8"))
        except Exception:
            manifest_data = {}

        de_stable = manifest_data.get("dlssenabler_stable", {}) if isinstance(manifest_data, dict) else {}
        de_edge = manifest_data.get("dlssenabler_edge", {}) if isinstance(manifest_data, dict) else {}
        stable_ver = de_stable.get("version") or "none"
        edge_ver = de_edge.get("version") or "none"

        manifest_versions = {
            "stable": {"version": stable_ver, "url": de_stable.get("url", "")},
            "edge": {"version": edge_ver, "url": de_edge.get("url", "")},
        }
        rel_info = {
            "tag": f"stable:{stable_ver} / edge:{edge_ver}",
            "type": "discord_manifest",
            "html_url": f"https://github.com/{repo}/releases",
            "published_at": "",
            "body": "",
        }
        flags = [
            "💬 Distributed via Discord forum — ask user for new attachment link(s) to publish via scripts/publish_dlss_enabler.py"
        ]
    elif audit_mode == "release_notes_env":
        releases = get_recent_releases(repo, limit=releases_limit)
        rel_info = releases[0]
        scanned_releases = [r.get("tag", "unknown") for r in releases]
        flags: List[str] = []
        for r in releases:
            flags.extend(analyze_release_body(r.get("body", "")))
        flags = list(dict.fromkeys(flags))

        if check_keys:
            goverlay_keys = extract_goverlay_keys(goverlay_files)
            ignored_vars = {v.upper() for v in tool.get("ignored_env_vars", [])}
            ignored_substrings = tuple(s.upper() for s in tool.get("ignored_env_substrings", []))
            for item in extract_env_vars_from_releases(releases):
                upper_key = item["base_key"].upper()
                if upper_key in ignored_vars or any(sub in upper_key for sub in ignored_substrings):
                    continue
                if item["base_key"].lower() not in goverlay_keys:
                    missing_env_vars.append(item)
                    missing_keys.append(item)
    elif audit_mode == "reshade_installer":
        fallback_ver = read_goverlay_constant("FALLBACK_RESHADE_VERSION", "constants.pas") or "unknown"
        github_info = get_latest_release_or_tag(repo)
        github_tag = github_info.get("tag") or "unknown"
        github_ver = github_tag.lstrip("vV") if github_tag != "unknown" else None

        homepage_url = tool.get("homepage_url", "https://reshade.me")
        hp_status, hp_html, hp_err = fetch_url_with_status(homepage_url)
        homepage_ver: Optional[str] = None
        homepage_exe_url: Optional[str] = None
        setup_links: List[str] = []
        flags = []

        if hp_status != 200 or not hp_html:
            msg = f"Failed to fetch {homepage_url} homepage (HTTP {hp_status}; {hp_err or 'empty response'})"
            all_blockers.append(msg)
            flags.append(f"🚨 BLOCKING: {msg}")
        else:
            homepage_ver, homepage_exe_url, setup_links = parse_reshade_me_html(hp_html)
            if homepage_ver is None:
                msg = (
                    "ParseReShadeMeHtml failed to extract an _Addon.exe version from reshade.me "
                    "(HTML layout or filename convention changed)"
                )
                all_blockers.append(msg)
                flags.append(f"🚨 BLOCKING: {msg}")

        hp_tuple = parse_version_tuple(homepage_ver or "")
        gh_tuple = parse_version_tuple(github_ver or "")
        fb_tuple = parse_version_tuple(fallback_ver)

        if hp_tuple and gh_tuple:
            effective_ver = homepage_ver if hp_tuple >= gh_tuple else github_ver
        else:
            effective_ver = homepage_ver or github_ver

        eff_tuple = parse_version_tuple(effective_ver or "")
        rel_info = {
            "type": "reshade_installer",
            "tag": effective_ver or "unknown",
            "name": effective_ver or "unknown",
            "published_at": None,
            "html_url": homepage_url,
            "body": "",
        }

        if hp_tuple and gh_tuple and hp_tuple > gh_tuple:
            flags.append(
                f"ℹ️ reshade.me ({homepage_ver}) is ahead of GitHub tags ({github_ver}) — "
                f"Goverlay queries reshade.me first, so users receive {homepage_ver} directly"
            )
        if eff_tuple and fb_tuple and eff_tuple > fb_tuple:
            flags.append(
                f"🆕 New ReShade version available: {effective_ver} "
                f"(Goverlay FALLBACK_RESHADE_VERSION is {fallback_ver} in constants.pas)"
            )

        installer_url = homepage_exe_url or (
            f"https://reshade.me/downloads/ReShade_Setup_{effective_ver}_Addon.exe"
            if effective_ver
            else ""
        )
        if installer_url and not skip_download:
            installer_report = inspect_reshade_installer(
                installer_url,
                tool.get("expected_installer_files", ["ReShade64.dll", "ReShade32.dll"]),
                tool.get("optional_installer_files", ["ReShade64.json", "ReShade32.json"]),
            )
            for b in installer_report.get("blockers", []):
                all_blockers.append(b)
                flags.append(f"🚨 BLOCKING: {b}")
            for w in installer_report.get("warnings", []):
                flags.append(f"⚠️ {w}")
        else:
            installer_report = {
                "skipped": True,
                "url": installer_url,
                "blockers": [],
                "warnings": [],
            }
            if skip_download:
                flags.append("ℹ️ Installer download/7z check skipped (--skip-download)")

        shaders_report = check_reshade_shaders_source(
            tool.get("shaders_repo", "crosire/reshade-shaders"),
            tool.get("shaders_branch", "slim"),
            tool.get("expected_shader_headers", ["Shaders/ReShade.fxh", "Shaders/ReShadeUI.fxh"]),
        )
        for b in shaders_report.get("blockers", []):
            all_blockers.append(b)
            flags.append(f"🚨 BLOCKING: {b}")

        relevant_commits = scan_reshade_recent_commits(repo)
        reshade_audit = {
            "fallback_version": fallback_ver,
            "github_tag": github_tag,
            "github_version": github_ver,
            "homepage_url": homepage_url,
            "homepage_http_status": hp_status,
            "homepage_version": homepage_ver,
            "homepage_setup_links": setup_links,
            "effective_version": effective_ver,
            "installer_check": installer_report,
            "shaders_check": shaders_report,
            "relevant_commits": relevant_commits,
            "blockers": all_blockers,
        }
    elif audit_mode == "gitlab_releases":
        encoded_repo = urllib.parse.quote(repo, safe="")
        api_url = f"https://gitlab.com/api/v4/projects/{encoded_repo}/releases?per_page=1"
        gl_status, gl_body, _ = fetch_url_with_status(api_url)
        flags = []
        rel_info = {
            "type": "gitlab_release",
            "tag": "unknown",
            "name": "unknown",
            "published_at": None,
            "html_url": tool.get("repo_url") or f"https://gitlab.com/{repo}",
            "body": "",
        }
        if gl_status == 200 and gl_body:
            try:
                gl_data = json.loads(gl_body)
                if isinstance(gl_data, list) and gl_data:
                    entry = gl_data[0]
                    tag_name = entry.get("tag_name") or "unknown"
                    desc = entry.get("description") or ""
                    links_obj = entry.get("_links") or {}
                    html_url = links_obj.get("self") or f"https://gitlab.com/{repo}/-/releases/{tag_name}"
                    rel_info = {
                        "type": "gitlab_release",
                        "tag": tag_name,
                        "name": entry.get("name") or tag_name,
                        "published_at": entry.get("released_at"),
                        "html_url": html_url,
                        "body": desc,
                    }
                    flags = analyze_release_body(desc)
            except json.JSONDecodeError:
                pass
    elif audit_mode == "builds_index":
        builds_url = tool.get("builds_url", "")
        tarball_regex = tool.get("tarball_regex", "")
        flags = []
        remote_ver = "unknown"
        if builds_url and tarball_regex:
            idx_status, idx_body, _ = fetch_url_with_status(builds_url)
            if idx_status == 200 and idx_body:
                matches = re.findall(tarball_regex, idx_body)
                if matches:
                    best_ver = max(set(matches), key=parse_version_tuple)
                    remote_ver = best_ver
        rel_info = {
            "type": "builds_index",
            "tag": remote_ver,
            "name": remote_ver,
            "published_at": None,
            "html_url": builds_url or tool.get("repo_url") or "",
            "body": "",
        }
    else:
        rel_info = get_latest_release_or_tag(repo)
        flags = analyze_release_body(rel_info.get("body", ""))

        if check_keys and upstream_sample:
            # Determine branch (try master, then main)
            sample_content = fetch_raw_file(repo, "master", upstream_sample)
            if not sample_content:
                sample_content = fetch_raw_file(repo, "main", upstream_sample)

            if sample_content:
                upstream_keys = parse_sample_config_keys(sample_content)
                goverlay_keys = extract_goverlay_keys(goverlay_files)

                for key, desc in upstream_keys.items():
                    if key.lower() not in goverlay_keys:
                        # Ignore common trivial/informational keys
                        if key.lower() in ("help", "version", "true", "false", "output_file"):
                            continue
                        missing_keys.append({"key": key, "desc": desc})

    status = "UP_TO_DATE"
    if audit_mode == "discord_manifest":
        status = "MANUAL_DISCORD_CHECK_REQUIRED"
    elif audit_mode == "gitlab_releases":
        fallback_const = tool.get("fallback_constant")
        local_ver = read_goverlay_constant(fallback_const, "constants.pas") if fallback_const else None
        remote_tag = (rel_info.get("tag") or "").lstrip("vV")
        if any("BLOCKING" in f or "Breaking" in f or "Deprecation" in f or "rename" in f for f in flags):
            status = "ATTENTION_REQUIRED"
        elif local_ver and remote_tag and remote_tag != "unknown":
            local_clean = local_ver.lstrip("vV")
            remote_tuple = parse_version_tuple(remote_tag)
            local_tuple = parse_version_tuple(local_clean)
            if remote_tuple > local_tuple or (remote_tuple == local_tuple and remote_tag != local_clean):
                status = "UPSTREAM_RELEASE_FOUND"
            else:
                status = "UP_TO_DATE"
        elif rel_info.get("type") == "gitlab_release" and remote_tag != "unknown":
            status = "UPSTREAM_RELEASE_FOUND"
    elif audit_mode == "builds_index":
        fallback_const = tool.get("fallback_constant")
        tarball_regex = tool.get("tarball_regex", "")
        local_raw = read_goverlay_constant(fallback_const, "constants.pas") if fallback_const else None
        local_ver = None
        if local_raw and tarball_regex:
            lm = re.search(tarball_regex, local_raw)
            if lm:
                local_ver = lm.group(1)
        remote_ver = rel_info.get("tag") or "unknown"
        if local_ver and remote_ver != "unknown":
            if parse_version_tuple(remote_ver) > parse_version_tuple(local_ver):
                status = "UPSTREAM_RELEASE_FOUND"
            else:
                status = "UP_TO_DATE"
        elif remote_ver != "unknown":
            status = "UPSTREAM_RELEASE_FOUND"
    elif audit_mode == "reshade_installer":
        if all_blockers:
            status = "ATTENTION_REQUIRED"
        elif reshade_audit and parse_version_tuple(reshade_audit.get("effective_version") or "") > parse_version_tuple(reshade_audit.get("fallback_version") or ""):
            status = "UPSTREAM_RELEASE_FOUND"
        else:
            status = "UP_TO_DATE"
    elif any("BLOCKING" in f or "Breaking" in f or "Deprecation" in f or "rename" in f for f in flags):
        status = "ATTENTION_REQUIRED"
    elif missing_keys:
        status = "NEW_OPTIONS_AVAILABLE"
    elif rel_info.get("type") == "release":
        status = "UPSTREAM_RELEASE_FOUND"

    result: Dict[str, Any] = {
        "id": tool_id,
        "name": name,
        "repo": repo,
        "repo_url": tool.get("repo_url") or (
            f"https://gitlab.com/{repo}" if audit_mode == "gitlab_releases" else f"https://github.com/{repo}"
        ),
        "audit_mode": audit_mode,
        "release": rel_info,
        "analysis_flags": flags,
        "missing_keys": missing_keys,
        "status": status,
        "goverlay_files": goverlay_files
    }
    if manifest_versions is not None:
        result["manifest_versions"] = manifest_versions
    if reshade_audit is not None:
        result["reshade_audit"] = reshade_audit
    if audit_mode == "release_notes_env":
        result["scanned_releases"] = scanned_releases
        result["missing_env_vars"] = missing_env_vars
    return result


def main():
    parser = argparse.ArgumentParser(description="Goverlay Upstream Update Auditor")
    parser.add_argument("--tool", "-t", type=str, help="Specific tool ID to audit (e.g. mangohud, optiscaler)")
    parser.add_argument("--all", "-a", action="store_true", help="Audit all integrated tools")
    parser.add_argument("--format", "-f", choices=["markdown", "json", "compact"], default="markdown", help="Output format")
    parser.add_argument("--releases", "-r", type=int, default=5, help="Number of recent releases to scan for release_notes_env tools (default: 5)")
    parser.add_argument("--check-keys", action="store_true", default=True, help="Compare configuration keys with upstream")
    parser.add_argument("--skip-download", action="store_true", help="Skip downloading and 7z-extracting the ReShade installer")
    parser.add_argument("--output", "-o", type=str, help="Write output to specified file")
    args = parser.parse_args()

    if not CATALOG_FILE.exists():
        print(f"Error: Catalog file not found at {CATALOG_FILE}", file=sys.stderr)
        sys.exit(1)

    catalog = json.loads(CATALOG_FILE.read_text(encoding="utf-8"))
    tools_to_check = catalog.get("tools", [])

    if args.tool:
        tools_to_check = [t for t in tools_to_check if t["id"].lower() == args.tool.lower()]
        if not tools_to_check:
            print(f"Error: Tool '{args.tool}' not found in catalog.", file=sys.stderr)
            sys.exit(1)
    elif not args.all:
        # Default to all if neither specified
        args.all = True

    results = []
    for tool in tools_to_check:
        res = audit_tool(
            tool,
            check_keys=args.check_keys,
            releases_limit=args.releases,
            skip_download=args.skip_download,
        )
        results.append(res)

    output_str = ""
    if args.format == "json":
        output_str = json.dumps(results, indent=2)
    elif args.format == "markdown":
        output_str = render_markdown(results)
    else:
        output_str = render_compact(results)

    if args.output:
        Path(args.output).write_text(output_str, encoding="utf-8")
        print(f"Report written to {args.output}")
    else:
        print(output_str)


def render_compact(results: List[Dict[str, Any]]) -> str:
    lines = []
    for r in results:
        status_symbol = "🟢"
        if r["status"] == "ATTENTION_REQUIRED":
            status_symbol = "🔴"
        elif r["status"] == "NEW_OPTIONS_AVAILABLE":
            status_symbol = "🟡"
        elif r["status"] == "UPSTREAM_RELEASE_FOUND":
            status_symbol = "🚀"
        elif r["status"] == "MANUAL_DISCORD_CHECK_REQUIRED":
            status_symbol = "💬"

        rel_tag = r["release"].get("tag", "N/A")
        date = r["release"].get("published_at", "")[:10] if r["release"].get("published_at") else "tag"
        extra = ""
        if r.get("audit_mode") == "reshade_installer" and r.get("reshade_audit"):
            ra = r["reshade_audit"]
            if ra.get("installer_check", {}).get("skipped"):
                extra = " | Install: skipped"
            elif ra.get("blockers"):
                extra = f" | Install: {len(ra['blockers'])} BLOCKER(S)"
            else:
                extra = " | Install: OK"
        lines.append(f"{status_symbol} {r['name']:<16} {rel_tag:<12} ({date}) -> Missing keys: {len(r['missing_keys'])}{extra}")
    return "\n".join(lines)


def render_markdown(results: List[Dict[str, Any]]) -> str:
    md = ["# Goverlay Upstream Audit Report\n"]
    md.append(f"Generated from `{len(results)}` integrated components.\n")

    # Summary table
    md.append("| Component | Repository | Latest Tag | Release Date | Status | New/Missing Keys |")
    md.append("| :--- | :--- | :--- | :--- | :--- | :--- |")
    for r in results:
        badge = "🟢 Up to date"
        if r["status"] == "ATTENTION_REQUIRED":
            badge = "🔴 Attention Required"
        elif r["status"] == "NEW_OPTIONS_AVAILABLE":
            badge = "🟡 New Options"
        elif r["status"] == "UPSTREAM_RELEASE_FOUND":
            badge = "🚀 Upstream Release"
        elif r["status"] == "MANUAL_DISCORD_CHECK_REQUIRED":
            badge = "💬 Discord Link Needed"

        rel_tag = r["release"].get("tag", "N/A")
        date = r["release"].get("published_at", "")[:10] if r["release"].get("published_at") else "N/A"
        repo_url = r.get("repo_url") or (
            f"https://gitlab.com/{r['repo']}" if r.get("audit_mode") == "gitlab_releases" else f"https://github.com/{r['repo']}"
        )
        repo_link = f"[{r['repo']}]({repo_url})"
        missing_count = len(r['missing_keys'])
        md.append(f"| **{r['name']}** | {repo_link} | `{rel_tag}` | {date} | {badge} | {missing_count} |")

    md.append("\n---\n")

    # Detailed sections
    for r in results:
        if (
            r["status"] == "UP_TO_DATE"
            and not r["missing_keys"]
            and not r.get("analysis_flags")
            and len(results) > 1
        ):
            continue

        md.append(f"## {r['name']} (`{r['repo']}`)\n")
        rel = r["release"]
        md.append(f"- **Latest Release/Tag**: [{rel.get('tag')}]({rel.get('html_url')})")
        if rel.get("published_at"):
            md.append(f"- **Published Date**: {rel.get('published_at')}")

        if r.get("audit_mode") == "discord_manifest" and r.get("manifest_versions"):
            mv = r["manifest_versions"]
            md.append(f"- **Published Stable (`dlssenabler_stable`)**: `{mv['stable'].get('version', 'none')}` ({mv['stable'].get('url') or 'missing'})")
            md.append(f"- **Published Edge (`dlssenabler_edge`)**: `{mv['edge'].get('version', 'none')}` ({mv['edge'].get('url') or 'missing'})")
            md.append("- **Publish Action**: Ask the user for any new Discord `.zip` attachment link(s) and run `python3 .agent/skills/goverlay-update-auditor/scripts/publish_dlss_enabler.py \"<discord_url>\"`")

        if r.get("audit_mode") == "release_notes_env":
            scanned = ", ".join(f"`{t}`" for t in r.get("scanned_releases", []))
            if scanned:
                md.append(f"- **Scanned Releases**: {scanned}")

        if r.get("audit_mode") == "reshade_installer" and r.get("reshade_audit"):
            ra = r["reshade_audit"]
            inst = ra.get("installer_check", {})
            shd = ra.get("shaders_check", {})
            md.append("\n### ReShade Version Parity")
            md.append("| Source | Value |")
            md.append("| :--- | :--- |")
            md.append(f"| `FALLBACK_RESHADE_VERSION` (`constants.pas`) | `{ra.get('fallback_version')}` |")
            md.append(f"| GitHub Tag (`crosire/reshade`) | `{ra.get('github_tag')}` |")
            md.append(f"| `reshade.me` (`ParseReShadeMeHtml`) | `{ra.get('homepage_version') or 'FAILED'}` (HTTP {ra.get('homepage_http_status')}) |")
            md.append(f"| Effective Latest | `{ra.get('effective_version') or 'unknown'}` |")

            md.append("\n### Installation Integrity Checks")
            md.append(f"- **Homepage Links Found**: {', '.join(f'`{lnk}`' for lnk in ra.get('homepage_setup_links', [])) or 'none'}")
            if inst.get("skipped"):
                md.append(f"- **Installer Check**: Skipped (`{inst.get('url') or 'no URL'}`)")
            else:
                md.append(
                    f"- **Installer Download**: `{inst.get('url')}` -> HTTP {inst.get('http_status')}, "
                    f"{inst.get('size_bytes', 0):,} bytes, PE/MZ={inst.get('is_pe_executable')}"
                )
                if inst.get("seven_zip_bin"):
                    md.append(
                        f"- **7z Extraction (`{Path(inst['seven_zip_bin']).name}`)**: "
                        f"{'OK' if inst.get('extraction_ok') else 'FAILED'}"
                    )
                    md.append(
                        f"- **Extracted Root Files**: {', '.join(f'`{f}`' for f in inst.get('root_files', [])) or 'none'}"
                    )
                    if inst.get("nested_files"):
                        md.append(
                            f"- **Extracted Nested Files**: {', '.join(f'`{f}`' for f in inst['nested_files'])}"
                        )
            hdrs = shd.get("headers_status", {})
            hdr_summary = ", ".join(f"`{k}` (HTTP {v})" for k, v in hdrs.items())
            md.append(
                f"- **Shaders Source (`{shd.get('repo')}@{shd.get('branch')}`)**: "
                f"tarball HTTP {shd.get('tarball_http_status')}; headers: {hdr_summary}"
            )

            md.append("\n### Blocking Changes Summary")
            if ra.get("blockers"):
                for b in ra["blockers"]:
                    md.append(f"- 🚨 {b}")
            else:
                md.append("- None detected — `ParseReShadeMeHtml`, `7z` extraction, required DLLs, and shader headers are all intact.")

            if ra.get("relevant_commits"):
                md.append("\n### Relevant Recent `crosire/reshade` Commits")
                for c in ra["relevant_commits"]:
                    md.append(f"- `{c['sha']}` ({c['date']}): {c['message']}")

        if r["analysis_flags"]:
            md.append("\n### Upstream Highlights / Alerts")
            for flag in r["analysis_flags"]:
                md.append(f"- {flag}")

        if r.get("audit_mode") == "release_notes_env" and r.get("missing_env_vars"):
            md.append("\n### Discovered Environment Variables (Grouped by Prefix)")
            gov_file = r["goverlay_files"][0] if r["goverlay_files"] else "tweaks_md3.pas"
            for block in ENV_VAR_BLOCKS:
                block_items = [item for item in r["missing_env_vars"] if item.get("category") == block]
                if not block_items:
                    continue
                md.append(f"\n#### `{block}`")
                md.append("| Variable | Release Tag | Context | Goverlay File |")
                md.append("| :--- | :--- | :--- | :--- |")
                for item in block_items:
                    clean_desc = item["desc"].replace("|", "\\|").strip()
                    md.append(f"| `{item['key']}` | `{item['release_tag']}` | {clean_desc} | [`{gov_file}`](file://{ROOT_DIR / gov_file}) |")
        elif r["missing_keys"]:
            md.append("\n### Potential Missing Options in Goverlay")
            md.append("| Upstream Key | Description / Sample Context | Goverlay File to Update |")
            md.append("| :--- | :--- | :--- |")
            gov_file = r["goverlay_files"][0] if r["goverlay_files"] else "configkeys.pas"
            for k in r["missing_keys"][:20]:  # Limit top 20 per tool to prevent flooding
                clean_desc = k["desc"].replace("|", "\\|").strip()
                md.append(f"| `{k['key']}` | {clean_desc} | [`{gov_file}`](file://{ROOT_DIR / gov_file}) |")
            if len(r["missing_keys"]) > 20:
                md.append(f"*(and {len(r['missing_keys']) - 20} more keys)*")

        md.append("\n")

    return "\n".join(md)


if __name__ == "__main__":
    main()
