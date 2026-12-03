#!/bin/bash
#SBATCH --job-name=delly_somatic
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
##SBATCH --reservation=class-407009-2026-12-03   # only valid on the class day; remove the extra '#' to use
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --mem=48G
#SBATCH --time=05:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

# Submit from the repo root:  mkdir -p logs && sbatch scripts/02_delly.slurm
set -euo pipefail

TUMOR_BAM="/data/courses/cancergenomics/2026/bam/AD2881.recal.bam"
NORMAL_BAM="/data/courses/cancergenomics/2026/bam/AD2882.recal.bam"
DELLY_SIF="/data/courses/cancergenomics/2026/containers/delly.sif"
REF_FASTA="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"   # <- same reference the BAMs were aligned to (needs .fai)
OUT="data/users/$USER/CancerGenomics/results/delly"

mkdir -p "$OUT"

# Delly parallelises over samples only -> 2 threads are used at most
export OMP_NUM_THREADS=2

# 1) Joint SV discovery + genotyping on tumor and normal (tumor first)
apptainer exec --bind /data "$DELLY_SIF" delly sr \
  -g "$REF_FASTA" \
  -o "$OUT/delly.bcf" \
  "$TUMOR_BAM" "$NORMAL_BAM"

# 2) Somatic filter: sample sheet with tumor/control labels
#    (names must match the SM tags in the BAMs - check with 00_check.sh)
printf "AD2881\ttumor\nAD2882\tcontrol\n" > "$OUT/samples.tsv"

apptainer exec --bind /data "$DELLY_SIF" delly filter \
  -f somatic \
  -s "$OUT/samples.tsv" \
  -o "$OUT/delly.somatic.bcf" \
  "$OUT/delly.bcf"

echo "Done. Somatic SVs: $OUT/delly.somatic.bcf"