#!/bin/bash
#SBATCH --job-name=ra_md_test
#SBATCH --partition=debug
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --gres=gpu:1
#SBATCH --mem=24G
#SBATCH --time=00:25:00
#SBATCH --output=logs/test_%j.out
#SBATCH --error=logs/test_%j.err

set -euo pipefail

SCRIPT_DIR="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
export PATH="${BASE_DIR}/env/bin:${PATH}"

export RA_MD_OUT_DIR="${BASE_DIR}/outputs/md_test"
export RA_MD_STRUCT_DIR="${BASE_DIR}/outputs/md_100ns/structures"
export RA_MD_PRODUCTION_NS="0.1"
export RA_MD_EQUIL_NVT_PS="10.0"
export RA_MD_EQUIL_NPT_PS="10.0"
export RA_MD_REPORT_PS="10.0"
export RA_MD_CHK_NS="0.1"

echo "Host: $(hostname) | Job: ${SLURM_JOB_ID} | BASE_DIR: ${BASE_DIR}"
nvidia-smi || true

"${BASE_DIR}/env/bin/python" -u "${SCRIPT_DIR}/run_md_pipeline.py" --hub JAK1
