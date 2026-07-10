# Experiment: E. coli — DNA / WGS

A self-contained read-mapping pipeline (bwa-mem2) with full QC. **This folder
is a standalone repository** — run `git init` right here.

## Structure

```
ecoli_dna/
├── config.sh            # all parameters (data, threads, result paths)
├── lib/common.sh        # shared functions
├── envs/                # conda environments (mapping, QC_fastq)
├── 00_setup.sh          # create the environments
├── 01_download.sh       # download reference + reads into data/
├── data/                # input data (created on download)
├── analyses/            # EACH analysis has its own folder with its own results/
│   ├── 01_fastqc/
│   ├── 02_index/
│   ├── 03_align/
│   ├── 04_markduplicates/
│   ├── 05_samtools_stats/
│   ├── 06_insert_size/
│   ├── 07_gc_bias/
│   ├── 08_complexity/
│   ├── 09_coverage_mosdepth/
│   ├── 10_qualimap_bamqc/
│   └── 11_multiqc/
├── run_all.sh           # the whole experiment in order
└── ssh/run_remote.sh    # run on a remote server
```

## Running

```bash
bash run_all.sh                       # everything: setup → download → all analyses → multiqc
# or step by step:
bash 00_setup.sh
bash 01_download.sh
bash analyses/03_align/run.sh         # any single analysis on its own
bash analyses/11_multiqc/run.sh
```

On a server: `REMOTE=prep07@biocalc.site bash ssh/run_remote.sh`

## Dependencies between analyses

Each analysis writes to its own `results/`, and the next one reads a named
artifact from the previous (paths are defined in `config.sh`): `02_index` →
`03_align` → `04_markduplicates` → (05–10 QC read the BAM from 04) →
`11_multiqc` aggregates everything.

## Results

Full results (BAM files, reports) are not stored in the repository — they are
reproduced by running the pipeline. Key summary reports are in
[`showcase/`](showcase/):

- `multiqc_report.html` — a single QC report covering all 11 steps;
- `samtools_stats.txt` — alignment statistics;
- `mosdepth_summary.txt` — coverage summary.

## Annotation

`data/U00096.gff` (needed for `10_qualimap_bamqc`) is downloaded
**automatically** in `01_download.sh` — the GenBank version GCA_000005845.2,
seqid `U00096.3`.
