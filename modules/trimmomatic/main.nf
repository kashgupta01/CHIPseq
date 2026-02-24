#!/usr/bin/env nextflow

process TRIM {
    label 'process_medium'
    container 'ghcr.io/bf528/trimmomatic:latest'
    publishDir params.outdir, mode: 'copy'
    
    input:
    tuple val(sample_id), path(reads)
    path adapter_fa

    output:
    tuple val(sample_id), path("${sample_id}_trimmed.fastq.gz"), path("${sample_id}_trim.log")

    script:
    """
    echo "Adapter path inside container: ${adapter_fa}" 
    
    trimmomatic SE -threads ${task.cpus} \
        ${reads} \
        ${sample_id}_trimmed.fastq.gz \
        ILLUMINACLIP:${adapter_fa}:2:30:10 \
        LEADING:3 \
        TRAILING:3 \
        SLIDINGWINDOW:4:15 \
        MINLEN:36 \
        2> ${sample_id}_trim.log

    """
    stub:
    """
    touch ${sample_id}_trim.log
    touch ${sample_id}_trimmed.fastq.gz
    """
}
