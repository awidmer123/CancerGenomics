#!/usr/bin/env bash
# Quick sanity checks before submitting the long jobs

set -uo pipefail

TUMOR_BAM="/data/courses/cancergenomics/2026/bam/AD2881.recal.bam"
NORMAL_BAM="/data/courses/cancergenomics/2026/bam/AD2882.recal.bam"
DELLY_SIF="/data/courses/cancergenomics/2026/containers/delly.sif"
MANTA_SIF="/data/courses/cancergenomics/2026/containers/manta_1.6.0.sif"
WALLY_SIF="/data/courses/cancergenomics/2026/containers/wally.sif"
REF_FASTA="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"   # <- same reference the BAMs were aligned to (needs .fai)

echo "== Containers =="
apptainer exec --bind /data "$DELLY_SIF" delly --version 2>&1 | head -n 3
apptainer exec --bind /data "$MANTA_SIF" which configManta.py runWorkflow.py 2>&1
apptainer exec --bind /data "$MANTA_SIF" configManta.py --version 2>&1 | head -n 2
apptainer exec --bind /data "$WALLY_SIF" wally --version 2>&1 | head -n 2

module load SAMtools 2>/dev/null || true   # check exact name with: module spider samtools
command -v samtools >/dev/null || { echo "samtools not found - load the module first"; exit 1; }

echo; echo "== BAM header: sample names (SM tag) =="
for bam in "$TUMOR_BAM" "$NORMAL_BAM"; do
  echo "$bam"
  samtools view -H "$bam" | grep '^@RG' | head -n 3
done

echo; echo "== BAM header: reference used for alignment =="
samtools view -H "$TUMOR_BAM" | grep '^@PG' | grep -oE '[^ ]+\.(fa|fasta)(\.gz)?' | sort -u
echo "Contigs (first 5) and total:"
samtools view -H "$TUMOR_BAM" | grep '^@SQ' | head -n 5
samtools view -H "$TUMOR_BAM" | grep -c '^@SQ'

echo; echo "== Reference =="
if [[ -f "$REF_FASTA" && -f "$REF_FASTA.fai" ]]; then
  echo "OK: $REF_FASTA (+ .fai)"
else
  echo "MISSING: set REF_FASTA (needs .fai index)"
fi