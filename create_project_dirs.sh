#!/bin/bash

# Configuration
USER_NAME=${1:-$(whoami)}  # Get username from argument or current user

# Determine where to create the project
BASE_PATH=${2:-$HOME}
PROJECT_NAME="Project_ibbc_${USER_NAME}"
BASE_DIR="${BASE_PATH}/${PROJECT_NAME}"

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Creating Project Directory Structure${NC}"
echo -e "${BLUE}========================================${NC}"

# Create main project directory
if [ ! -d "$BASE_DIR" ]; then
    mkdir -p "$BASE_DIR"
    echo -e "${GREEN}✓${NC} Created: $BASE_DIR"
else
    echo "Directory already exists: $BASE_DIR"
fi

# Define directory structure
directories=(
    "logs"
    "results"
    "results/fastqc"
    "results/trimmed"
    "results/aligned"
    "results/qc_reports"
)

# 🔍 NEW STEP — Check if ALL directories already exist
all_exist=true
for dir in "${directories[@]}"; do
    if [ ! -d "$BASE_DIR/$dir" ]; then
        all_exist=false
        break
    fi
done

if [ "$all_exist" = true ]; then
    echo -e "${GREEN}All directories already exist in:${NC} $BASE_DIR"
    echo -e "${BLUE}Nothing to create. Exiting.${NC}"
    exit 0
fi

# Create each directory
for dir in "${directories[@]}"; do
    if [ ! -d "$BASE_DIR/$dir" ]; then
        mkdir -p "$BASE_DIR/$dir"
        echo -e "${GREEN}✓${NC} Created: $BASE_DIR/$dir"
    else
        echo "Already exists: $BASE_DIR/$dir"
    fi
done

# Change to base directory for file creation
cd "$BASE_DIR" || exit 1


echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}Directory structure created successfully!${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "Project location: $BASE_DIR"
echo ""
