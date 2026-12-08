# Cancer Genomics - Part III: Structural Variants and Copy Number

Somatic structural variant (SV) and copy-number analysis of a tumor-normal pair from an early-stage
(T2N0M0) primary tongue tumor, whole-genome sequencing, GRCh38.
Individual project for the *Cancer Genomics* course (MSc Bioinformatics and Computational Biology,
University of Bern), Fall Semester 2026.

**Report:** [`analysis/report_AW.html`](analysis/report_AW.html) - self-contained HTML; download it and
open it in a browser, or view it online:
<https://awidmer123.github.io/CancerGenomics/analysis/report_AW.html>

## Summary

- **Purity and ploidy (FACETS):** tumor purity ≈ 0.30, ploidy ≈ 2.1 (near-diploid). Arm-level changes
  typical of head and neck squamous cell carcinoma: gains of 3q, 5p and 8q, copy-neutral LOH on 17p
  (region containing *TP53*), all with low cellular fractions (likely subclonal).
- **Somatic SVs (Manta, Delly):** 18 PASS calls, only one shared by both callers. None is supported
  well enough to be considered confirmed. Two candidates remain after combining per-sample read
  support, paired-end read plots and genomic context (an inversion on chr1 in the RHD/RHCE region and
  a translocation t(1;9)); the other calls are weakly supported, germline or mapping artefacts.
- **Main limitation:** at a purity of ~0.30, a clonal heterozygous event is expected at an allele
  fraction of only ~0.15, so real events are supported by just a few reads.

## Data

All input data are provided on the IBU cluster (UniBE) and are **not** part of this repository.

| Data | Location |
|---|---|
| Tumor BAM (AD2881) | `/data/courses/cancergenomics/2026/bam/AD2881.recal.bam` (+ `.bai`) |
| Normal BAM (AD2882, adjacent tongue tissue) | `/data/courses/cancergenomics/2026/bam/AD2882.recal.bam` (+ `.bai`) |
| SNP pileup for FACETS | `/data/courses/cancergenomics/2026/facets/AD2881__AD2882.snp_pileup.gz` |
| Reference genome | `/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta` (GATK hg38) |
| Containers | `/data/courses/cancergenomics/2026/containers/` |

Original sequencing data: European Nucleotide Archive, project PRJEB62494 / ERP147586.

## Tools

| Tool | Version | Used for | Run via |
|---|---|---|---|
| Manta | 1.6.0 | somatic SV calling | Apptainer container `manta_1.6.0.sif` |
| Delly | 2.8.2 | somatic SV calling (`delly sr`, `delly filter -f somatic`) | Apptainer container `delly.sif` |
| bcftools | cluster module | PASS filtering, tables, per-sample read support | `module load BCFtools` |
| samtools | 1.13 | header checks, read counting | `module load SAMtools/1.13-GCC-10.3.0` |
| wally | 0.9.2 | read-level plots (paired-end view) | Apptainer container `wally.sif` |
| FACETS | R package | purity, ploidy, allele-specific copy number | local, R / RStudio with `renv` |

## Repository structure

```
CancerGenomics/
├── README.md
├── CancerGenomics.Rproj          # RStudio project (open this to activate renv)
├── renv.lock, .Rprofile, renv/   # R package versions (renv)
├── scripts/                      # cluster scripts (SLURM / login node)
│   ├── 01_manta.sh                 # Manta somatic SV calling
│   ├── 02_delly.sh                 # Delly SV calling + somatic filter
│   ├── 03_filter_compare.sh        # PASS filter, one table per caller
│   ├── 04_wally_plots.sh           # paired-end read plots for all candidate regions
│   ├── 05_wally_translocations.sh  # split-view plots of two translocations
│   └── 06_sv_support.sh            # per-sample read support (tumor / normal) for every call
├── analysis/
│   ├── facets.Rmd                # FACETS analysis (local)
│   ├── wally_regions.bed         # candidate regions plotted with wally
│   ├── report_AW.Rmd             # report source
│   └── report_AW.html            # rendered report
├── results/                      # tables and FACETS output (small files)
└── figures/                      # FACETS and wally plots
```

Large intermediate files (BAMs, raw caller output, the SNP pileup, R workspace files) are excluded
via `.gitignore`.

## How to run

Paths in the scripts point to `/data/users/awidmer/CancerGenomics`; adjust them for another user.
Cluster jobs use the course account (`class-407009-ws-2026`, partition `pibu_el8`). Apptainer is only
available on compute nodes.

**1. SV calling (cluster, SLURM)** - both jobs can run in parallel:

