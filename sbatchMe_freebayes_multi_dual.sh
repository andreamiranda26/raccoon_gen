#!/bin/bash
#SBATCH --job-name=Freebayes_multi_parallel_dual
#SBATCH --output=logs/Freebayes_multi_parallel_dual.out
#SBATCH --ntasks=45
#SBATCH --time=10-00
#SBATCH --mem=150G
#SBATCH -p jrw0107_std,general
#SBATCH --mail-type=FAIL,END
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
OUT_VCF1="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_multi_1.vcf.gz"
OUT_VCF2="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_multi_2.vcf.gz"
TMPDIR1="/scratch/Raccoon_andrea/gabe_trial/tmp/freebayes_parallel1"
TMPDIR2="/scratch/Raccoon_andrea/gabe_trial/tmp/freebayes_parallel2"

rm -rf "$TMPDIR1" "$TMPDIR2"

mkdir -p "/scratch/Raccoon_andrea/gabe_trial/data/vcf/" "$TMPDIR1" "$TMPDIR2"

echo "Running Freebayes on merged BAM files in parallel..."
fasta_generate_regions.py "$GENOME_FAI" 100000 > "$TMPDIR1/regions.txt"

echo "Processing $BAM1"
cat "$TMPDIR1/regions.txt" \
| parallel -k -j 45 freebayes -f $GENOME_FILE $BAM1 --region {} \
| gzip > $TMPDIR1/freebayes_raw_output_parallel_1.vcf.gz

echo "Processing $BAM2"
cat "$TMPDIR1/regions.txt" \
| parallel -k -j 45 freebayes -f $GENOME_FILE $BAM2 --region {} \
| gzip > $TMPDIR2/freebayes_raw_output_parallel_2.vcf.gz

echo "Freebayes calls complete, now sorting and deduplicating..."

echo "Processing output for $BAM1"
gunzip -c $TMPDIR1/freebayes_raw_output_parallel_1.vcf.gz | vcffirstheader \
    | vcfstreamsort -w 1000 | vcfuniq > $OUT_VCF

echo "Processing output for $BAM2"
gunzip -c $TMPDIR2/freebayes_raw_output_parallel_2.vcf.gz | vcffirstheader \
    | vcfstreamsort -w 1000 | vcfuniq > $OUT_VCF

# tabix -p vcf "$OUT_VCF"

