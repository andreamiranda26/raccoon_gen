#!/bin/bash
#SBATCH --job-name=Freebayes_regular
#SBATCH --output=logs/Freebayes_regular-%j.out
#SBATCH --error=logs/Freebayes_regular-%j.err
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
BAM="${ROOT_DIR}/gabe_trial/data/bwamem2/Raccoon-Merged.bam"
OUT_VCF="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_regular.vcf.gz"

mkdir -p "/scratch/Raccoon_andrea/gabe_trial/data/vcf/"

freebayes-parallel <(fasta_generate_regions.py $GENOME_FAI 100000) 45 \
    -f $GENOME_FILE $BAM > $OUT_VCF