#!/bin/bash
#SBATCH --job-name=Freebayes_2
#SBATCH --output=logs/Freebayes_2-%j.out
#SBATCH --error=logs/Freebayes_2-%j.err
#SBATCH --cpus-per-task=30
#SBATCH --time=5-00
#SBATCH --mem=100G
#SBATCH -p nova_ff,jrw0107_std,general,nova

set -euo pipefail

# Env
source "$HOME/miniforge3/bin/activate" Freebayes

ROOT_DIR="/home/azm0272/Raccoons/Raccoon_analysis"
GENOME="GCA_028646535.1_pl-1k_genomic.fna"
GENOME_FILE="${ROOT_DIR}/data/reference/${GENOME}"
GENOME_FAI="${ROOT_DIR}/data/reference/${GENOME}.fai"
BAM="${ROOT_DIR}/data/bwamem2/Raccoon-Merged.bam"
OUT_VCF="${ROOT_DIR}/data/vcf/Raccoon_2.freebayes.vcf.gz"

mkdir -p "${ROOT_DIR}/data/vcf" "${ROOT_DIR}/tmp" logs

# Use node-local scratch if available, else project tmp
export TMPDIR="${SLURM_TMPDIR:-$ROOT_DIR/tmp}"

# --- Diagnostics (inside the compute node) ---
echo "=== TMP diagnostics (inside job) ==="
hostname
echo "TMPDIR=$TMPDIR"
df -h /tmp || true
df -i /tmp || true
parallel --show-limits | sed -n '1,80p' || true
echo "===================================="

# Ensure FASTA index exists
[[ -s "$GENOME_FAI" ]] || samtools faidx "$GENOME_FILE"

# Create regions file explicitly (instead of process substitution)
REGIONS_FILE="$ROOT_DIR/tmp/${GENOME}.regions.txt"
fasta_generate_regions.py "$GENOME_FAI" 100000 > "$REGIONS_FILE"

# Run FreeBayes with GNU parallel directly, forcing tmpdir & compression
# - {1} is each region from the regions file
# - --compress reduces parallel’s temp footprint
# - --tmpdir forces use of $TMPDIR (not /tmp)
# - --joblog gives a per-chunk log for troubleshooting
parallel --tmpdir "$TMPDIR" --compress -j 30 --joblog "$ROOT_DIR/tmp/parallel_freebayes.log" \
  "freebayes -f '$GENOME_FILE' -r {1} '$BAM'" :::: "$REGIONS_FILE" \
| bgzip -@ 30 -c > "$OUT_VCF"
