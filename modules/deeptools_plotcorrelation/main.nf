#!/usr/bin/env nextflow

process PLOTCORRELATION {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    path bw_matrix 

    output:
    path 'correlation_plot.png'

    script:
    """
    plotCorrelation \
        -in ${bw_matrix} \
        -c pearson \
        --skipZeros \
        --plotTitle "Bigwig Sample Correlation" \
        --whatToPlot heatmap \
        -o correlation_plot.png \
        --plotNumbers
    """
    
    stub:
    """
    touch correlation_plot.png
    """
}






