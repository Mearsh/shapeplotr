#!/bin/bash
#SBATCH --job-name=splot
#SBATCH --ntasks=1
#SBATCH --mem=64G
#SBATCH --time=4:00:00

## Directories
SCRIPT=/path/to/script/shapeplotr_v2
SHAPE=/path/to/data
OUT_DIR=${SHAPE}/plots/
mkdir -p ${OUT_DIR}

## Function to generate lists of files for QC
DMS_PATTERN="DMS"
DMSbic_PATTERN="DMS_bicine"
NIA_PATTERN="5NIA"
M7_PATTERN="1M7"
A3_PATTERN="2A3"
CONTROL_PATTERN="ctrl"

get_rc_files() {
  local pattern=$1
  shift
  local dirs=("$@")
  
  if [ ${#dirs[@]} -eq 0 ]; then
    echo "No directories provided!" >&2
    return 1
  fi

  find "${dirs[@]}" -type f -iname "${pattern}.rc.tsv" | sort | paste -sd "," -
}

# Main plots
COUNT=${SHAPE}/rf-count
DMS_XML=${SHAPE}/rf-norm/DMS
DMS_SHA=${SHAPE}/rf-fold/DMS/shannon
DMS_DOT=${SHAPE}/rf-fold/DMS/dotplot

## Run QC plots
DMS_FILES=$(get_rc_files "$DMS_PATTERN" "$COUNT")
CONTROL_FILES=$(get_rc_files "$CONTROL_PATTERN" "$COUNT")

NAME=transcript_name

##### DMS #####
## Parameters
WINDOW=25

ml purge
ml R/4.4.0-gfbf-2023b

RUN_NAME=output

Rscript $SCRIPT \
-o $OUT_DIR/$RUN_NAME.pdf \
-y "${DMS_XML}/${NAME}.xml" \
--smoothing \
--median \
--window $WINDOW \
--qc \
--rc_files "$DMS_FILES" \
--rc_control "$CONTROL_FILES" \
--qc_auto_y \
-r '1:2000'

