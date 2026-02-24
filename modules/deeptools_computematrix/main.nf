#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    label 'process_high'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: 'copy'

    input: 
    tuple val(sample_id), path(bigwig), path(genes_bed)

    output:
    tuple val(sample_id), path("${sample_id}_matrix.gz")

    script: 
    """
    computeMatrix scale-regions \
        -S ${bigwig} \
        -R ${genes_bed} \
        --beforeRegionStartLength 2000 \
        --afterRegionStartLength 2000 \
        --regionBodyLength 5000 \
        --skipZeros \
        -o ${sample_id}_matrix.gz
    """
    stub:
    """
    touch ${sample_id}_matrix.gz
    """
}