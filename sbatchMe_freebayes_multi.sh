#!/bin/bash
#SBATCH --job-name=Freebayes_multi_parallel_new
#SBATCH --output=logs/Freebayes_multi_parallel_new.out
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
BAM="${ROOT_DIR}/gabe_trial/data/bwamem2/Raccoon-Merged.bam"
OUT_VCF="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_multi_parallel_new.vcf.gz"
TMPDIR="/scratch/Raccoon_andrea/gabe_trial/tmp/freebayes_parallel_new"

rm -rf "$TMPDIR"

mkdir -p "/scratch/Raccoon_andrea/gabe_trial/data/vcf/" "$TMPDIR"

fasta_generate_regions.py "$GENOME_FAI" 100000 > "$TMPDIR/regions.txt"

cat "$TMPDIR/regions.txt" \
| parallel --timeout 1000% -j 45 freebayes -f $GENOME_FILE $BAM --region {} \
| gzip > $TMPDIR/freebayes_raw_output_parallel.vcf.gz

echo "Freebayes calls complete, now sorting and deduplicating..."

gunzip -c $TMPDIR/freebayes_raw_output_parallel.vcf.gz | vcffirstheader \
    | vcfstreamsort -w 1000 | vcfuniq > $OUT_VCF

# tabix -p vcf "$OUT_VCF"

