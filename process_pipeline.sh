#!/bin/bash

# Script de processamento de reads FASTQ
# Processa ficheiros da pasta raw_data/fastq/ para results/

set -eo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Parâmetros de processamento
THREADS=4
USER_NAME="${1:-$(whoami)}"
QUALITY_THRESHOLD="${2:-20}"
MIN_LENGTH="${3:-50}"
ORGANELLE_TYPE="${4:-animal_mt}"
MAX_READS="${5:-100000}"
REF_GENOME="${7:-""}"

# Diretório base do projeto
PROJECT_DIR="$(pwd)"

# Diretórios
FASTQ_DIR="${6:-${PROJECT_DIR}/raw_data/fastq}"
RAW_DATA="${FASTQ_DIR}"
TRIMMED="${PROJECT_DIR}/results/trimmed"
FASTQC="${PROJECT_DIR}/results/fastqc"  
QC_REPORTS="${PROJECT_DIR}/results/qc_reports"
LOGS="${PROJECT_DIR}/logs"


# Função para logging
log_msg() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "${LOGS}/processing.log"
}

log_error() {
    echo -e "${RED}[$(date '+%Y-%m-%d %H:%M:%S')] ERRO:${NC} $1" | tee -a "${LOGS}/processing.log"
}

log_warn() {
    echo -e "${YELLOW}[$(date '+%Y-%m-%d %H:%M:%S')] AVISO:${NC} $1" | tee -a "${LOGS}/processing.log"
}

# Verificar se os diretórios existem
check_directories() {
    log_msg "A verificar estrutura de diretórios..."
    
    if [ ! -d "${RAW_DATA}" ]; then
        log_error "Diretório ${RAW_DATA} não encontrado!"
        exit 1
    fi
    
    # Criar diretórios de output se não existirem
    mkdir -p "${TRIMMED}" "${FASTQC}" "${QC_REPORTS}" "${LOGS}"
    log_msg "Diretórios de output criados/verificados"
}


# Processar ficheiros paired-end
process_paired_end() {
    local r1=$1
    local r2=$2
    local base=$(basename "${r1}" _R1.fastq.gz)
    base=${base%_R1.fastq}
    
    log_msg "A processar paired-end: ${base}"
    
    # Processar com fastp (faz trimming + QC num único passo)
    fastp \
        --thread ${THREADS} \
        --in1 "${r1}" \
        --in2 "${r2}" \
        --out1 "${TRIMMED}/${base}_R1_trimmed.fastq.gz" \
        --out2 "${TRIMMED}/${base}_R2_trimmed.fastq.gz" \
        --html "${FASTQC}/${base}_fastp.html" \
        --json "${FASTQC}/${base}_fastp.json" \
        --qualified_quality_phred ${QUALITY_THRESHOLD} \
        --length_required ${MIN_LENGTH} \
        --detect_adapter_for_pe \
        --correction \
        --overrepresentation_analysis \
        2>&1 | tee -a "${LOGS}/${base}_fastp.log"
    
    log_msg "Processamento de ${base} concluído"
}


get_organelle_analysis() {
    log_msg "=========================================="
    log_msg "Iniciando análise GetOrganelle"
    log_msg "=========================================="

    local GO_OUT="${PROJECT_DIR}/results/aligned"
    mkdir -p "${GO_OUT}"

    # Procurar reads trimmed emparelhados
    shopt -s nullglob
    local trimmed_R1=("${TRIMMED}"/*_R1_trimmed.fastq.gz)
    shopt -u nullglob

    if [ ${#trimmed_R1[@]} -eq 0 ]; then
        log_warn "Nenhum ficheiro trimmed encontrado em ${TRIMMED}. A saltar GetOrganelle."
        return
    fi

    for r1 in "${trimmed_R1[@]}"; do
        local r2="${r1/_R1/_R2}"

        if [ ! -f "${r2}" ]; then
            log_warn "Falta o ficheiro R2 correspondente a ${r1}. A saltar."
            continue
        fi

        local base=$(basename "${r1}" _R1_trimmed.fastq.gz)
        local sample_out="${GO_OUT}/${base}"

        log_msg "A correr GetOrganelle para: ${base}"

          if [ -n "$REF_GENOME" ]; then
            # Genoma de referência personalizado
            get_organelle_from_reads.py \
                -1 "$r1" \
                -2 "$r2" \
                -o "$sample_out" \
                -t ${THREADS} \
                -F "$ORGANELLE_TYPE" \
                -s "$REF_GENOME" \
                --max-reads "$MAX_READS" \
                --overwrite \
                > "${LOGS}/${base}_getorganelle.log" 2>&1
        else
            # Usar preset
            get_organelle_from_reads.py \
                -1 "$r1" \
                -2 "$r2" \
                -o "$sample_out" \
                -t ${THREADS} \
                -F "$ORGANELLE_TYPE" \
                --max-reads "$MAX_READS" \
                --overwrite \
                > "${LOGS}/${base}_getorganelle.log" 2>&1
        fi
        log_msg "GetOrganelle concluído para ${base}. Saída: ${sample_out}"
    done

    log_msg "Análises GetOrganelle concluídas!"
}


# Gerar relatório de QC
generate_qc_report() {
    log_msg "A gerar relatório consolidado com MultiQC..."
    
    # MultiQC agrega todos os relatórios JSON do fastp
    multiqc "${FASTQC}" -o "${QC_REPORTS}" -n qc_report_$(date '+%Y%m%d_%H%M%S') \
        2>&1 | tee -a "${LOGS}/multiqc.log"
    
    local report="${QC_REPORTS}/qc_summary_$(date '+%Y%m%d_%H%M%S').txt"
    
    {
        echo "=========================================="
        echo "Relatório de Controlo de Qualidade"
        echo "Data: $(date)"
        echo "=========================================="
        echo ""
        echo "Ficheiros processados:"
        ls -lh "${TRIMMED}"
        echo ""
        echo "Relatórios fastp gerados:"
        ls -lh "${FASTQC}"/*.html
        echo ""
        echo "Relatório MultiQC gerado em: ${QC_REPORTS}"
    } > "${report}"
    
    log_msg "Relatórios guardados em: ${QC_REPORTS}"
}

# Função principal
main() {
    
    check_directories

    log_msg "=========================================="
    log_msg "Iniciando processamento de reads FASTQ"
    log_msg "=========================================="

    
    # Load Conda functions
    source /home/fc59662/miniconda3/etc/profile.d/conda.sh

    # Activate fastp environment
    conda activate tools_qc

    # Contar ficheiros
    local total_files=$(find "${RAW_DATA}" -name "*.fastq.gz*" | wc -l)
    log_msg "Encontrados ${total_files} ficheiros FASTQ"
    
    # Detectar e processar paired-end reads
    local processed=0
    for r1 in "${RAW_DATA}"/*_R1.fastq.gz* "${RAW_DATA}"/*_R1_001.fastq.gz*; do
        [ -f "${r1}" ] || continue
        
        # Encontrar o par R2
        local r2="${r1/_R1/_R2}"
        
        if [ -f "${r2}" ]; then
            process_paired_end "${r1}" "${r2}"
            ((processed+=2))
        fi
    done
    
    # Load Conda functions

    # Activate fastp environment
    conda deactivate
    conda activate organelles

    get_organelle_analysis

    conda deactivate
    conda activate multiqc_env
    generate_qc_report
    
    log_msg "=========================================="
    log_msg "Processamento concluído!"
    log_msg "Ficheiros processados: ${processed}"
    log_msg "Resultados em: ${PROJECT_DIR}/results/"
    log_msg "=========================================="
}

# Executar script
main "$@"
