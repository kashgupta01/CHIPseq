// Include your modules here
include {FASTQC} from './modules/fastqc'
include {TRIM} from './modules/trimmomatic'
include {BOWTIE2_BUILD} from './modules/bowtie2_build'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {MULTIQC} from './modules/multiqc'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include {SAMTOOLS_SORT} from './modules/samtools_sort'
include {SAMTOOLS_IDX} from './modules/samtools_idx'
include {BAMCOVERAGE} from './modules/deeptools_bamcoverage'
include {MULTIBWSUMMARY} from './modules/deeptools_multibwsummary'
include {PLOTCORRELATION} from './modules/deeptools_plotcorrelation'
include {TAGDIR} from './modules/homer_maketagdir'
include {FINDPEAKS} from './modules/homer_findpeaks'
include {POS2BED} from './modules/homer_pos2bed'
include {BEDTOOLS_INTERSECT} from './modules/bedtools_intersect'
include {BEDTOOLS_REMOVE} from './modules/bedtools_remove'
include {ANNOTATE} from './modules/homer_annotatepeaks'
include {COMPUTEMATRIX} from './modules/deeptools_computematrix'
include {PLOTPROFILE} from './modules/deeptools_plotprofile'
include {FIND_MOTIFS_GENOME} from './modules/homer_findmotifsgenome'

workflow {
    //Here we construct the initial channels we need
    Channel.fromPath(params.samplesheet)
    | splitCsv( header: true )
    | map{ row -> tuple(row.name, file(row.path)) }
    | set { read_ch }
    

    //Week 1

    //Process the files and trim using the adapters 
    FASTQC(read_ch) 
    adapter_ch = Channel.fromPath(params.adapter_fa)
    TRIM(read_ch.map { name, reads -> tuple(name, reads) }, adapter_ch.first())

    //Build the alignment using the reference genome 
    BOWTIE2_BUILD(params.genome)
    BOWTIE2_ALIGN(TRIM.out.map{ name, reads, log -> tuple(name, reads) }, BOWTIE2_BUILD.out)
    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out)
    SAMTOOLS_SORT(BOWTIE2_ALIGN.out)
    SAMTOOLS_IDX(SAMTOOLS_SORT.out)

    //Get the logs and outputs of FASTQC, TRIM and FLATSTATS for multiqc 
    fastqc_logs = FASTQC.out.zip.map{ id, zip -> zip }
    trim_logs = TRIM.out.map{ id, trimmed, log -> log }
    flagstats = SAMTOOLS_FLAGSTAT.out.map{ id, stats -> stats }

    //Channel to combine log info 
    qc_ch = fastqc_logs
        .mix(trim_logs)
        .mix(flagstats)
    
    MULTIQC(qc_ch)
    
    BAMCOVERAGE(
        SAMTOOLS_IDX.out.map { sample_id, bam, bai -> tuple(sample_id, bam, bai) }
    )

    //Week 2 
    
    //Output the summary, plot and tags for the samples
    MULTIBWSUMMARY(BAMCOVERAGE.out.map{ id, bw -> bw }.collect())
    
    PLOTCORRELATION(MULTIBWSUMMARY.out)

    TAGDIR(SAMTOOLS_IDX.out.map { id, bam, bai -> tuple(id, bam, bai) })

    
    ip_tags = TAGDIR.out.filter { id, dir -> id.startsWith("IP") }
    control_tags = TAGDIR.out.filter { id, dir -> id.startsWith("INPUT") }
    
    // Clean the IDs to extract the replicate name (remove prefix and "_tags" suffix)
    ip_tags_clean = ip_tags.map { id, dir -> 
        def rep = id.replaceFirst(/^IP_/, '').replaceAll(/_tags$/, '')
        tuple(rep, dir) 
    }
    
    control_tags_clean = control_tags.map { id, dir -> 
        def rep = id.replaceFirst(/^INPUT_/, '').replaceAll(/_tags$/, '')
        tuple(rep, dir)
    }

    // Join by replicate name
    paired_tags = ip_tags_clean.join(control_tags_clean)
        .map { rep, ip_dir, control_dir -> tuple(rep, ip_dir, control_dir) }

    FINDPEAKS(paired_tags)

    POS2BED(FINDPEAKS.out)
    //POS2BED.out.view()

    //Extract just the paths
    rep1_bed = POS2BED.out.filter { id, bed -> id.startsWith("rep1") }.map { it[1] }
    rep2_bed = POS2BED.out.filter { id, bed -> id.startsWith("rep2") }.map { it[1] }

    //Combine them into a single tuple channel
    rep_bed_pairs = rep1_bed.combine(rep2_bed) 
    .map { r1, r2 -> tuple(r1, r2) }  

    BEDTOOLS_INTERSECT(rep_bed_pairs)

    BEDTOOLS_REMOVE(BEDTOOLS_INTERSECT.out.map { peaks -> tuple('repr', peaks, file(params.blacklist)) })
    BEDTOOLS_REMOVE.out.view()

    ANNOTATE(BEDTOOLS_REMOVE.out.map { sample_id, bed_path -> tuple(bed_path, file(params.genome), file(params.gtf)) })

    //Week 3 
    //Filter the bigwigs 
    ip_bigwigs = BAMCOVERAGE.out
        .filter { id, bw -> id.toLowerCase().contains("ip") }
        .map { id, bw -> tuple(id, bw, file(params.ucsc_genes)) }

    
    COMPUTEMATRIX(ip_bigwigs)

    //plot profiles from matrices
    PLOTPROFILE(COMPUTEMATRIX.out)

    //motif analysis on the reproducible filtered peaks produced by BEDTOOLS_REMOVE
    FIND_MOTIFS_GENOME(BEDTOOLS_REMOVE.out.map { sample_id, bed_path -> bed_path })

}