#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_high'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    path peaks_bed

    output:
    path "motifs/", type:'dir'

    script:
    """
    mkdir -p motifs
    findMotifsGenome.pl repr_peaks_filtered.bed hg38 motifs -fasta /projectnb/.../GRCh38.primary_assembly.genome.fa -size 2000
    """   

    stub:
    """
    mkdir motifs
    """
}


