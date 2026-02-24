#!/usr/bin/env nextflow

process MULTIBWSUMMARY {
    label 'process_high'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: 'copy'
    
    input:
    val bigwigs

    output:
    path 'bw_all.npz'

    script:
    """
    multiBigwigSummary bins \
        -b ${bigwigs.join(' ')} \
        -o bw_all.npz \
        --binSize 1000 \
    """

    stub:
    """
    touch bw_all.npz
    """
}