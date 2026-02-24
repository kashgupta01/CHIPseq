#!/usr/bin/env nextflow

process SAMTOOLS_IDX {
    label 'process_high'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(sorted_bam)

    output:
    tuple val(sample_id), path(sorted_bam), path("${sorted_bam}.bai")

    script:
    """
    samtools index --threads $task.cpus $sorted_bam
    """


    stub:
    """
    touch ${sample_id}.sorted.bam.bai
    """
}