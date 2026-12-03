#!/bin/bash
#SBATCH --job-name=manta_somatic
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
##SBATCH --reservation=class-407009-2026-12-03   # only valid on the class day; remove the extra '#' to use
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --mem=48G
#SBATCH --time=04:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

# Submit from the repo root:  mkdir -p logs && sbatch scripts/01_manta.slurm
set -euo pipefail

TUMOR_BAM="/data/courses/cancergenomics/2026/bam/AD2881.recal.bam"
NORMAL_BAM="/data/courses/cancergenomics/2026/bam/AD2882.recal.bam"
MANTA_SIF="/data/courses/cancergenomics/2026/containers/manta_1.6.0.sif"
REF_FASTA="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"   # <- same reference the BAMs were aligned to (needs .fai)
RUNDIR="data/users/$USER/CancerGenomics/results/manta"

mkdir -p "$(dirname "$RUNDIR")"

# configManta.py refuses to overwrite an existing run directory
if [[ -e "$RUNDIR/runWorkflow.py" ]]; then
  echo "Run dir $RUNDIR already configured - delete it to start fresh." >&2
  exit 1
fi

# 1) Configure (add --exome if the data turn out to be WES)
apptainer exec --bind /data "$MANTA_SIF" configManta.py \
  --normalBam "$NORMAL_BAM" \
  --tumorBam "$TUMOR_BAM" \
  --referenceFasta "$REF_FASTA" \
  --runDir "$RUNDIR"

# 2) Run
apptainer exec --bind /data "$MANTA_SIF" python2 "$RUNDIR/runWorkflow.py" \
  -m local -j "$SLURM_CPUS_PER_TASK" -g 45

echo "Done. Somatic SVs: $RUNDIR/results/variants/somaticSV.vcf.gz"