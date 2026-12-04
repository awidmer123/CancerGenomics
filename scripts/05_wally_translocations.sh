#!/bin/bash
#SBATCH --job-name=wally_tra
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=00:30:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

# Paired-end view of the two Manta translocations: both breakpoints side by side,
# tumor (top) vs normal (bottom). Reads whose mate maps to the other chromosome
# are coloured (-p), which the default view of 04_wally_plots.sh does not show.
#
# Submit from the repo root:  sbatch scripts/05_wally_translocations.sh
set -euo pipefail

TUMOR_BAM="/data/courses/cancergenomics/2026/bam/AD2881.recal.bam"
NORMAL_BAM="/data/courses/cancergenomics/2026/bam/AD2882.recal.bam"
WALLY_SIF="/data/courses/cancergenomics/2026/containers/wally.sif"
REF_FASTA="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"
OUT="/data/users/awidmer/CancerGenomics/figures/wally_translocations"

# name | breakpoint 1 (±500 bp) , breakpoint 2 (±500 bp)
TRANSLOCATIONS=(
  "TRA_7_16|chr7:92551593-92552593,chr16:64161893-64162893"
  "TRA_1_9|chr1:30679750-30680750,chr9:129514161-129515161"
)

for entry in "${TRANSLOCATIONS[@]}"; do
  name="${entry%%|*}"
  regions="${entry##*|}"
  mkdir -p "$OUT/$name"
  cd "$OUT/$name"   # wally writes its PNG into the current directory

  # -p      paired-end colouring (inter-chromosomal mates get their own colour)
  # -s 2    split view: both breakpoints next to each other
  # -x/-y   large image so that (nearly) all reads are drawn at ~30-90x depth
  apptainer exec --bind /data "$WALLY_SIF" wally region \
    -p -s 2 -x 4096 -y 4096 \
    -r "$regions" \
    -g "$REF_FASTA" \
    "$TUMOR_BAM" "$NORMAL_BAM"

  echo "== $name"; ls -lh "$OUT/$name"
done