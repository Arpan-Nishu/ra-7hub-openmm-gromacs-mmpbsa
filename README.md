# Seven-Hub Explicit-Water OpenMM, GROMACS & `gmx_MMPBSA` Suite

[![License: MIT](https://img.shields.io/badge/License-MIT-1B365D.svg)](LICENSE)
[![CI](https://github.com/Arpan-Nishu/ra-7hub-openmm-gromacs-mmpbsa/actions/workflows/ci.yml/badge.svg)](https://github.com/Arpan-Nishu/ra-7hub-openmm-gromacs-mmpbsa/actions/workflows/ci.yml)
[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/Arpan-Nishu/ra-7hub-openmm-gromacs-mmpbsa/blob/main/notebooks/03_7Hub_100ns_OpenMM_GROMACS_MMPBSA_Colab_GPU.ipynb)
[![Zenodo DOI](https://img.shields.io/badge/Zenodo%20DOI-pending%20v1.0.0-475569.svg)](.zenodo.json)

Reproducible molecular dynamics (MD) and Molecular Mechanics Poisson-Boltzmann Surface Area (`gmx_MMPBSA`) workflow targeting **seven Rheumatoid Arthritis (RA) protein hubs** across **Google Colab GPU**, **OpenMM**, **GROMACS**, and **SLURM high-performance computing (HPC) clusters** (`PARAM-Ishan`).

## Seven Target Complexes

| Hub | RCSB PDB ID | Representative Phytochemical |
|---|---|---|
| Tumor Necrosis Factor alpha (`TNF-alpha`) | `2AZ5` | Curcumin |
| Interleukin-6 (`IL-6`) | `1ALU` | Quercetin |
| Janus Kinase 1 (`JAK1`) | `3EYG` | Curcumin |
| Signal Transducer and Activator of Transcription 3 (`STAT3`) | `6NJS` | Withaferin A |
| Nuclear Factor kappa-B (`NF-kappaB`) | `1SVC` | Baicalin |
| Cyclooxygenase-2 (`COX-2`) | `5KIR` | 6-Gingerol |
| 5-Lipoxygenase (`5-LOX`) | `3V99` | Acetyl-11-keto-beta-boswellic acid (`AKBA`) |

## Key Engineering Highlights
- **Chain-safe preparation (`openmm/run_md_pipeline.py`):** Selects the primary amino-acid protein chain and co-crystal ligand on the same chain (avoiding DNA chains in `1SVC` or dimer-offset issues in `5KIR`/`3V99`).
- **Checkpoint-safe GPU resume:** Attaches `MonteCarloBarostat` before `loadCheckpoint()` so interrupted `100 ns` runs resume cleanly without force-count mismatches.
- **Dual engine coverage:** OpenMM (`AMBER ff14SB` + `OpenFF 2.1.0` + explicit TIP3P water) **and** GROMACS / `gmx_MMPBSA` (`minim.mdp`, `nvt.mdp`, `npt.mdp`, `md_100ns.mdp`, `mmpbsa.in`).
- **3-stage SLURM HPC DAG (`slurm_hpc/`):** `--array=0-6` parallel 7-hub launcher with `--dependency=afterok` aggregation and SHA-256 verification.

## Quick Verification
```bash
python3 tests/run_ci_test.py
```

## Evidentiary Status
Configuration, force-field setup, SLURM scripts, and Colab GPU notebook are deterministic and verified (`Class [C]`). Full `100 ns` explicit-water production trajectories and `gmx_MMPBSA` equilibrium binding free energies (`ΔG_bind`) across all seven hubs are ready for execution (`Class [B]` until production trajectories complete).

## Citation & License
MIT License (`LICENSE`). Cite via GitHub's citation widget backed by [`CITATION.cff`](CITATION.cff).
