# Line-by-line code walkthrough — E. coli experiment (DNA/WGS)

A walkthrough of every file and every line. The tools come from the "Mapping II" lectures.

---

## 1. Diagram: how everything connects

```
        00_setup.sh                 01_download.sh
   (creates conda envs)       (downloads reference + reads into data/)
             │                            │
             └──────────────┬─────────────┘
                            ▼
        run_all.sh  ── runs in order ──►  analyses/NN_*/run.sh
                            │
   ┌────────────────────────┼──────────────────────────────────────┐
   ▼                        ▼                                        ▼
 01_fastqc     02_index → 03_align → 04_markduplicates      11_multiqc
 (read QC)     (index)    (bwa-mem2)  (Picard)              (summary report)
                                       │
                          05..10 (QC on top of the BAM from 04):
                          stats, insert_size, gc_bias,
                          complexity, mosdepth, qualimap
```

**Data flow.** Each analysis reads the finished file of the previous one via a
path from `config.sh` (`SORTED_BAM`, `MARKDUP_BAM`, etc.) and writes into its own
`analyses/NN_*/results/`.

---

## 2. The shared "header" of every analysis

The first lines are identical in **every** `analyses/NN_*/run.sh` — explained once:

```bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
```

- `HERE=...` — the absolute path to the script's own folder. `${BASH_SOURCE[0]}` is the path of the current file, `dirname` strips the file name, `cd ... && pwd` turns it into an absolute path.
- `ROOT=...` — the experiment root: from the analysis folder we go up two levels (`analyses/NN/ → ..(analyses) → ..(root)`).
- `source "$ROOT/config.sh"` — loads all variables (paths, threads, links).
- `source "$ROOT/lib/common.sh"` — loads the functions (`log`, `activate_env`, `skip_if_exists`, `fetch`).

Below I don't repeat this header — I just write "header" and move on to the essentials.

---

## 3. `config.sh` — the central configuration

```bash
EXP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
```
- The absolute path to the experiment root (the folder where `config.sh` itself lives).

```bash
THREADS="${THREADS:-4}"
JAVA_MEM="${JAVA_MEM:-4G}"
ENV_MAPPING="${ENV_MAPPING:-mapping}"
ENV_QC="${ENV_QC:-QC_fastq}"
```
- `THREADS` — number of threads; `${THREADS:-4}` = "take it from the environment, otherwise 4".
- `JAVA_MEM` — memory for the Java tools (Picard/Qualimap), 4G by default.
- `ENV_MAPPING` — name of the conda environment with the alignment/BAM tools (`mapping`).
- `ENV_QC` — name of the environment with FastQC/MultiQC (`QC_fastq`).

```bash
DATA_DIR="$EXP_ROOT/data"
ANALYSES="$EXP_ROOT/analyses"
```
- `DATA_DIR` — where input data is downloaded (shared across the experiment).
- `ANALYSES` — the folder with all analyses.

```bash
REF_URL="https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nucleotide&id=U00096.3&rettype=fasta&retmode=text"
REF_FASTA="$DATA_DIR/U00096.fasta"
REF_GFF="$DATA_DIR/U00096.gff"
```
- `REF_URL` — link to the E. coli reference (NCBI efetch, record `U00096.3`, FASTA format).
- `REF_FASTA` — where to save the reference.
- `REF_GFF` — path to the annotation (needed only for `10_qualimap_bamqc`; downloaded automatically in `01_download.sh`).

```bash
SRR="SRR292770"
R1_URL="ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR292/SRR292770/SRR292770_1.fastq.gz"
R2_URL="ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR292/SRR292770/SRR292770_2.fastq.gz"
R1="$DATA_DIR/${SRR}_1.fastq.gz"
R2="$DATA_DIR/${SRR}_2.fastq.gz"
SAMPLE="Ecoli_Sample"
```
- `SRR` — the accession of the raw read set (the "raw material" being analysed).
- `R1_URL` / `R2_URL` — links to the two paired-read files (forward/reverse) on the ENA FTP.
- `R1` / `R2` — where to save the reads locally.
- `SAMPLE` — the sample name; it ends up in the read group of the BAM file.

