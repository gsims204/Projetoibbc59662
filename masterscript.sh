#!/bin/bash
set -euo pipefail

echo "============================================"
echo "        MASTER PIPELINE — CONFIGURAÇÃO"
echo "============================================"


SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# -----------------------------
# Inputs do utilizador
# -----------------------------

read -p "Nome do utilizador (default = $(whoami)): " USER_NAME
USER_NAME=${USER_NAME:-$(whoami)}

read -p "Diretório base onde criar o projeto (default = \$HOME): " BASE_PATH
BASE_PATH=${BASE_PATH:-$HOME}

read -p "Phred quality threshold (default = 20): " QUALITY
QUALITY=${QUALITY:-20}

read -p "Min. read length (default = 50): " MINLEN
MINLEN=${MINLEN:-50}

read -p "Tipo de organelo para GetOrganelle (animal_mt, embplant_mt,... default = animal_mt): " ORG_TYPE
ORG_TYPE=${ORG_TYPE:-animal_mt}

read -p "Número de Max reads no getOrganelle (default = 100000) :" MAX_READS
MAX_READS=${MAX_READS:-100000}

read -p "Diretório com os ficheiros FASTQ.gz: " FASTQ_DIR
FASTQ_DIR=${FASTQ_DIR:-"${BASE_PATH}/Project_ibbc_${USER_NAME}/raw_data/fastq"}

read -p "Caminho para genoma de referência personalizado (opcional): " REF_GENOME
REF_GENOME=${REF_GENOME:-""}

echo ""
echo "============================================"
echo "       A CRIAR ESTRUTURA DE DIRETÓRIOS"
echo "============================================"

$SCRIPT_DIR/create_project_dirs.sh "$USER_NAME" "$BASE_PATH"

echo ""
echo "============================================"
echo "       A CORRER PROCESSAMENTO COMPLETO"
echo "============================================"

(
    cd "${BASE_PATH}/Project_ibbc_${USER_NAME}"
$SCRIPT_DIR/process_pipeline.sh "$USER_NAME" "$QUALITY" "$MINLEN" "$ORG_TYPE" "$MAX_READS" "$FASTQ_DIR" "$REF_GENOME"
)

echo ""
echo "============================================"
echo "              PIPELINE TERMINADA"
echo "============================================"
