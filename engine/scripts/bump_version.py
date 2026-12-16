"""Update the shared version and current-version dependency pins."""

import argparse
import re
import tomllib
from pathlib import Path


def bump_version(root: Path, version: str) -> None:
    number = r"(?:0|[1-9][0-9]*)"
    if not re.fullmatch(rf"{number}\.{number}\.{number}(?:(?:a|b|rc){number})?", version):
        raise ValueError("Set VERSION to MAJOR.MINOR.PATCH, optionally with a suffix like b0.")

    version_file = root / "engine/src/hopeit/server/version.py"
    version_source = version_file.read_text(encoding="utf-8")
    engine_version = re.search(r'^ENGINE_VERSION = "([^"]+)"$', version_source, re.MULTILINE)
    if engine_version is None:
        raise ValueError(f"Cannot find ENGINE_VERSION in {version_file.relative_to(root)}.")
    current_version = engine_version[1]

    manifests = [
        root / "pyproject.toml",
        root / "engine/pyproject.toml",
        *sorted(root.glob("plugins/*/*/pyproject.toml")),
        *sorted(root.glob("apps/examples/*/pyproject.toml")),
    ]
    sources = {path: path.read_text(encoding="utf-8") for path in manifests}
    projects = {path: tomllib.loads(source)["project"] for path, source in sources.items()}
    names = "|".join(
        r"[-_.]+".join(map(re.escape, re.split(r"[-_.]+", project["name"])))
        for project in projects.values()
    )
    pin = re.compile(
        rf"""(["'](?:{names})(?:\[[^\]\n]+\])?[ \t]*(?:==|>=)[ \t]*)"""
        rf"""{re.escape(current_version)}(?=[ \t]*["'])""",
        re.IGNORECASE,
    )
    updates: dict[Path, str] = {}
    for path, source in sources.items():
        updated = pin.sub(lambda match: match[1] + version, source)
        project_version = projects[path].get("version")
        if project_version is not None:
            if project_version not in (current_version, version):
                raise ValueError(f"{path.relative_to(root)} is out of sync with ENGINE_VERSION.")
            updated = updated.replace(
                f'\nversion = "{project_version}"\n',
                f'\nversion = "{version}"\n',
                1,
            )
            if tomllib.loads(updated)["project"]["version"] != version:
                raise ValueError(f"Cannot update project.version in {path.relative_to(root)}.")
        if updated != source:
            updates[path] = updated

    for path, updated in updates.items():
        path.write_text(updated, encoding="utf-8")
    if version != current_version:
        start, end = engine_version.span(1)
        version_file.write_text(
            version_source[:start] + version + version_source[end:], encoding="utf-8"
        )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version")
    args = parser.parse_args()
    try:
        bump_version(Path(__file__).resolve().parents[2], args.version)
    except ValueError as error:
        parser.error(str(error))
