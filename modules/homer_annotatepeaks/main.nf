#!/usr/bin/env nextflow

process ANNOTATE {
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple path(filtered_bed), path(genome), path(gtf)

    output:
    path "annotated_peaks.txt"

    script:
    """
    annotatePeaks.pl ${filtered_bed} ${genome} -gtf ${gtf} > annotated_peaks.txt
    """
    
    stub:
    """
    touch annotated_peaks.txt
    """
}



