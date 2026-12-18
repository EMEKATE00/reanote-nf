#!/usr/bin/env nextflow
/*
 * reanote-nf
 * Germline short-variant calling following GATK Best Practices.
 * Nextflow port of the `full` mode of ReAnote: https://github.com/EMEKATE00/ReAnote
 */

include { REANOTE } from './workflows/reanote'

/*
 * Parse the samplesheet (CSV with header: sample,lane,fastq_1,fastq_2).
 * One row per sample and lane; `lane` is optional (defaults to L001).
 * Emits: [ meta, [ fastq_1, fastq_2 ] ] with meta = [ id, sample, lane, read_group ]
 */
def parseSamplesheet(samplesheet) {
    def required = ['sample', 'fastq_1', 'fastq_2']
    return channel
        .fromPath(samplesheet, checkIfExists: true)
        .splitCsv(header: true, strip: true)
        .map { row ->
            def missing = required.findAll { col -> !row[col] }
            if (missing) {
                error("Samplesheet row is missing ${missing.join(', ')}: ${row}")
            }
            if (row.sample =~ /\s/) {
                error("Sample names cannot contain spaces: '${row.sample}'")
            }
            def lane = row.lane ?: 'L001'
            def meta = [
                id        : "${row.sample}_${lane}",
                sample    : row.sample,
                lane      : lane,
                // Read group, as in ReAnote phase1 (one RG per lane, platform ILLUMINA)
                read_group: "@RG\\tID:${row.sample}.${lane}\\tSM:${row.sample}\\tLB:${row.sample}\\tPL:ILLUMINA\\tPU:${lane}",
            ]
            def reads = [file(row.fastq_1, checkIfExists: true), file(row.fastq_2, checkIfExists: true)]
            [meta, reads]
        }
}

workflow {
    if (!params.input) {
        error("Please provide a samplesheet with --input (see README.md)")
    }

    log.info """
        reanote-nf ${workflow.manifest.version}
        ==================================
        input  : ${params.input}
        outdir : ${params.outdir}
        """.stripIndent()

    REANOTE(parseSamplesheet(params.input))
}
