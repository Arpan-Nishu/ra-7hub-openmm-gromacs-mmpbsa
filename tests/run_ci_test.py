#!/usr/bin/env python3
"""CI verification for ra-7hub-openmm-gromacs-mmpbsa."""
import ast, json, py_compile, subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

def main():
    py_files = sorted(ROOT.rglob("*.py"))
    for p in py_files:
        py_compile.compile(str(p), doraise=True)
    print(f"[OK] py_compile passed on {len(py_files)} Python files")

    for name in ("minim.mdp", "nvt.mdp", "npt.mdp", "md_100ns.mdp", "mmpbsa.in"):
        fp = ROOT / "gromacs_mmpbsa" / name
        assert fp.exists() and fp.stat().st_size > 50, f"Missing/empty: {fp}"
    print("[OK] Verified all 5 GROMACS/gmx_MMPBSA parameter files")

    sh_files = sorted((ROOT / "slurm_hpc").glob("*.sh")) + sorted((ROOT / "slurm_hpc").glob("*.slurm"))
    for sf in sh_files:
        subprocess.run(["bash", "-n", str(sf)], check=True)
    print(f"[OK] bash -n passed on {len(sh_files)} SLURM/shell scripts")

    nb = ROOT / "notebooks" / "03_7Hub_100ns_OpenMM_GROMACS_MMPBSA_Colab_GPU.ipynb"
    data = json.loads(nb.read_text(encoding="utf-8"))
    assert data.get("nbformat") == 4
    code_cells = [c for c in data["cells"] if c["cell_type"] == "code"]
    for idx, cell in enumerate(code_cells):
        src = cell["source"]
        if isinstance(src, str):
            src = src.splitlines(keepends=True)
        cleaned = [
            (l[:len(l)-len(l.lstrip())] + "pass\n") if l.lstrip().startswith(("!", "%")) else l
            for l in src
        ]
        ast.parse("".join(cleaned), filename=f"{nb.name}#cell{idx}")
    print(f"[OK] Validated Colab GPU notebook ({len(code_cells)} code cells)")

if __name__ == "__main__":
    main()
