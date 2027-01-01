"""Run the project Cod3x gate using official, locally supplied tools.

Usage:
  python tooling/validate_cod3x.py --cod3x /path/to/extracted/Cod3x \
      --luals /path/to/lua-language-server --output /path/to/new/report-dir

The source annotation library is never edited. Git applies a checked local
patch to a temporary copy. The script records diagnostics and checks that both
deliberate errors and valid code are classified correctly.
"""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PATCH = ROOT / "tooling" / "cod3x-1.0-content-drafts.patch"


def run_diagnostic(luals, config, workspace, output, name):
    logdir = output / name
    logdir.mkdir()
    result = subprocess.run(
        [str(luals), f"--check={workspace}", "--checklevel=Warning",
         f"--configpath={config}", f"--logpath={logdir}"],
        capture_output=True, text=True, timeout=120,
    )
    log = result.stdout + result.stderr
    (logdir / "diagnostics.txt").write_text(log, encoding="utf-8")
    print(f"{name}: exit={result.returncode}")
    return result.returncode, log


def require_result(result, should_pass, required_text=()):
    code, log = result
    if should_pass:
        assert code == 0 and "no problems found" in log, log
    else:
        assert code == 1 and "problems found" in log, log
        for substring in required_text:
            assert substring in log, f"Expected diagnostic {substring!r}:\n{log}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cod3x", type=Path, required=True)
    parser.add_argument("--luals", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    cod3x, luals, output = (p.resolve() for p in
                            (args.cod3x, args.luals, args.output))
    if ROOT == output or ROOT in output.parents:
        parser.error("Report output must be outside the source repository.")
    assert (cod3x / "openmw" / "content.lua").is_file()
    assert (cod3x / "omw_context_plugin.lua").is_file()
    assert luals.is_file()
    output.mkdir(parents=True, exist_ok=False)
    version = subprocess.run([str(luals), "--version"], check=True,
                             capture_output=True, text=True, timeout=15)
    (output / "version.txt").write_text(version.stdout + version.stderr, encoding="utf-8")
    with tempfile.TemporaryDirectory(prefix="identify-magic-cod3x-") as temporary:
        temp = Path(temporary)
        library = temp / "cod3x-project"
        shutil.copytree(cod3x, library)
        subprocess.run(["git", "apply", "--check", str(PATCH)], cwd=library, check=True)
        subprocess.run(["git", "apply", str(PATCH)], cwd=library, check=True)

        config = json.loads((cod3x / "examples" / "openmw-mod" / ".luarc.json").read_text())
        config["workspace.library"] = [str(library)]
        config["runtime.plugin"] = str(library / "omw_context_plugin.lua")
        config["workspace.ignoreDir"] = ["tests", "tooling"]
        config_path = temp / "local.luarc.json"
        config_path.write_text(json.dumps(config, indent=2), encoding="utf-8")
        probe = temp / "probe"
        probe.mkdir()
        case = probe / "context.lua"
        case.write_text("---@omw-context menu\nlocal types = require 'openmw.types'\nreturn types\n")
        require_result(run_diagnostic(luals, config_path, probe, output, "invalid-context"),
                       False, ("__OMW_CONTEXT_ERROR_menu_cannot_require_openmw_types__",))
        case.write_text(case.read_text().replace("context menu", "context player"))
        require_result(run_diagnostic(luals, config_path, probe, output, "valid-context"), True)
        case.unlink()

        case = probe / "draft.lua"
        case.write_text("""---@omw-context load
local content = require('openmw.content')
content.magicEffects.records['test_mgef'] = { name = 'Bad', hasDuration = 'not a boolean' }
content.spells.records['test_spell'] = { name = 'Bad', effects = {{ range = 'not a range' }} }
""")
        require_result(run_diagnostic(luals, config_path, probe, output, "invalid-draft"),
                       False, ("assign-type-mismatch", "MagicEffectParamsDraft", "missing-fields"))
        case.write_text("""---@omw-context load
local content = require('openmw.content')
content.magicEffects.records['test_mgef'] = { name = 'Good', hasDuration = true }
content.spells.records['test_spell'] = { name = 'Good', effects = {{ id = 'test_mgef', range = content.RANGE.Self }} }
""")
        require_result(run_diagnostic(luals, config_path, probe, output, "valid-draft"), True)
        case.unlink()
        require_result(run_diagnostic(luals, config_path, ROOT, output, "project"), True)
    print("PASS: Cod3x context checks, draft checks and project warning-level diagnostics.")


if __name__ == "__main__":
    main()
