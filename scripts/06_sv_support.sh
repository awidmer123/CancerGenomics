#!/usr/bin/env bash
# Per-sample read support for every PASS somatic SV call (tumor and normal).
# Reads the counts the callers stored in the FORMAT fields of the VCFs.
#   Manta: PR = spanning read pairs (ref,alt), SR = split reads (ref,alt)
#   Delly: DR/DV = ref/alt read pairs, RR/RV = ref/alt junction (split) reads
# Run on the login node (small files):  bash scripts/06_sv_support.sh
set -euo pipefail

IN="/data/users/awidmer/CancerGenomics/results/sv_filtered"
OUT="/data/users/awidmer/CancerGenomics/results/tables/sv_support.tsv"

module load BCFtools 2>/dev/null || true   # check exact name with: module spider bcftools
command -v bcftools >/dev/null || { echo "bcftools not found - load the module first"; exit 1; }

{
  printf "caller\tid\tsample\tref_pairs\talt_pairs\tref_split\talt_split\n"

  # Manta: "ref,alt" -> split into two columns; missing SR is "."
  bcftools query -f '[%ID\t%SAMPLE\t%PR\t%SR\n]' "$IN/manta.somatic.pass.vcf.gz" \
    | awk -F'\t' 'BEGIN{OFS="\t"} {
        split($3, pr, ","); split($4, sr, ",")
        if ($4 == ".") { sr[1] = "."; sr[2] = "." }
        print "Manta", $1, $2, pr[1], pr[2], sr[1], sr[2] }'

  # Delly: separate fields already
  bcftools query -f '[%ID\t%SAMPLE\t%DR\t%DV\t%RR\t%RV\n]' "$IN/delly.somatic.pass.vcf.gz" \
    | awk -F'\t' 'BEGIN{OFS="\t"} { print "Delly", $1, $2, $3, $4, $5, $6 }'
} > "$OUT"

column -t -s $'\t' "$OUT"
echo "Written: $OUT"