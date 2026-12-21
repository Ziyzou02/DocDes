"""Build and test the Typst Universe submission without using the global package cache."""

import re
import shutil
import subprocess
import tempfile
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "universe"
OUTPUT = ROOT / "build" / "universe"
# The cover and contents precede the page with the game loop and table.
THUMBNAIL_PAGE = "3"


def stage_package(dest, entrypoint, starter):
    """Copy the library and public template, leaving out manuals, fonts and game assets."""
    modules = sorted(
        path.relative_to(ROOT)
        for path in (ROOT / "src").glob("*.typ")
        if path.name != "manual-source.typ"
    )
    files = {
        ROOT: ("LICENSE", entrypoint, "assets/docdes.svg", *modules),
        SOURCE: ("typst.toml", "README.md", "LICENSE-MIT-0", starter),
    }
    for base, paths in files.items():
        for path in paths:
            target = dest / path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(base / path, target)


def validate_package(work, dest, spec, template):
    """Test the staged package in isolation and render its preview and thumbnail."""
    readme = (dest / "README.md").read_text(encoding="utf-8")
    flags = ["--package-path", work, "--package-cache-path", work / "cache"]
    subprocess.run(["typst", "init", *flags, spec, "project"], cwd=work, check=True)
    entry = work / "project" / template["entrypoint"]
    if spec not in readme or spec not in entry.read_text(encoding="utf-8"):
        raise ValueError(f"README.md and {entry.name} must reference {spec}")

    compile_cmd = ["typst", "compile", *flags, "--ignore-system-fonts"]
    thumbnail = dest / template["thumbnail"]
    subprocess.run([*compile_cmd, entry, work / "preview.pdf"], check=True)
    subprocess.run(
        [*compile_cmd, "--pages", THUMBNAIL_PAGE, "--ppi", "180", entry, thumbnail],
        check=True,
    )

    for index, code in enumerate(re.findall(r"^```typ\n(.*?)^```$", readme, re.M | re.S)):
        example = work / f"example-{index}.typ"
        example.write_text(code, encoding="utf-8")
        subprocess.run([*compile_cmd, example, example.with_suffix(".pdf")], check=True)


def copy_package(dest, target):
    """Refuse to mix a new submission with stale or unrelated output files."""
    for file in target.rglob("*"):
        if not (dest / file.relative_to(target)).exists():
            raise FileExistsError(f"Unexpected file in the package output: {file}")
    shutil.copytree(dest, target, dirs_exist_ok=True)


def main():
    manifest = tomllib.loads((SOURCE / "typst.toml").read_text(encoding="utf-8"))
    package, template = manifest["package"], manifest["template"]
    name, version = package["name"], package["version"]
    spec = f"@preview/{name}:{version}"
    relative = Path("preview") / name / version
    starter = Path(template["path"]) / template["entrypoint"]
    OUTPUT.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(dir=OUTPUT) as directory:
        work = Path(directory)
        dest = work / relative
        stage_package(dest, package["entrypoint"], starter)
        validate_package(work, dest, spec, template)
        copy_package(dest, OUTPUT / relative)
        shutil.copyfile(work / "preview.pdf", OUTPUT / "preview.pdf")
        print(f"{spec} ready in {OUTPUT / relative}")


if __name__ == "__main__":
    main()
