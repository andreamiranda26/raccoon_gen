#!/bin/bash

#SBATCH --job-name=Samtools-idx_dual
#SBATCH --output=logs/Samtools-idx_dual.out          # Output file. %j is replaced with job ID
#SBATCH --cpus-per-task=20
#SBATCH --time=5-00
#SBATCH --mem=80G
#SBATCH -p jrw0107_std,general,nova_20,nova_28
#SBATCH --mail-type=FAIL
#SBATCH --mail-user=gas0042@auburn.edu

source "$HOME/miniforge3/bin/activate" /scratch/Raccoon_andrea/gabe_trial/conda_envs/Bwa

ROOT_DIR="/scratch/Raccoon_andrea"

# Define variables
GENOME="GCA_028646535.1_pl-1k_genomic.fna"
GENOME_FILE="${ROOT_DIR}/Raccoon_analysis/data/reference/${GENOME}"
BAM_DIR="${ROOT_DIR}/gabe_trial/data/bwamem2/output_merge"

samtools index -@ 20 --bai --output ${BAM_DIR}/Raccoon-Merged_1.bam.bai ${BAM_DIR}/Raccoon-Merged_1.bam
samtools index -@ 20 --bai --output ${BAM_DIR}/Raccoon-Merged_2.bam.bai ${BAM_DIR}/Raccoon-Merged_2.bam
