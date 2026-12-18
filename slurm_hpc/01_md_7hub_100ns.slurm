#!/bin/bash
#SBATCH --job-name=ra_md_7hub_100ns
#SBATCH --partition=standard
#SBATCH --array=0-6
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --gres=gpu:1
#SBATCH --mem=24G
#SBATCH --time=14-00:00:00
#SBATCH --output=logs/01_md_%A_%a.out
#SBATCH --error=logs/01_md_%A_%a.err

set -euo pipefail

SCRIPT_DIR="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
export PATH="${BASE_DIR}/env/bin:${PATH}"

export RA_MD_OUT_DIR="${BASE_DIR}/outputs/md_100ns"
export RA_MD_STRUCT_DIR="${BASE_DIR}/outputs/md_100ns/structures"
export RA_MD_PRODUCTION_NS="100.0"
export RA_MD_EQUIL_NVT_PS="100.0"
export RA_MD_EQUIL_NPT_PS="100.0"
export RA_MD_REPORT_PS="100.0"
export RA_MD_CHK_NS="1.0"

echo "Host: $(hostname) | Array Job: ${SLURM_ARRAY_JOB_ID} | Task: ${SLURM_ARRAY_TASK_ID}"
nvidia-smi || true

"${BASE_DIR}/env/bin/python" -u "${SCRIPT_DIR}/run_md_pipeline.py"
