#!/usr/bin/env nextflow

process FINDPEAKS {
    label 'process_high'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(rep_id), path(ip_tagdir), path(control_tagdir)

    output:
    tuple val(rep_id), path("${rep_id}_peaks.txt")

    script:
    """
    findPeaks ${ip_tagdir} -style factor -i ${control_tagdir} > ${rep_id}_peaks.txt
    """

    stub:
    """
    touch ${rep_id}_peaks.txt
    """
}