```bash
RES_FASTQC="$ANALYSES/01_fastqc/results"
RES_INDEX="$ANALYSES/02_index/results"
RES_ALIGN="$ANALYSES/03_align/results"
RES_MARKDUP="$ANALYSES/04_markduplicates/results"
RES_STATS="$ANALYSES/05_samtools_stats/results"
RES_INSERT="$ANALYSES/06_insert_size/results"
RES_GC="$ANALYSES/07_gc_bias/results"
RES_COMPLEXITY="$ANALYSES/08_complexity/results"
RES_COVERAGE="$ANALYSES/09_coverage_mosdepth/results"
RES_BAMQC="$ANALYSES/10_qualimap_bamqc/results"
RES_MULTIQC="$ANALYSES/11_multiqc/results"
```
- For every analysis — the path to its own results folder. That's what "each analysis in its own folder" means.

```bash
REF_INDEX_PREFIX="$RES_INDEX/ecoli_ref"
SORTED_BAM="$RES_ALIGN/ecoli_sorted.bam"
MARKDUP_BAM="$RES_MARKDUP/ecoli_MarkDuplicates.bam"
```
- Named artifacts — the "bridges" between analyses. For example, `MARKDUP_BAM` is created by step 04 and read by steps 05–10.

---

## 4. `lib/common.sh` — shared functions

```bash
set -euo pipefail
```
- Strict shell mode: `-e` — fail on the first error; `-u` — error on an undeclared variable; `-o pipefail` — an error anywhere in a `|` pipe fails the whole command.

```bash
log()  { printf '\033[1;34m[%s]\033[0m %s\n' "$(date +'%H:%M:%S')" "$*" >&2; }
ok()   { printf '\033[1;32m[ OK ]\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;33m[WARN]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[FAIL]\033[0m %s\n' "$*" >&2; exit 1; }
```
- Four printing functions writing to the error stream (`>&2`), each in its own colour (ANSI codes `\033[...m`):
  - `log` — blue, with a timestamp; `ok` — green; `warn` — yellow; `die` — red and `exit 1` (terminates the script).

```bash
activate_env() {
  local env_name="$1"
  command -v conda >/dev/null 2>&1 || die "conda не найден в PATH."
  source "$(conda info --base)/etc/profile.d/conda.sh"
  conda activate "$env_name" || die "Не удалось активировать окружение '$env_name'"
  log "Активировано conda-окружение: $env_name"
}
```
- `local env_name="$1"` — the first function argument = the environment name.
- `command -v conda ... || die` — if conda is not on the PATH, fail with a clear message.
- `source .../conda.sh` — loads the conda hook; without it `conda activate` does not work inside a script.
- `conda activate ... || die` — activate the environment or fail.
- `log ...` — report that it was activated.

```bash
need_tool() { command -v "$1" >/dev/null 2>&1 || die "Нет инструмента: $1"; }
```
- Checks that a tool (e.g. `bwa-mem2`) is on the PATH; otherwise `die`.

```bash
skip_if_exists() {
  if [[ -s "$1" ]]; then ok "Уже готово, пропускаю: $1"; return 0; fi
  return 1
}
```
- `[[ -s "$1" ]]` — the file exists and is non-empty. If so — it prints "skipping" and returns 0 (success → the step can be skipped). Otherwise 1. This is what provides idempotency.

```bash
fetch() {
  local url="$1" out="$2"
  if skip_if_exists "$out"; then return 0; fi
  log "Скачиваю: $url -> $out"
  mkdir -p "$(dirname "$out")"
  wget --continue --tries=3 --timeout=60 -O "$out" "$url" || die "Не удалось скачать: $url"
  ok "Скачано: $out"
}
```
- `url`, `out` — arguments: from where and to where.
- `if skip_if_exists ...` — if the file is already downloaded, do nothing.
- `mkdir -p "$(dirname "$out")"` — create the destination folder.
- `wget --continue` — resume a partial download; `--tries=3` — 3 attempts; `--timeout=60` — timeout; `-O "$out"` — save under this name.

