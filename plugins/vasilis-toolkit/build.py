#!/usr/bin/env python3
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[1] / ".claude" / "skills"
SKILLS = (
    "browser-qa",
    "create-ui",
    "deep-review",
    "documentation-overhaul",
    "domain-review",
    "elixir-deps-update",
    "feature-review",
    "general-checkup",
    "generic-ux-review",
    "high-level-review",
    "impl-check",
    "interactive-review",
    "product-flow-review",
    "qa-check",
    "workspace-optimization",
)
SUPPORT_FILES = (
    "elixir-deps-update/reference/finding-changelogs.md",
    "elixir-deps-update/scripts/parse_mix_lock_diff.py",
)


def build():
    manifest = (HERE / "plugin.json").read_bytes()
    metadata = json.loads(manifest)
    files = {"plugin.json": manifest}
    for name in SKILLS:
        skill = (SOURCE / name / "SKILL.md").read_bytes()
        header, frontmatter, body = skill.decode().split("---", 2)
        if header.strip() or f"name: {name}" not in frontmatter.splitlines() or not body.strip():
            raise ValueError(f"Invalid skill or mismatched name: {name}")
        files[f"skills/{name}/SKILL.md"] = skill

    for path in SUPPORT_FILES:
        files[f"skills/{path}"] = (SOURCE / path).read_bytes()

    for path, content in files.items():
        if path.startswith("skills/"):
            target = HERE / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(content)

    output = HERE / f"{metadata['name']}-{metadata['version']}.zip"
    with ZipFile(output, "w", compression=ZIP_DEFLATED) as archive:
        for path, content in files.items():
            archive.writestr(path, content)
    print(output)


if __name__ == "__main__":
    build()
