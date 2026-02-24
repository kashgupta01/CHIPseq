#!/usr/bin/env nextflow

process MULTIQC {
    label 'process_low'
    container 'ghcr.io/bf528/multiqc:latest'
    publishDir params.outdir, mode: 'copy'
    
    input:
    path(qc_files), stageAs: "*"

    output:
    path 'multiqc_report.html', emit: report

    script:
    """
    multiqc -f .
    """
    
    stub:
    """
    touch multiqc_report.html
    """
}