---

## 5. `00_setup.sh` — installing the environments

```bash
#!/usr/bin/env bash
```
- Shebang: run via bash from the PATH.

```bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"
```
- Path to itself + loading the config and functions (`00_setup.sh` lives in the root, so `$HERE`, not `../..`).

```bash
CONDA_BIN="conda"; command -v mamba >/dev/null 2>&1 && CONDA_BIN="mamba"
log "Менеджер окружений: $CONDA_BIN"
```
- `conda` by default; if `mamba` is present (it is faster) — use it.

```bash
create_env() {
  local name="$1" yml="$2"
  if conda env list | awk '{print $1}' | grep -qx "$name"; then
    ok "Окружение '$name' уже есть."
  else
    log "Создаю '$name' из $yml"; "$CONDA_BIN" env create -f "$yml" || die "Не создалось '$name'"
    ok "Создано: $name"
  fi
}
```
- An environment-creation function. `conda env list | awk ... | grep -qx "$name"` — checks whether an environment with this name already exists (`-x` — exact string match). If it exists — skip; if not — `env create -f` from the YAML.

```bash
create_env "$ENV_MAPPING" "$HERE/envs/mapping.yml"
create_env "$ENV_QC"      "$HERE/envs/qc_fastq.yml"
ok "Установка готова. Дальше: bash 01_download.sh"
```
- Create both environments from the `envs/*.yml` files and print a hint about the next step.

---

## 6. `01_download.sh` — downloading the data

```bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"
```
- Header (see above).

```bash
mkdir -p "$DATA_DIR"
fetch "$REF_URL" "$REF_FASTA"
fetch "$R1_URL"  "$R1"
fetch "$R2_URL"  "$R2"
```
- Create `data/`, download the reference and both raw-read files (this is the "raw material for the analysis").

```bash
# GFF annotation for 10_qualimap_bamqc: download the .gff.gz and unpack it.
```
- The GFF annotation is downloaded (GenBank version GCA_000005845.2, seqid `U00096.3`) and unpacked into `$REF_GFF`. With it, step 10 (qualimap) runs; without it, it is skipped with a WARN. A final "data is in place" message follows.

---

## 7. The analyses

### `analyses/01_fastqc/run.sh` — QC of the raw reads
```bash
mkdir -p "$RES_FASTQC"
skip_if_exists "$RES_FASTQC/${SRR}_1_fastqc.zip" && exit 0
activate_env "$ENV_QC"; need_tool fastqc
log "FastQC"
fastqc -t "$THREADS" -o "$RES_FASTQC" "$R1" "$R2"
ok "01_fastqc готов -> $RES_FASTQC"
```
- `mkdir -p "$RES_FASTQC"` — its own results folder.
- `skip_if_exists ... && exit 0` — if the report already exists, exit.
- `activate_env "$ENV_QC"` — turn on the environment with FastQC; `need_tool fastqc` — check it is present.
- `fastqc -t "$THREADS" -o "$RES_FASTQC" "$R1" "$R2"` — QC of the two read files: `-t` threads, `-o` where to put it.

### `analyses/02_index/run.sh` — reference index
```bash
mkdir -p "$RES_INDEX"
skip_if_exists "${REF_INDEX_PREFIX}.bwt.2bit.64" && exit 0
activate_env "$ENV_MAPPING"; need_tool bwa-mem2
log "bwa-mem2 index"
bwa-mem2 index -p "$REF_INDEX_PREFIX" "$REF_FASTA"
ok "02_index готов -> $RES_INDEX"
```
- Checks one of the index files (`.bwt.2bit.64`) — if present, skip.
- `bwa-mem2 index -p "$REF_INDEX_PREFIX" "$REF_FASTA"` — builds a BWT index from the reference; `-p` sets the prefix of the index file names.

