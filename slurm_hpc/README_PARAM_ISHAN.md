# IIT Guwahati PARAM-Ishan Unified HPC Package (`RA_PhD_PARAM_Ishan_Unified_2026.tar.gz`)

Self-contained, offline-compute-ready package combining:
- **7-Hub 100 ns Explicit-Water OpenMM GPU MD** (`TNFa 2AZ5`, `IL6 1ALU`, `JAK1 3EYG`, `STAT3 6NJS`, `NFkB 1SVC`, `COX2 5KIR`, `5LOX 3V99`) with AMBER ff14SB + OpenFF 2.1.0 (Sage) + TIP3P 0.15 M NaCl and automatic checkpoint resume.
- **Objective 4** (1,247 ADMET/PAINS screen + 7-Hub AutoDock Vina with OpenBabel/Meeko).
- **Objective 3** (5-Omics SNF + Real NCBI GEO `GSE93272` human RA cohort).
- **Objective 2 & Objective 1** (Wearable physics sim + 10-cold-replay SHA-256 provenance + HL7 FHIR R4 + Django offline self-test + ScientistTwo ledger).

## Exact Copy-Paste Workflow

### 1. Upload from your laptop
```bash
scp RA_PhD_PARAM_Ishan_Unified_2026.tar.gz n.arpan@172.17.0.8:/scratch/n.arpan/
```

### 2. Unpack & Run One-Time Setup on `gpu-login` (internet required once)
```bash
ssh n.arpan@172.17.0.8
cd /scratch/n.arpan
tar -xzf RA_PhD_PARAM_Ishan_Unified_2026.tar.gz
cd /scratch/n.arpan/ra_phd_param_ishan/param_ishan_hpc

# Creates unified conda env + pre-downloads all 7 PDBs + NCBI GEO GSE93272
bash setup_hpc.sh
```

### 3. Run 25-Min Debug Smoke Test (Recommended)
```bash
sbatch submit_test_debug.slurm
squeue -u $USER
```

### 4. Launch Full Production Pipeline (All 7 Hubs MD + Obj 1-4)
```bash
bash submit_all_param_ishan.sh
squeue -u $USER
```

### 5. Download Verified Results to Laptop (after Job 3 finishes)
```bash
scp n.arpan@172.17.0.8:/scratch/n.arpan/ra_phd_param_ishan/ra_phd_param_ishan_final_results.tar.gz .
scp n.arpan@172.17.0.8:/scratch/n.arpan/ra_phd_param_ishan/SHA256SUMS.txt .
```
