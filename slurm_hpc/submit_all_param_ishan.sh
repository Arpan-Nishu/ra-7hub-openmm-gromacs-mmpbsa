#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"
mkdir -p logs

if [ ! -x "../env/bin/python" ]; then
    echo "[ERROR] Conda environment not found at ../env/bin/python"
    echo "        Run 'bash setup_hpc.sh' on gpu-login first!"
    exit 1
fi

echo "================================================================"
echo "[RA-PhD PARAM-Ishan Unified DAG] Submitting all jobs"
echo "================================================================"

J1=$(sbatch --parsable 01_md_7hub_100ns.slurm)
echo "  [Job 1] 7-Hub 100ns OpenMM GPU MD Array (0-6): SLURM ID ${J1}"

J2=$(sbatch --parsable 02_ml_docking_obj3_obj4.slurm)
echo "  [Job 2] Obj 4 (ADMET+Vina) & Obj 3 (SNF+GEO):  SLURM ID ${J2} (runs in parallel)"

J3=$(sbatch --parsable --dependency=afterok:${J1}:${J2} 03_audit_and_package.slurm)
echo "  [Job 3] Merge MD + Obj 1/2 Audit + Final Pack: SLURM ID ${J3} (after ${J1} & ${J2})"

echo "================================================================"
echo "All jobs queued! Monitor live with: squeue -u \$USER"
echo "================================================================"
