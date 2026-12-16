// Задаю параметры по умолчанию
params.samplesheet = "samplesheet.csv"
params.reference = "reference.fa"
params.results_dir = "results"
params.min_mapq = 20

// Задаю процессы пайплайна
// Проверяю качество чтений в каждом FASTQ-файле и получаю отдельный отчёт
process fastqc {
    publishDir "${params.results_dir}/fastqc", mode: 'copy'
    input:
    path read_file
    output:
    path "*_fastqc.{zip,html}"
    script:
    "fastqc -q \"$read_file\""
}

// Объединяю все отчёты FastQC в один общий отчёт MultiQC
process multiqc {
    publishDir "${params.results_dir}/multiqc", mode: 'copy'
    input:
    path reports
    output:
    path "multiqc_report.html"
    script:
    "multiqc ."
}

// Строю индекс референса один раз для всех образцов
process build_index {
    publishDir params.results_dir, mode: 'copy'
    input:
    path reference
    output:
    path "index"
    script:
    """
    mkdir index
    cp "$reference" index/ref.fa
    bwa-mem2 index index/ref.fa
    """
}

// Выравниваю парные чтения на референс и сохраняю результат в отсортированный BAM
process align {
    publishDir "${params.results_dir}/bam", mode: 'copy'
    input:
    tuple val(sample), path(r1), path(r2)
    path genome
    output:
    tuple val(sample), path("${sample}.bam")
    script:
    """
    bwa-mem2 mem $genome/ref.fa "$r1" "$r2" | samtools sort -o ${sample}.bam
    """
}

// Оставляю выравнивания с MAPQ не ниже заданного порога и создаю индекс BAM
process filter_bam {
    publishDir "${params.results_dir}/filtered", mode: 'copy'
    input:
    tuple val(sample), path(bam)
    output:
    path "${sample}.filtered.bam"
    path "${sample}.filtered.bam.bai"
    script:
    """
    samtools view -b -q ${params.min_mapq} -o ${sample}.filtered.bam "$bam"
    samtools index ${sample}.filtered.bam
    """
}

// Читаю таблицу образцов и связываю процессы между собой
workflow {
    samples = Channel.fromPath(params.samplesheet, checkIfExists: true)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample, file(row.r1), file(row.r2)) }
    reads = samples.flatMap { sample, r1, r2 -> [r1, r2] }
    reports = fastqc(reads)
    multiqc(reports.collect())
    genome = build_index(file(params.reference))
    bams = align(samples, genome)
    filter_bam(bams)
}
