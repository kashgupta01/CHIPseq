#!/usr/bin/env nextflow

process BOWTIE2_ALIGN {
    label 'process_high'
    container 'ghcr.io/bf528/bowtie2:latest'

    input:
    tuple val(sample), path(trim_reads)
    path index_dir
    val name

    output:
    tuple val(sample), path('*bam'), emit: bam

    //bowtie2 -p 8 -x $bt2/$name -U  ${trim_reads} | samtools view -bS - > ${sample}.bam
    script:
    """
    bowtie2 -p 8 -x ${index_dir}/${name} -U ${trim_reads} | samtools view -bS - > ${sample}.bam
    """

    stub:
    """
    touch ${sample}.bam
    """
}