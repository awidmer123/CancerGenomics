## Structure

CancerGenomics/
├── README.md
├── scripts/
│   ├── 01_manta.slurm
│   ├── 02_delly.slurm
│   ├── 03_filter_compare.sh
│   └── 04_wally_plots.sh
├── analysis/
│   └── facets.Rmd
├── results/        # nur kleine Dateien: gefilterte VCFs, Tabellen
├── figures/
└── .gitignore      # BAMs, Pileups, runDirs ausschliessen