## Generate vignettes/step5Schematic_300dpi_v01.png, the schematic figure
## used in the Step 5 section of the vignette (classification of the
## samples). The figure is saved as a 7 x 4 inch PNG at 300 dpi
## (2100 x 1200 pixels) in the current working directory.

library(ggplot2)

## Illustrative "low-mean" distribution (values chosen for the schematic)
lowMean <- -0.4
lowSD <- 0.2
threshold <- qnorm(p=0.95, mean=lowMean, sd=lowSD)

curve <- data.frame(score=seq(-1, 0.6, length.out=500))
curve$density <- dnorm(curve$score, mean=lowMean, sd=lowSD)

## Two example samples, one on each side of the threshold
examples <- data.frame(score=c(-0.3, 0.25),
    label=c("Sample A\nunclassified", "Sample B\nassigned to\nthe signature"),
    hjust=c(0.5, 0), nudgeX=c(0, -0.02))

p <- ggplot(curve, aes(x=score, y=density)) +
    geom_area(data=curve[curve$score >= threshold, ], fill="firebrick",
        alpha=0.4) +
    geom_line(linewidth=1) +
    geom_vline(xintercept=threshold, linetype="dashed", color="gray30") +
    annotate("text", x=threshold + 0.02, y=max(curve$density) * 1.05,
        label="Threshold\n(95th percentile)", hjust=0, vjust=1, size=3.5) +
    annotate("text", x=threshold + 0.035, y=0.12, label="5%",
        color="firebrick4", size=3.5, fontface="bold") +
    geom_point(data=examples, aes(x=score, y=0), size=3.5, shape=17) +
    geom_text(data=examples, aes(x=score + nudgeX, y=0.1, label=label,
        hjust=hjust), vjust=0, size=3.2, lineheight=0.9) +
    labs(x="Enrichment score", y="Density",
        title="\"Low-mean\" distribution of the mixture model") +
    theme_bw()

ggsave(filename="step5Schematic_300dpi_v01.png", plot=p, width=7, height=4,
    units="in", dpi=300, bg="white")
