Este conjunto de três scripts Bash automatiza a criação de um projeto de bioinformática, o processamento completo de ficheiros FASTQ e a montagem de organelos usando GetOrganelle. A pipeline é modular, reprodutível e executa-se num ambiente Linux com Conda.

#####################
Descrição dos Scripts
#####################

create_project_dirs.sh
Cria automaticamente a estrutura de diretórios necessária para o projeto, incluindo pastas para logs, resultados e relatórios.

process_pipeline.sh
Executa todo o processamento dos ficheiros FASTQ:

Trimming e controlo de qualidade com fastp

Montagem de organelos com GetOrganelle

Relatório consolidado com MultiQC
Suporta referência personalizada opcional e mantém um log completo de execução.

MASTER_SCRIPT.sh
Script principal interativo. Recolhe parâmetros do utilizador, cria a estrutura do projeto e executa a pipeline integral.

######################
Requisitos de Ambiente
######################

É necessário ter Conda instalado e três ambientes configurados:

Ambiente tools_qc
Contém fastp.

Ambiente organelles
Contém getorganelle.

Ambiente multiqc_env
Contém multiqc.

Outros requisitos:

Linux ou WSL2

Bash v4+

Permissões de execução (chmod +x <script>)

##############################
Estrutura de Diretórios Criada
##############################

O projeto é criado com a seguinte estrutura:

Project_ibbc_<USER>/
├── logs/
└── results/
   └──fastqc/
   └──trimmed/
   └──aligned/
   └──qc_reports/

O utilizador deve indicar manualmente o diretório onde se encontram os ficheiros FASTQ (ou aceitar o default do MASTER_SCRIPT, desde que o caminho exista).

####################### 
Inputs do MASTER SCRIPT
#######################

O script pede ao utilizador:

Nome do utilizador (default: utilizador atual)

Diretório base onde colocar o projeto (default: HOME)

Threshold de qualidade Phred (default: 20)

Tamanho mínimo do read (default: 50)

Tipo de organelo (ex: animal_mt, embplant_mt, fungus_mt, default animal_mt)

Número máximo de reads para o GetOrganelle (default: 100000)

Diretório que contém os ficheiros FASTQ

Caminho para genoma de referência personalizado (opcional; se vazio, não é usado)

Como Usar a Pipeline Completa

Certifique-se de que os ficheiros FASTQ estão num diretório acessível.

########################
Execute o MASTER SCRIPT:
########################

./MASTER_SCRIPT.sh

Responda às perguntas do script.

O pipeline será executado automaticamente.

Funcionamento do Script process_pipeline.sh

Verificação de diretórios
Garante que existem:

results/trimmed

results/fastqc

results/aligned

results/qc_reports

logs

Trimming e QC com fastp
Detecta pares *_R1.fastq.gz e *_R2.fastq.gz e processa-os.
Gera:

FASTQ trimmed

Relatórios JSON/HTML

Logs individuais por amostra

Montagem com GetOrganelle
Para cada amostra, cria results/aligned/<sample>/
Suporta duas opções:

Usar apenas preset do organelo

Usar referência personalizada se fornecida

MultiQC
Agrega relatórios fastp e produz relatório único.

Outputs Gerados

Ficheiros FASTQ trimmed
results/trimmed/

Relatórios fastp
results/fastqc/

Assemblies do GetOrganelle
results/aligned/<sample>/

Relatório MultiQC
results/qc_reports/

Log geral da execução
logs/processing.log

#################
Notas Importantes
#################

O pipeline deteta automaticamente ficheiros paired-end.

O utilizador deve fornecer o caminho exato para os FASTQ.

Suporta nomes de ficheiros com padrões comuns:
sample_R1.fastq.gz / sample_R2.fastq.gz
sample_R1_001.fastq.gz / sample_R2_001.fastq.gz

A execução do GetOrganelle depende do preset escolhido e do limite de max reads.
