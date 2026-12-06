shapeplotr (beta)
Harriet V Mears, November 2026

R script to plot SHAPE data (based on some of the logic from clipplotr, part coded with Claude).

This can plot .xml and .wig files for reactivity and shannon entropy, as well as dotplot arcs coloured by base pairing probability.
Reactivity and Shannon entropy data will be plotted as bar graphs by default (median of replicates +/- SD; for a single
.xml file the error bars are taken from its reactivity-error values). With --smoothing, a rolling-median line graph is
plotted instead. Regions of interest can be shaded on the reactivity and Shannon entropy plots with --highlight.

To run, ensure the script is executable (chmod +x shapeplotr_v2) and install prerequisite R libraries.

R libraries to be installed:
  library(optparse)
  library(tidyverse)
  library(zoo)
  library(patchwork)
  library(scales)
  library(ggforce)
  library(stringr)
  library(data.table)
  library(ggpointdensity)
  library(viridis)

Example:
	./shapeplotr_v2 -d sample.dp -y rep1.xml,rep2.xml -s shannon.wig -r 100:500 -o sample.pdf --highlight 120:140,300:320

Options:
	-d --dotplot		Input .dp file
	-x --reactivity		Input reactivity .wig file(s), comma-separated if multiple
	-y --xml		Input reactivity .xml file(s), comma-separated if multiple (recommended; used instead of --reactivity if both are given)
	-s --shannon		Input shannon .wig file(s), comma-separated if multiple
	-o --output		Output PDF filename (required)
	-r --region		Region to plot (format: start:end), e.g. '100:500' (required)

At least one of --dotplot, --reactivity, --xml or --shannon must be supplied.

Optional:
	--limit_y		If set, limit reactivity y axis to 0-2.5. Bar graphs only
	--smoothing		If set, apply rolling-median smoothing and show data as a line plot
	--window		Window size for smoothing if --smoothing is set [default: 25 nt]
	--median		If set, normalise smoothed reactivity to the global median (1.0 = median reactivity).
				Only has an effect with --smoothing; Shannon entropy is not normalised
	--colors		Colors for reactivity and shannon entropy graphs, comma delimited (reactivity,shannon)
				[default: #426AB3,#95CDF0]
	--arc_colors		Colors for arcs by pairing probability, comma delimited (low,mid,high;
				low = 10-30%, mid = 30-80%, high > 80%) [default: #d3d3d3,#95CDF0,#426AB3]
				(replaces --color_low, --color_mid and --color_high)
	-a --alpha		Transparency of arcs (0 = transparent, 1 = opaque) [default: 0.8]
	--highlight		Region(s) to shade on reactivity and Shannon entropy plots (format: start:end),
				comma-separated for multiple, e.g. '120:140,300:320'
	--highlight_color	Fill color for highlighted region(s) [default: #B3B3B3]
	-h --help		Show this help message and exit

Arc heights are now scaled automatically to the region plotted (--arc_height has been removed).

Optional QC plots. Per-base reactivities can be plotted, compared to controls, as well as replicate-by-replicate
comparisons with linear regression stats, and density plots of reactivity and base-pairing probability.
Note: RNAframework rf-correlate is recommended for sample comparisons/regressions.

	QC:
	--qc			If set, plot additional QC box and whisker plot for per base reactivity
				(requires --rc_files and --rc_controls)
	--rc_files		Comma-separated list of rc files for SHAPE or DMS-modified samples
	--rc_controls		Comma-separated list of rc files for controls
	--qc_colors		Colors for control and treated conditions in QC plots, comma delimited (control,treated)
				[default: #d3d3d3,#426AB3]
	--qc_max_y		Fixed maximum y-axis limit for QC plots [default: 0.15]
	--qc_auto_y		If set, auto scale y axis for QC plots (overrides --qc_max_y)
	--qc_density		If set, plot QC density plots for reactivity (from --xml or --reactivity) and
				base-pairing probability (from --dotplot, probabilities >= 10% only) within the region.
				Uses the first --colors value and --arc_colors
	--compare_replicates	If set, generate pairwise reactivity scatter plots with R-squared
				(requires at least 2 --xml or --reactivity files)
	--compare_log		If set, transform reactivities as log10(x + 1) for comparison plots and linear regression

Output files (for -o sample.pdf):
	sample.pdf				Main plot (arcs, reactivity, Shannon entropy)
	sample_qc.pdf				Per-base QC box and whisker plot (--qc)
	sample_qc_density.pdf			QC density plots (--qc_density)
	sample_comparisons.pdf			Pairwise replicate scatter plots (--compare_replicates)
	sample_comparisons_stats.txt		Linear regression stats for each replicate pair (--compare_replicates)
