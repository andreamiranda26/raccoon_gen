#!/bin/bash

#SBATCH --job-name=Samtools-Merge_dual
#SBATCH --output=logs/Samtools-Merge_dual.out          # Output file. %j is replaced with job ID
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

IN_BAMS=($( ls ${ROOT_DIR}/gabe_trial/data/bwamem2/*.bam | grep -v Merged ))

list_length=${#IN_BAMS[@]}
split_point=$(( (list_length + 1) / 2 ))
IN_BAMS1=("${IN_BAMS[@]:0:split_point}")
IN_BAMS2=("${IN_BAMS[@]:split_point}")

OUT_DIR="${ROOT_DIR}/gabe_trial/data/bwamem2/output_merge"

mkdir -p ${OUT_DIR}

echo "Merging BAM files..."
echo "Merging files into Raccoon-Merged_1.bam"

samtools merge --threads 20 -f --reference ${GENOME_FILE} -o ${OUT_DIR}/Raccoon-Merged_1.bam ${IN_BAMS1[@]}
samtools index -@ 20 --bai --output ${OUT_DIR}/Raccoon-Merged_1.bam.bai ${OUT_DIR}/Raccoon-Merged_1.bam

echo "Merging files into Raccoon-Merged_2.bam"
samtools merge --threads 20 -f --reference ${GENOME_FILE} -o ${OUT_DIR}/Raccoon-Merged_2.bam ${IN_BAMS2[@]}
samtools index -@ 20 --bai --output ${OUT_DIR}/Raccoon-Merged_2.bam.bai ${OUT_DIR}/Raccoon-Merged_2.bam