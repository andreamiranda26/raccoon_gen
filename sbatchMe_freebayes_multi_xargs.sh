#!/bin/bash
#SBATCH --job-name=Freebayes_multi_xargs
#SBATCH --output=logs/Freebayes_multi_xargs-%j.out
#SBATCH --error=logs/Freebayes_multi_xargs-%j.err
#SBATCH --ntasks=45
#SBATCH --time=5-00
#SBATCH --mem=50G
#SBATCH -p jrw0107_std
#SBATCH --mail-type=FAIL,END
#SBATCH --mail-user=gas0042@auburn.edu

# set -euo pipefail

# Env
source "$HOME/miniforge3/bin/activate" /scratch/Raccoon_andrea/gabe_trial/conda_envs/Freebayes

ROOT_DIR="/scratch/Raccoon_andrea/Raccoon_analysis"
GENOME="GCA_028646535.1_pl-1k_genomic.fna"
GENOME_FILE="${ROOT_DIR}/data/reference/${GENOME}"
GENOME_FAI="${ROOT_DIR}/data/reference/${GENOME}.fai"
BAM="${ROOT_DIR}/data/bwamem2/Raccoon-Merged.bam"
OUT_VCF="/scratch/Raccoon_andrea/gabe_trial/data/vcf/Raccoon.freebayes_multi_xargs.vcf.gz"
TMPDIR="/scratch/Raccoon_andrea/gabe_trial/tmp/freebayes_xargs"

rm -rf "$TMPDIR"

mkdir -p "/scratch/Raccoon_andrea/gabe_trial/data/vcf/" "$TMPDIR"

fasta_generate_regions.py "$GENOME_FAI" 100000 > "$TMPDIR/regions.txt"

cat "$TMPDIR/regions.txt" \
| xargs -P 45 -n1 -I{} freebayes -f "$GENOME_FILE" "$BAM" --region {} \
| gzip > $TMPDIR/freebayes_raw_output_xargs.vcf.gz

echo "Freebayes calls complete, now sorting and deduplicating..."

gunzip -c $TMPDIR/freebayes_raw_output_xargs.vcf.gz | vcffirstheader \
    | vcfstreamsort -w 1000 | vcfuniq > $OUT_VCF

# tabix -p vcf "$OUT_VCF"

