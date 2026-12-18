#!/usr/bin/env bash
# Run ONCE on IITG PARAM-Ishan login node (gpu-login / 172.17.0.8) where internet is available.
# Creates ONE unified conda environment in <BASE_DIR>/env and pre-downloads all 7 RCSB PDB
# structures + NCBI GEO GSE93272 so compute nodes run 100% offline with zero failures.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_DIR="${BASE_DIR}/env"
MD_STRUCT_DIR="${BASE_DIR}/outputs/md_100ns/structures"
VINA_REC_DIR="${BASE_DIR}/obj4_phytochemical_md/real_vina_docking/receptors"
GEO_DIR="${BASE_DIR}/obj3_multimodal_fusion/data"

mkdir -p "${SCRIPT_DIR}/logs" "${MD_STRUCT_DIR}" "${VINA_REC_DIR}" "${GEO_DIR}"

echo "================================================================"
echo "[SETUP] PARAM-Ishan Unified HPC Setup"
echo "        BASE_DIR = ${BASE_DIR}"
echo "        ENV_DIR  = ${ENV_DIR}"
echo "================================================================"

if command -v module >/dev/null 2>&1; then
    module load anaconda/Anaconda3-2024.2 2>/dev/null || module load anaconda 2>/dev/null || true
fi

if [ ! -x "${ENV_DIR}/bin/python" ]; then
    echo "[1/4] Creating unified OpenMM + Vina + ML conda environment at ${ENV_DIR}..."
    conda create -y -p "${ENV_DIR}" -c conda-forge \
        python=3.11 \
        openmm pdbfixer openmmforcefields openff-toolkit ambertools mdtraj \
        rdkit openbabel \
        numpy scipy scikit-learn pandas matplotlib xgboost statsmodels networkx django
    echo "[1/4] Installing vina, meeko, requests via pip inside ${ENV_DIR}..."
    "${ENV_DIR}/bin/pip" install --no-cache-dir vina meeko requests
else
    echo "[1/4] Environment already exists at ${ENV_DIR}; ensuring pip packages..."
    "${ENV_DIR}/bin/pip" install -q vina meeko requests
fi

echo "[2/4] Verifying core Python & OpenBabel binaries..."
"${ENV_DIR}/bin/python" -c "import openmm, pdbfixer, mdtraj, rdkit, vina, meeko, xgboost, django; print('OK -> OpenMM:', openmm.__version__, '| XGBoost:', xgboost.__version__)"
"${ENV_DIR}/bin/obabel" -V || true

echo "[3/4] Pre-downloading all 7 RA synovial hub PDB structures on login node..."
declare -A PDBS=(
    ["TNFa"]="2AZ5"
    ["IL6"]="1ALU"
    ["JAK1"]="3EYG"
    ["STAT3"]="6NJS"
    ["NFkB"]="1SVC"
    ["COX2"]="5KIR"
    ["5LOX"]="3V99"
)
for hub in TNFa IL6 JAK1 STAT3 NFkB COX2 5LOX; do
    pdb="${PDBS[$hub]}"
    md_out="${MD_STRUCT_DIR}/${hub}_${pdb}.pdb"
    vina_out="${VINA_REC_DIR}/${hub}_${pdb}_raw.pdb"
    if [ ! -s "${md_out}" ]; then
        echo "  -> Downloading ${hub} (${pdb})..."
        curl -fsSL "https://files.rcsb.org/download/${pdb}.pdb" -o "${md_out}"
    else
        echo "  -> ${hub} (${pdb}) already cached"
    fi
    if [ ! -s "${vina_out}" ]; then
        cp "${md_out}" "${vina_out}"
    fi
done

echo "[4/4] Pre-downloading real NCBI GEO cohort GSE93272 on login node..."
GEO_FILE="${GEO_DIR}/GSE93272_series_matrix.txt.gz"
if [ ! -s "${GEO_FILE}" ]; then
    curl -fsSL "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE93nnn/GSE93272/matrix/GSE93272_series_matrix.txt.gz" -o "${GEO_FILE}"
    echo "  -> Downloaded ${GEO_FILE}"
else
    echo "  -> GSE93272 already cached at ${GEO_FILE}"
fi

echo "================================================================"
echo "[DONE] Setup complete! Next steps:"
echo "  1. Smoke test (25 min debug GPU): sbatch submit_test_debug.slurm"
echo "  2. Full production DAG:           bash submit_all_param_ishan.sh"
echo "================================================================"