### `analyses/03_align/run.sh` — alignment
```bash
mkdir -p "$RES_ALIGN"
skip_if_exists "$SORTED_BAM" && exit 0
activate_env "$ENV_MAPPING"; need_tool bwa-mem2; need_tool samtools
log "bwa-mem2 mem -> samtools sort"
bwa-mem2 mem -M -Y -t "$THREADS" \
  -R "@RG\tID:${SRR}\tSM:${SAMPLE}\tLB:lib1\tPL:ILLUMINA" \
  "$REF_INDEX_PREFIX" "$R1" "$R2" \
  | samtools sort -@ "$THREADS" -o "$SORTED_BAM" -
samtools index "$SORTED_BAM"
ok "03_align готов -> $SORTED_BAM"
```
- `bwa-mem2 mem` — aligns the paired reads to the index:
  - `-M` — mark secondary alignments (Picard compatibility);
  - `-Y` — soft-clip instead of hard-clip;
  - `-t "$THREADS"` — threads;
  - `-R "@RG\t..."` — read group: `ID` (identifier), `SM` (sample), `LB` (library), `PL` (platform). Needed for Picard/GATK.
  - `"$REF_INDEX_PREFIX" "$R1" "$R2"` — the index and the two read files.
- `| samtools sort -@ ... -o "$SORTED_BAM" -` — the bwa output (SAM) is immediately sorted into a coordinate-sorted BAM; `-` = read from standard input (the pipe), so we don't write a bulky SAM to disk.
- `samtools index "$SORTED_BAM"` — build the `.bai` index (needed by many QC tools and IGV).

### `analyses/04_markduplicates/run.sh` — marking duplicates
```bash
mkdir -p "$RES_MARKDUP"
skip_if_exists "$MARKDUP_BAM" && exit 0
activate_env "$ENV_MAPPING"; need_tool picard; need_tool samtools
log "Picard MarkDuplicates"
picard MarkDuplicates I="$SORTED_BAM" O="$MARKDUP_BAM" M="$RES_MARKDUP/dup_metrics.txt"
samtools index "$MARKDUP_BAM"
ok "04_markduplicates готов -> $MARKDUP_BAM"
```
- `picard MarkDuplicates` — finds PCR/optical duplicates and flags them:
  - `I=` — the input sorted BAM (from step 03);
  - `O=` — the output BAM with duplicates flagged;
  - `M=` — a file with duplicate statistics.
- `samtools index` — an index for the output BAM (read by steps 05–10).

### `analyses/05_samtools_stats/run.sh` — basic statistics
```bash
mkdir -p "$RES_STATS"
skip_if_exists "$RES_STATS/samtools.stats" && exit 0
activate_env "$ENV_MAPPING"; need_tool samtools
log "samtools stats"
samtools stats "$MARKDUP_BAM" > "$RES_STATS/samtools.stats"
ok "05_samtools_stats готов -> $RES_STATS"
```
- `samtools stats "$MARKDUP_BAM" > .../samtools.stats` — computes summary statistics over the BAM (number of reads, % mapped, lengths, errors, etc.) and writes them to a file. MultiQC later renders it nicely.

### `analyses/06_insert_size/run.sh` — insert size
```bash
mkdir -p "$RES_INSERT"
skip_if_exists "$RES_INSERT/insert_size_metrics.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool picard
log "Picard CollectInsertSizeMetrics"
picard CollectInsertSizeMetrics \
  I="$MARKDUP_BAM" \
  O="$RES_INSERT/insert_size_metrics.txt" \
  H="$RES_INSERT/insert_size_histogram.pdf"
ok "06_insert_size готов -> $RES_INSERT"
```
- `picard CollectInsertSizeMetrics` — the distribution of the insert length between paired reads:
  - `I=` — the input BAM; `O=` — text metrics; `H=` — a PDF histogram.

