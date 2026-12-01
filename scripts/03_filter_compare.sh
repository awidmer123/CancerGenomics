#!/usr/bin/env bash
# Filter PASS somatic SVs from Manta and Delly and export flat tables for the Rmd.
# Run on the login node (small files):  bash scripts/03_filter_sv.sh
set -euo pipefail

RESULTS="$HOME/CancerGenomics/results"
MANTA_VCF="$HOME/CancerGenomics/results/manta/results/variants/somaticSV.vcf.gz"
DELLY_BCF="$HOME/CancerGenomics/results/delly/delly.somatic.bcf"
TAB="$HOME/CancerGenomics/results/tables"

module load BCFtools 2>/dev/null || true   # check exact name with: module spider bcftools
command -v bcftools >/dev/null || { echo "bcftools not found - load the module first"; exit 1; }

mkdir -p "$TAB"

# --- PASS-only VCFs (small, fine to commit) ---------------------------------
bcftools view -f PASS -Oz -o "$RESULTS/manta.somatic.pass.vcf.gz" "$MANTA_VCF"
bcftools view -f PASS -Oz -o "$RESULTS/delly.somatic.pass.vcf.gz" "$DELLY_BCF"
bcftools index -t "$RESULTS/manta.somatic.pass.vcf.gz"
bcftools index -t "$RESULTS/delly.somatic.pass.vcf.gz"

# --- Flat tables: one row per SV --------------------------------------------
# Manta: ALT of BND carries the mate position; SVLEN missing for BND
bcftools query -f '%CHROM\t%POS\t%INFO/END\t%ID\t%INFO/SVTYPE\t%INFO/SVLEN\t%ALT\n' \
  "$RESULTS/manta.somatic.pass.vcf.gz" \
  | sed '1i chrom\tpos\tend\tid\tsvtype\tsvlen\talt' > "$TAB/manta_sv.tsv"

# Delly: CHR2/POS2 give the partner breakend for translocations (BND)
bcftools query -f '%CHROM\t%POS\t%INFO/END\t%ID\t%INFO/SVTYPE\t%INFO/CHR2\t%INFO/POS2\t%INFO/PE\t%INFO/SR\n' \
  "$RESULTS/delly.somatic.pass.vcf.gz" \
  | sed '1i chrom\tpos\tend\tid\tsvtype\tchr2\tpos2\tpe\tsr' > "$TAB/delly_sv.tsv"

# --- Quick overview ----------------------------------------------------------
for f in manta delly; do
  echo "== $f: PASS somatic SVs by type =="
  tail -n +2 "$TAB/${f}_sv.tsv" | cut -f5 | sort | uniq -c
done
echo "Tables written to $TAB/ - overlap analysis follows in the Rmd."