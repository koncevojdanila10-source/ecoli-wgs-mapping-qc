# =============================================================================
# config.sh — конфигурация эксперимента E. coli (ДНК / WGS).
# Самодостаточный: этот каталог = отдельный git-репозиторий.
# Все параметры — здесь. Каждый анализ пишет результат в СВОЮ папку.
# =============================================================================
EXP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Общее ------------------------------------------------------------------
THREADS="${THREADS:-4}"
JAVA_MEM="${JAVA_MEM:-4G}"
ENV_MAPPING="${ENV_MAPPING:-mapping}"   # bwa-mem2, samtools, picard, mosdepth, preseq, qualimap
ENV_QC="${ENV_QC:-QC_fastq}"            # fastqc, multiqc

# --- Каталоги ---------------------------------------------------------------
DATA_DIR="$EXP_ROOT/data"               # общие входные данные эксперимента
ANALYSES="$EXP_ROOT/analyses"           # каждый анализ — своя подпапка с results/

# --- Входные данные ---------------------------------------------------------
REF_URL="https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nucleotide&id=U00096.3&rettype=fasta&retmode=text"
REF_FASTA="$DATA_DIR/U00096.fasta"
REF_GFF="$DATA_DIR/U00096.gff"          # аннотация для qualimap bamqc
# GFF из GenBank-сборки GCA_000005845.2 — её seqid = U00096.3, совпадает с
# заголовком референса (иначе qualimap не сопоставит гены с BAM). Файл .gff.gz,
# распаковывается в 01_download.sh.
REF_GFF_URL="https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/000/005/845/GCA_000005845.2_ASM584v2/GCA_000005845.2_ASM584v2_genomic.gff.gz"
SRR="SRR292770"
R1_URL="ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR292/SRR292770/SRR292770_1.fastq.gz"
R2_URL="ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR292/SRR292770/SRR292770_2.fastq.gz"
R1="$DATA_DIR/${SRR}_1.fastq.gz"
R2="$DATA_DIR/${SRR}_2.fastq.gz"
SAMPLE="Ecoli_Sample"

# --- Папки результатов КАЖДОГО анализа (каждый — отдельно) ------------------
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

# --- Именованные артефакты (кросс-ссылки между анализами) -------------------
REF_INDEX_PREFIX="$RES_INDEX/ecoli_ref"
SORTED_BAM="$RES_ALIGN/ecoli_sorted.bam"
MARKDUP_BAM="$RES_MARKDUP/ecoli_MarkDuplicates.bam"