### `analyses/07_gc_bias/run.sh` — GC bias
```bash
mkdir -p "$RES_GC"
skip_if_exists "$RES_GC/gc_bias_metrics.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool picard
log "Picard CollectGcBiasMetrics"
picard CollectGcBiasMetrics \
  I="$MARKDUP_BAM" \
  O="$RES_GC/gc_bias_metrics.txt" \
  CHART="$RES_GC/gc_bias_chart.pdf" \
  S="$RES_GC/gc_summary_metrics.txt" \
  R="$REF_FASTA"
ok "07_gc_bias готов -> $RES_GC"
```
- `picard CollectGcBiasMetrics` — how much coverage depends on GC content:
  - `I=` — BAM; `O=` — metrics; `CHART=` — PDF chart; `S=` — summary; `R=` — the reference (needed to know the GC of a region).

### `analyses/08_complexity/run.sh` — library complexity
```bash
mkdir -p "$RES_COMPLEXITY"
skip_if_exists "$RES_COMPLEXITY/complexity_curve.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool preseq
log "preseq lc_extrap"
preseq lc_extrap -pe -seg_len 100000 -B "$MARKDUP_BAM" -o "$RES_COMPLEXITY/complexity_curve.txt" \
  || warn "preseq упал (часто на малой/насыщенной библиотеке) — пропускаю"
ok "08_complexity готов -> $RES_COMPLEXITY"
```
- `preseq lc_extrap` — extrapolates the "saturation curve" (how many new molecules we would see with more sequencing):
  - `-pe` — paired reads; `-seg_len 100000` — segment length; `-B` — the input BAM; `-o` — output.
- `|| warn ...` — if preseq fails (common on poor data), we don't crash the whole pipeline, we warn.

### `analyses/09_coverage_mosdepth/run.sh` — coverage
```bash
mkdir -p "$RES_COVERAGE"
skip_if_exists "$RES_COVERAGE/ecoli.mosdepth.summary.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool mosdepth
log "mosdepth"
( cd "$RES_COVERAGE" && mosdepth -n --fast-mode -F 1024 ecoli "$MARKDUP_BAM" )
ok "09_coverage_mosdepth готов -> $RES_COVERAGE"
```
- `( cd "$RES_COVERAGE" && mosdepth ... )` — the parentheses are a subshell: we temporarily move into the results folder, because mosdepth writes files by prefix into the current folder.
- `mosdepth -n --fast-mode -F 1024 ecoli "$MARKDUP_BAM"`:
  - `-n` — do not write per-base coverage (summary only, faster);
  - `--fast-mode` — accelerated mode;
  - `-F 1024` — ignore reads with flag 1024 (duplicates);
  - `ecoli` — the output-file prefix; then the input BAM.

### `analyses/10_qualimap_bamqc/run.sh` — Qualimap (needs a GFF)
```bash
mkdir -p "$RES_BAMQC"
if [[ ! -s "$REF_GFF" ]]; then warn "Нет $REF_GFF — пропускаю qualimap bamqc"; exit 0; fi
skip_if_exists "$RES_BAMQC/qualimapReport.html" && exit 0
activate_env "$ENV_MAPPING"; need_tool qualimap
log "Qualimap bamqc"
qualimap bamqc -bam "$MARKDUP_BAM" -gff "$REF_GFF" \
  -outdir "$RES_BAMQC" --java-mem-size="$JAVA_MEM" -c
ok "10_qualimap_bamqc готов -> $RES_BAMQC"
```
- `if [[ ! -s "$REF_GFF" ]] ...` — no annotation → exit cleanly (this analysis is optional).
- `qualimap bamqc` — a detailed QC report over the BAM:
  - `-bam` — input; `-gff` — annotation (to count coverage per feature);
  - `-outdir` — the report folder; `--java-mem-size` — memory; `-c` — draw per-chromosome plots.

### `analyses/11_multiqc/run.sh` — the summary report
```bash
mkdir -p "$RES_MULTIQC"
activate_env "$ENV_QC"; need_tool multiqc
log "MultiQC по $ANALYSES (кроме самого 11_multiqc)"
multiqc --force -o "$RES_MULTIQC" -n multiqc_report \
  --ignore "$RES_MULTIQC" "$ANALYSES"
ok "11_multiqc готов -> $RES_MULTIQC/multiqc_report.html"
```
- `multiqc` — walks the analysis folders, finds the reports of all the tools and assembles a single HTML:
  - `--force` — overwrite an old one; `-o` — where; `-n` — the report name;
  - `--ignore "$RES_MULTIQC"` — do not scan its own folder (to avoid a loop);
  - `"$ANALYSES"` — what to scan (all analyses).

