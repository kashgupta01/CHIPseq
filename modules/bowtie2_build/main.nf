#!/usr/bin/env nextflow

process BOWTIE2_BUILD {
    container 'ghcr.io/bf528/bowtie2:latest'
    label 'process_high'

    input:
    path genome

    output:
    path "bowtie2_index/", emit: index_dir
    val genome.simpleName, emit: name

    script:
    """
    mkdir -p bowtie2_index
    bowtie2-build --threads $task.cpus ${genome} bowtie2_index/${genome.simpleName}
    """

    stub:
    """
    mkdir bowtie2_index
    """
}

