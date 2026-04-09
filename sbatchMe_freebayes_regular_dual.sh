#!/bin/bash
#SBATCH --job-name=Freebayes_regular_dual
#SBATCH --output=logs/Freebayes_regular_dual.out
#SBATCH --cpus-per-task=45
#SBATCH --time=10-00
#SBATCH --mem=600GB
#SBATCH -p bigmem4
#SBATCH --mail-type=FAIL
#SBATCH --mail-user=gas0042@auburn.edu

# set -euo pipefail

# Env
source "$HOME/miniforge3/bin/activate" /scratch/Raccoon_andrea/gabe_trial/conda_envs/Freebayes

ROOT_DIR="/scratch/Raccoon_andrea"
GENOME="GCA_028646535.1_pl-1k_genomic.fna"
GENOME_FILE="${ROOT_DIR}/Raccoon_analysis/data/reference/${GENOME}"
GENOME_FAI="${ROOT_DIR}/Raccoon_analysis/data/reference/${GENOME}.fai"
BAM1="${ROOT_DIR}/gabe_trial/data/bwamem2/output_merge/Raccoon-Merged_1.bam"
BAM2="${ROOT_DIR}/gabe_trial/data/bwamem2/output_merge/Raccoon-Merged_2.bam"
OUT_VCF1="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_regular_1.vcf.gz"
OUT_VCF2="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_regular_2.vcf.gz"

mkdir -p "/scratch/Raccoon_andrea/gabe_trial/data/vcf/"

echo "Running Freebayes on merged BAM files..."
echo "Processing $BAM1"
freebayes-parallel <(fasta_generate_regions.py $GENOME_FAI 100000) 45 \
    -f $GENOME_FILE $BAM1 > $OUT_VCF1

echo "Processing $BAM2"
freebayes-parallel <(fasta_generate_regions.py $GENOME_FAI 100000) 45 \
    -f $GENOME_FILE $BAM2 > $OUT_VCF2