---

## 8. `run_all.sh` — the orchestrator

```bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"
```
- Header.

```bash
if [[ "${SKIP_SETUP:-0}" != "1" ]]; then bash "$HERE/00_setup.sh"; fi
bash "$HERE/01_download.sh"
```
- If `SKIP_SETUP=1` is not set — first install the environments. Then download the data.

```bash
for step in "$ANALYSES"/[0-9]*/run.sh; do
  log "### Анализ: $(basename "$(dirname "$step")")"
  bash "$step"
done
```
- Iterate over all `analyses/NN_*/run.sh` (the `[0-9]*` glob + name sorting guarantees the order 01, 02, …). For each, print the folder name and run it.

```bash
ok "Эксперимент E. coli завершён. Отчёт: $RES_MULTIQC/multiqc_report.html"
```
- A final message with the path to the report.

---

## 9. `ssh/run_remote.sh` — running on a server

```bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
```
- Strict mode. `$HERE` — the experiment root (the script lives in `ssh/`, hence `/..`).

```bash
REMOTE="${REMOTE:?Задай REMOTE=user@host}"
REMOTE_DIR="${REMOTE_DIR:-~/wd/ecoli_dna}"
SSH_OPTS="${SSH_OPTS:--o ServerAliveInterval=60}"
MODE="${1:-run}"
```
- `REMOTE` — required (`:?` = fail if not set). `REMOTE_DIR` — the path on the server. `SSH_OPTS` — keep the connection alive (ping every 60s). `MODE` — the first argument (`run` by default).

```bash
log() { printf '\033[1;34m[remote]\033[0m %s\n' "$*"; }
```
- A local logging function (this script does not source `common.sh`).

```bash
sync_up() {
  log "rsync -> $REMOTE:$REMOTE_DIR"
  rsync -avz --delete --exclude 'data/' --exclude '*/results/' --exclude '.git/' \
    -e "ssh $SSH_OPTS" "$HERE/" "$REMOTE:$REMOTE_DIR/"
}
```
- Uploads the code to the server: `-a` archive, `-v` verbose, `-z` with compression; `--delete` — remove on the server what is not present locally; `--exclude` — do not send data, results, or `.git`; `-e "ssh ..."` — the transport.

```bash
pull_results() {
  log "Забираю results/ и отчёты"
  mkdir -p "$HERE/_results_from_server"
  rsync -avz -e "ssh $SSH_OPTS" \
    --include '*/' --include 'results/***' --exclude '*' \
    "$REMOTE:$REMOTE_DIR/analyses/" "$HERE/_results_from_server/"
}
```
- Pulls back only the `results/` folders: `--include '*/'` (descend into subfolders), `--include 'results/***'` (take everything inside results), `--exclude '*'` (take nothing else).

```bash
case "$MODE" in
  --sync-only)    sync_up ;;
  --pull-results) pull_results ;;
  run) sync_up
       log "Запуск в tmux-сессии 'ecoli' на сервере"
       ssh $SSH_OPTS "$REMOTE" \
         "cd $REMOTE_DIR && tmux new-session -d -s ecoli 'bash run_all.sh 2>&1 | tee run.log'" \
       && log "Прогресс: ssh $REMOTE 'tmux attach -t ecoli'  или  tail -f $REMOTE_DIR/run.log" ;;
  *) echo "Режимы: run | --sync-only | --pull-results"; exit 1 ;;
esac
```
- Mode selection:
  - `--sync-only` — only upload; `--pull-results` — only fetch back;
  - `run` — upload and run `run_all.sh` on the server inside **tmux** (`-d` in the background, `-s ecoli` the session name), `2>&1 | tee run.log` — all output both to the screen and to the log. Survives an SSH disconnect.
  - `*` — an unknown mode, a hint and exit.
