## Structure

CancerGenomics/ \
├── README.md \
├── scripts/ \
│   ├── 01_manta.slurm \
│   ├── 02_delly.slurm \
│   ├── 03_filter_compare.sh \
│   └── 04_wally_plots.sh
├── analysis/
│   └── facets.Rmd
├── results/        # nur kleine Dateien: gefilterte VCFs, Tabellen
├── figures/
└── .gitignore      # BAMs, Pileups, runDirs ausschliessen

## Data

The data is available in  /data/courses/cancergenomics/2026/bam/

    Tumor samples:
    AD2881.recal.bai
    AD2881.recal.bam

    Control samples:
    AD2882.recal.bai
    AD2882.recal.bam
