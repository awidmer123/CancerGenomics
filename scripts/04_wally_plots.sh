#!/bin/bash
#SBATCH --job-name=wally_plots
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

# Read-level plots (tumor vs normal) around candidate somatic SV breakpoints.
# Submit from the repo root:  sbatch scripts/04_wally.slurm
# Check options first if something fails:  apptainer exec <wally.sif> wally region --help
set -euo pipefail

TUMOR_BAM="/data/courses/cancergenomics/2026/bam/AD2881.recal.bam"
NORMAL_BAM="/data/courses/cancergenomics/2026/bam/AD2882.recal.bam"
WALLY_SIF="/data/courses/cancergenomics/2026/containers/wally.sif"
REF_FASTA="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"
REGIONS="/data/users/awidmer/CancerGenomics/analysis/wally_regions.bed"   # chrom start end name
OUT="/data/users/awidmer/CancerGenomics/figures/wally"

mkdir -p "$OUT"
cd "$OUT"   # wally writes pngs into the current directory

# One PNG per region; tumor on top, normal below
apptainer exec --bind /data "$WALLY_SIF" wally region \
  -p \
  -R "$REGIONS" \
  -g "$REF_FASTA" \
  -x 2048 -y 4096 \
  "$TUMOR_BAM" "$NORMAL_BAM"

ls -lh "$OUT"
