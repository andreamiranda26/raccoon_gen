#!/bin/bash

#SBATCH --job-name=Samtools-Merge
#SBATCH --output=logs/Samtools-Merge-%j.out          # Output file. %j is replaced with job ID
#SBATCH --error=logs/Samtools-Merge-%j.err           # Error file. %j is replaced with job ID
#SBATCH --cpus-per-task=20
#SBATCH --time=5-00
#SBATCH --mem=120G
#SBATCH -p jrw0107_std,general,nova_20,nova_28
#SBATCH --mail-type=FAIL
#SBATCH --mail-user=gas0042@auburn.edu

source "$HOME/miniforge3/bin/activate" /scratch/Raccoon_andrea/gabe_trial/conda_envs/Bwa

ROOT_DIR="/scratch/Raccoon_andrea"

# Define variables
GENOME="GCA_028646535.1_pl-1k_genomic.fna"
GENOME_FILE="${ROOT_DIR}/Raccoon_analysis/data/reference/${GENOME}"
IN_BAMS="${ROOT_DIR}/gabe_trial/data/bwamem2/*.bam"
OUT_BAM="${ROOT_DIR}/gabe_trial/data/bwamem2/Raccoon-Merged.bam"

samtools merge --threads 20 --reference ${GENOME_FILE} -o ${OUT_BAM} ${IN_BAMS}