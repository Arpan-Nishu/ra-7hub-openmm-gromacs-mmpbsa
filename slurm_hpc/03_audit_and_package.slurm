#!/bin/bash
#SBATCH --job-name=ra_audit_pack
#SBATCH --partition=standard
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --mem=16G
#SBATCH --time=06:00:00
#SBATCH --output=logs/03_audit_pack_%j.out
#SBATCH --error=logs/03_audit_pack_%j.err

set -euo pipefail

SCRIPT_DIR="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
export PATH="${BASE_DIR}/env/bin:${PATH}"
export PYTHONHASHSEED=2026
export RA_MD_OUT_DIR="${BASE_DIR}/outputs/md_100ns"

cd "${BASE_DIR}"
echo "Host: $(hostname) | Job: ${SLURM_JOB_ID} | Merging MD + Obj 2 + Obj 1 Audit + ScientistTwo Ledger"

"${BASE_DIR}/env/bin/python" -u "${SCRIPT_DIR}/merge_results.py"
"${BASE_DIR}/env/bin/python" -u obj2_wearable_physics/wearable_bench_sim.py
"${BASE_DIR}/env/bin/python" -u obj1_offline_platform/provenance_engine.py
"${BASE_DIR}/env/bin/python" -u obj1_offline_platform/django_fhir_server.py --self-test
if [ -f scientist_two_protocol/ablation_and_rebuttal_ledger.py ]; then
    "${BASE_DIR}/env/bin/python" -u scientist_two_protocol/ablation_and_rebuttal_ledger.py
fi

echo "[PACK] Creating final results archive (excluding heavy .dcd trajectories for fast scp)..."
tar -czf "${BASE_DIR}/ra_phd_param_ishan_final_results.tar.gz" \
    --exclude='*.dcd' \
    --exclude='*.chk' \
    outputs/ \
    obj4_phytochemical_md/real_vina_docking/poses/ \
    param_ishan_hpc/logs/

sha256sum "${BASE_DIR}/ra_phd_param_ishan_final_results.tar.gz" > "${BASE_DIR}/SHA256SUMS.txt"
echo "[DONE] Final verified bundle ready: ${BASE_DIR}/ra_phd_param_ishan_final_results.tar.gz"
cat "${BASE_DIR}/SHA256SUMS.txt"
