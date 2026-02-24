#!/usr/bin/env nextflow

process BEDTOOLS_REMOVE {
    label 'process_medium'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(peaks_bed), path(blacklist_bed)

    output:
    tuple val(sample_id), path("${sample_id}_peaks_filtered.bed")

    script:
    """
    bedtools intersect -v -a ${peaks_bed} -b ${blacklist_bed} > ${sample_id}_peaks_filtered.bed
    """
    
    stub:
    """
    touch ${sample_id}_peaks_filtered.bed
    """
}