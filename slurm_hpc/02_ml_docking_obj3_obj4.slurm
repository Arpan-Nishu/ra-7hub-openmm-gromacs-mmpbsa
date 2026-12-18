#!/bin/bash
#SBATCH --job-name=ra_ml_vina_obj34
#SBATCH --partition=standard
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --gres=gpu:1
#SBATCH --mem=32G
#SBATCH --time=24:00:00
#SBATCH --output=logs/02_ml_vina_%j.out
#SBATCH --error=logs/02_ml_vina_%j.err

set -euo pipefail

SCRIPT_DIR="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
export PATH="${BASE_DIR}/env/bin:${PATH}"
export PYTHONHASHSEED=2026

cd "${BASE_DIR}"
echo "Host: $(hostname) | Job: ${SLURM_JOB_ID} | Running Obj 4 (ADMET + 7-Hub Vina) & Obj 3 (SNF + Real GEO GSE93272) offline"
nvidia-smi || true

"${BASE_DIR}/env/bin/python" -u obj4_phytochemical_md/admet_pains_screen.py
"${BASE_DIR}/env/bin/python" -u obj4_phytochemical_md/real_7hub_vina_docking.py
"${BASE_DIR}/env/bin/python" -u obj3_multimodal_fusion/multimodal_fusion_pipeline.py
"${BASE_DIR}/env/bin/python" -u obj3_multimodal_fusion/real_geo_gse93272_pipeline.py

echo "[DONE] Obj 3 & Obj 4 ML/Vina HPC job completed."
