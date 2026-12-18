/*
 * Main workflow. Steps are added incrementally, one stage per pull request:
 *   1. Alignment               (BWA-MEM)                      -- planned
 *   2. Pre-processing          (MarkDuplicates, BQSR)         -- planned
 *   3. Variant calling         (HaplotypeCaller GVCF, GenotypeGVCFs) -- planned
 *   4. Hard filtering          (SNP / INDEL filters)          -- planned
 *   5. Annotation              (VEP, optional WhatsHap)       -- planned
 */

workflow REANOTE {
    take:
    ch_reads // channel: [ val(meta), [ path(fastq_1), path(fastq_2) ] ]

    main:
    ch_reads
        .map { meta, reads -> "Sample ${meta.sample} | lane ${meta.lane} | ${reads*.name.join(' + ')}" }
        .view()

    emit:
    reads = ch_reads
}
