# Эксперимент: E. coli — ДНК / WGS

Самодостаточный пайплайн картирования (bwa-mem2) с полным QC. **Эта папка —
отдельный репозиторий**: `git init` прямо здесь.

## Структура

```
ecoli_dna/
├── config.sh            # все параметры (данные, потоки, пути результатов)
├── lib/common.sh        # общие функции
├── envs/                # conda-окружения (mapping, QC_fastq)
├── 00_setup.sh          # создать окружения
├── 01_download.sh       # скачать референс + риды в data/
├── data/                # входные данные (создаётся при скачивании)
├── analyses/            # КАЖДЫЙ анализ — своя папка со своим results/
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
├── run_all.sh           # весь эксперимент по порядку
└── ssh/run_remote.sh    # запуск на удалённом сервере
```

## Запуск

```bash
bash run_all.sh                       # всё: setup → download → все анализы → multiqc
# или по шагам:
bash 00_setup.sh
bash 01_download.sh
bash analyses/03_align/run.sh         # любой анализ отдельно
bash analyses/11_multiqc/run.sh
```

На сервере: `REMOTE=prep07@biocalc.site bash ssh/run_remote.sh`

## Зависимости между анализами

Каждый анализ пишет в свою `results/`, следующий читает именованный артефакт из
предыдущего (пути заданы в `config.sh`): `02_index` → `03_align` →
`04_markduplicates` → (05–10 QC читают BAM из 04) → `11_multiqc` собирает всё.

## Результаты

Полные результаты (BAM, отчёты) не хранятся в репозитории — воспроизводятся
запуском пайплайна. Ключевые сводные отчёты — в [`showcase/`](showcase/):

- `multiqc_report.html` — единый QC-отчёт по всем 11 шагам;
- `samtools_stats.txt` — статистика выравнивания;
- `mosdepth_summary.txt` — сводка по покрытию.

## Аннотация

`data/U00096.gff` (нужна для `10_qualimap_bamqc`) скачивается **автоматически**
в `01_download.sh` — GenBank-версия GCA_000005845.2, seqid `U00096.3`.
