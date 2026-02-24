#!/usr/bin/env nextflow

process SAMTOOLS_FLAGSTAT {
    label 'process_medium'
    container 'ghcr.io/bf528/samtools:latest'

    input:
    tuple val(sample_id), path(bam)

    output:
    tuple val(sample_id), path("${sample_id}_flagstat.txt")

    script:
    """
    samtools flagstat ${bam} > ${sample_id}_flagstat.txt
    """
    
    stub:
    """
    touch ${sample_id}_flagstat.txt
    """
}