```bash
mkdir -p logs
sbatch scripts/01_manta.sh      # ~1.5 h
sbatch scripts/02_delly.sh      # ~3 h
```

**2. Filtering (cluster, login node)** - needs bcftools:

```bash
bash scripts/03_filter_compare.sh   # results/sv_filtered/*.pass.vcf.gz, results/tables/{manta,delly}_sv.tsv
```

**3. Read-level plots (cluster, SLURM):**

```bash
sbatch scripts/04_wally_plots.sh            # one plot per region in analysis/wally_regions.bed
sbatch scripts/05_wally_translocations.sh   # both breakpoints of t(7;16) and t(1;9) side by side
```

**4. Read support per sample (cluster, login node)** - needs bcftools:

```bash
bash scripts/06_sv_support.sh       # results/tables/sv_support.tsv
```

**5. Copy local** - tables and plots to the laptop (run locally):

```bash
REMOTE=awidmer@login8.hpc.binf.unibe.ch:/data/users/awidmer/CancerGenomics
rsync -avP $REMOTE/results/tables $REMOTE/results/sv_filtered results/
rsync -avP $REMOTE/figures/ figures/
mkdir -p data
scp awidmer@login8.hpc.binf.unibe.ch:/data/courses/cancergenomics/2026/facets/AD2881__AD2882.snp_pileup.gz data/
```

**6. FACETS and report (local, RStudio):**

```r
# open CancerGenomics.Rproj, then once:
renv::restore()        # installs the package versions recorded in renv.lock
# run analysis/facets.Rmd, then knit analysis/report_AW.Rmd
```

## Read-level plots (wally)

The candidate SVs were inspected at read level with wally (`wally region`), always tumor and normal
in the same image (tumor top, normal bottom).

**Regions** (`analysis/wally_regions.bed`, columns: chrom, start, end, name). The regions were taken
from the PASS calls in `results/tables/{manta,delly}_sv.tsv`:

- translocations and large events (> 1 kb): one window of ±500 bp around **each** breakpoint;
- small deletions and duplications (< 1 kb): one window covering the whole event plus ~200 bp on
  each side;
- the region name encodes event type, chromosome(s), size or breakpoint and caller, e.g.
  `TRA_1_9_bp_chr1_manta`, `DEL_chr18_326bp_delly`.

**Settings** (`scripts/04_wally_plots.sh`):

```bash
wally region -p -R analysis/wally_regions.bed -g Homo_sapiens_assembly38.fasta   -x 2048 -y 4096 AD2881.recal.bam AD2882.recal.bam
```

| Option | Effect |
|---|---|
| `-p` | paired-end view: both reads of a pair are drawn in one row; discordant pairs (wrong distance, orientation or mate on another chromosome) are coloured by type |
| `-R` | one PNG per BED region, named after the region |
| `-x 2048 -y 4096` | image size; the large height ensures that (nearly) all reads are drawn even at ~90x depth |
| tumor, normal BAM | one panel per BAM, in this order |

`scripts/05_wally_translocations.sh` uses the same settings plus `-s 2` (split view) to show both
breakpoints of t(7;16) and t(1;9) side by side in one image.

**How to read the plots:** grey reads are normal pairs; thin coloured ticks are single-base
mismatches (columns present in both samples are germline SNPs); fully coloured reads are discordant
pairs. Discordant pairs occur as background throughout the genome, so a somatic SV shows up as a
cluster of pairs of the same type at the breakpoint in the tumor and not in the normal. The callers'
per-sample read counts (`results/tables/sv_support.tsv`) were used alongside the plots, because a few
supporting reads are hard to judge by eye.

An earlier run without `-p` and with `-y 1024` drew only part of the reads and no discordant-pair
colouring; it was replaced by the settings above (see the critical evaluation in the report).

## References

- Chen X. et al. (2016). Manta: rapid detection of structural variants and indels for germline and
  cancer sequencing applications. *Bioinformatics* 32(8):1220-1222.
- Rausch T. et al. (2012). DELLY: structural variant discovery by integrated paired-end and
  split-read analysis. *Bioinformatics* 28(18):i333-i339.
- Rausch T. wally: visualization of aligned sequencing reads and contigs.
  <https://github.com/tobiasrausch/wally>
- Shen R., Seshan V.E. (2016). FACETS: allele-specific copy number and clonal heterogeneity analysis
  tool for high-throughput DNA sequencing. *Nucleic Acids Research* 44(16):e131.
- Cancer Genome Atlas Network (2015). Comprehensive genomic characterization of head and neck
  squamous cell carcinomas. *Nature* 517:576-582.

## Author

Andri L. Widmer
