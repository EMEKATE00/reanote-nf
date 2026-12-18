# reanote-nf

[![CI](https://github.com/EMEKATE00/reanote-nf/actions/workflows/ci.yml/badge.svg)](https://github.com/EMEKATE00/reanote-nf/actions/workflows/ci.yml)
![Nextflow](https://img.shields.io/badge/nextflow-%E2%89%A524.10.0-23aa62)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**Germline short-variant calling following GATK Best Practices, as a Nextflow DSL2 pipeline.**

`reanote-nf` is a Nextflow port of the `full` mode of [ReAnote](https://github.com/EMEKATE00/ReAnote), a Bash pipeline I wrote for portable variant re-annotation. The goal is the same analysis with what Nextflow adds: containers per step, resumable runs, parallelism across samples, execution reports and continuous testing on public data.

> **Status: work in progress.** The pipeline is being built one stage per pull request, so the commit history shows how it grows. Currently implemented: input parsing, configuration, profiles and CI.

## Roadmap

| Stage | Tools | Status |
|---|---|---|
| Input | samplesheet (one row per sample and lane) | ✅ |
| Alignment | BWA-MEM, read groups per lane | ⏳ |
| Pre-processing | MarkDuplicates, BaseRecalibrator + ApplyBQSR (dbSNP, Mills) | ⏳ |
| Variant calling | HaplotypeCaller (GVCF), GenotypeGVCFs | ⏳ |
| Hard filtering | SNP / INDEL filters (QD, MQ, FS, SOR, MQRankSum, ReadPosRankSum) | ⏳ |
| Annotation | VEP (skippable with `--skip_vep`), WhatsHap phasing | ⏳ |
| Tests | `test` profile on public data, run in GitHub Actions | ✅ (input stage) |

## Quick start

Requirements: [Nextflow](https://www.nextflow.io/docs/latest/install.html) ≥ 24.10 (Java 17+) and Docker or Apptainer.

```bash
nextflow run EMEKATE00/reanote-nf -profile test,docker
```

With your own data:

```bash
nextflow run EMEKATE00/reanote-nf -profile docker --input samplesheet.csv --outdir results
```

## Input samplesheet

CSV with a header row; one row per sample **and lane** (lanes of the same sample are merged after alignment, as in ReAnote):

```csv
sample,lane,fastq_1,fastq_2
NA12878,L001,/data/NA12878_L001_R1.fastq.gz,/data/NA12878_L001_R2.fastq.gz
NA12878,L002,/data/NA12878_L002_R1.fastq.gz,/data/NA12878_L002_R2.fastq.gz
```

| Column | Required | Description |
|---|---|---|
| `sample` | yes | Sample name (no spaces); used as `SM` in the read group |
| `lane` | no | Lane identifier; defaults to `L001` |
| `fastq_1`, `fastq_2` | yes | Paired-end FASTQ files (local paths or URLs) |

## Profiles

| Profile | Purpose |
|---|---|
| `docker` | Run each step in its Docker container |
| `apptainer` | Run each step in an Apptainer container (HPC) |
| `test` | Small public dataset (nf-core/test-datasets, 40 kb of human chr22); limits resources to 2 CPUs / 6 GB |

## Outputs

- `pipeline_info/`: Nextflow execution report, timeline and trace

## Test data

The `test` profile uses public data from [nf-core/test-datasets](https://github.com/nf-core/test-datasets) (paired-end reads and a 40 kb region of GRCh38 chr22).

## License

[MIT](LICENSE)
