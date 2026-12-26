# Histogram normalisation

By default, each bar of an `MRHistogramPlot` shows the **count** of the values in its bin. Normalisation changes the
height of the bars: it divides the counts so that they can be read as fractions, percentages or a probability
density. One message chooses it; the last one sent wins:

| Message | Each bar shows | What sums to 1 (or 100) | Plotly | matplotlib / numpy |
|---|---|---|---|---|
| `normalizedAsCounts` (default) | the number of values in the bin | nothing: the bars sum to the number of values | `histnorm=''` | `density=False` |
| `normalizedAsProbabilities` | the fraction of the values in the bin | the heights sum to 1 | `histnorm='probability'` | `weights=ones/n` |
| `normalizedAsPercents` | the percentage of the values in the bin | the heights sum to 100 | `histnorm='percent'` | — |
| `normalizedAsDensity` | the fraction divided by the bin width | the areas (height × width) sum to 1 | `histnorm='probability density'` | `density=True` |

`normalization` answers the current choice: `#counts`, `#probabilities`, `#percents` or `#density`. In the studio, it
is the single choice *normalization*.

All the scripts below use the 244 total bills of Plotly's tips dataset (`MRHistogramPlotPlotlyExamples tipsBills`).
Evaluate them in a playground; `show:` opens a figure in a window, `openInSpace` a chart alone.

## The four normalisations on the same data

The bills are cut into 10 bins of 4.77, from 3.07. The tallest bin holds 68 bills:

| | tallest bar | computation |
|---|---|---|
| counts | 68 | |
| probabilities | 0.279 | 68 / 244 |
| percents | 27.9 | 68 × 100 / 244 |
| density | 0.058 | 68 / 244 / 4.77 |

```smalltalk
| bills figure |
bills := MRHistogramPlotPlotlyExamples tipsBills.
figure := MRFigure rows: 2 columns: 2.
figure extent: 1000 @ 700.
{ #normalizedAsCounts. #normalizedAsProbabilities. #normalizedAsPercents. #normalizedAsDensity }
	doWithIndex: [ :selector :index |
		| histogram |
		histogram := MRHistogramPlot xValues: bills.
		histogram perform: selector.
		figure
			chartAtRow: index - 1 // 2 + 1
			column: index - 1 \\ 2 + 1
			put: (MRChart new
					 addPlotter: histogram;
					 title: selector;
					 xLabel: 'total_bill';
					 yourself) ].
figure show: 'Normalisations'
```

| | |
|---|---|
| ![counts](images/histogramNormalisation-counts.png) | ![probabilities](images/histogramNormalisation-probabilities.png) |
| ![percents](images/histogramNormalisation-percents.png) | ![density](images/histogramNormalisation-density.png) |

The four charts have the same shape: only the scale of the y axis changes. Counts, probabilities and percents differ by
a constant factor. Density also divides by the bin width, which is the same for every bin here.

## Why density divides by the width: unequal bins

With bins of different widths, a wide bin collects more values only because it is wide. Probabilities keep that bias;
density removes it, since it gives the fraction of the values **per unit of x**.

```smalltalk
| probabilities density |
probabilities := (MRHistogramPlot xValues: MRHistogramPlotPlotlyExamples tipsBills)
	binEdges: #( 0 10 15 20 30 55 );
	normalizedAsProbabilities;
	yourself.
density := (MRHistogramPlot xValues: MRHistogramPlotPlotlyExamples tipsBills)
	binEdges: #( 0 10 15 20 30 55 );
	normalizedAsDensity;
	yourself.
(MRChart new addPlotter: probabilities; yourself) openInSpace.
(MRChart new addPlotter: density; yourself) openInSpace
```

| `normalizedAsProbabilities` | `normalizedAsDensity` |
|---|---|
| ![unequal probabilities](images/histogramNormalisation-unequal-probabilities.png) | ![unequal density](images/histogramNormalisation-unequal-density.png) |

| bin | width | count | probability | density |
|---|---|---|---|---|
| 0–10 | 10 | 17 | 0.070 | 0.0070 |
| 10–15 | 5 | 63 | 0.258 | 0.0516 |
| 15–20 | 5 | 67 | 0.275 | 0.0549 |
| 20–30 | 10 | 65 | 0.266 | 0.0266 |
| 30–55 | 25 | 32 | 0.131 | 0.0052 |

With probabilities, the bin 20–30 looks as crowded as 15–20 (0.266 against 0.275), and 30–55 looks important.
With density, the bills are seen to crowd between 10 and 20 and to thin out above 30: that is the true shape of the
distribution. Density is also the scale of a density curve (`MRDensityPlot`), whose area is 1 too, so the curve can be
drawn over the histogram (`MRDensityPlot exampleOptions`, last chart).

## Several datasets: per dataset or together

Side by side (`beGrouped`) or over each other (`beOverlaid`), **each dataset is normalised on its own**: the 87 bills
of women and the 157 bills of men each sum to 100%, so their shapes can be compared although the men paid almost twice
as many tables.

Stacked (`beStacked`), **the datasets are normalised together**: the top of the stack sums to 100%, and each dataset
shows its share of all the values.

```smalltalk
| bills grouped stacked |
bills := { MRHistogramPlotPlotlyExamples tipsBillsOfWomen. MRHistogramPlotPlotlyExamples tipsBillsOfMen }.
grouped := (MRHistogramPlot xValues: bills)
	label: #( 'Female' 'Male' );
	normalizedAsPercents;
	width: 0.8;
	yourself.
stacked := (MRHistogramPlot xValues: bills)
	label: #( 'Female' 'Male' );
	beStacked;
	normalizedAsPercents;
	yourself.
(MRChart new addPlotter: grouped; legend; yourself) openInSpace.
(MRChart new addPlotter: stacked; legend; yourself) openInSpace
```

| `beGrouped` | `beStacked` |
|---|---|
| ![grouped percents](images/histogramNormalisation-grouped-percents.png) | ![stacked percents](images/histogramNormalisation-stacked-percents.png) |

## With cumulative

`cumulative: true` adds up the bins after normalising them, so the last bar shows all the values: the number of values
for counts, 1 for probabilities, 100 for percents. For density, the bins are first multiplied by their width, so that
the last bar is 1 as well.

```smalltalk
((MRHistogramPlot xValues: MRHistogramPlotPlotlyExamples tipsBills)
	normalizedAsProbabilities;
	cumulative: true;
	yourself) counts last  "1"
```

![cumulative probabilities](images/histogramNormalisation-cumulative-probabilities.png)

## With weights

When the histogram has weights (`weights:`), a bin counts the sum of the weights of its values instead of their number
(see [histogramWeights.md](histogramWeights.md)). Normalisation then divides by the sum of all the weights.

## Which one to choose

- **Counts** when the number of values matters, for one dataset or datasets of the same size.
- **Percents** or **probabilities** to compare datasets of different sizes, or to read "what share of the values"
  directly on the axis. They do not depend on the unit of x.
- **Density** for bins of different widths, and to compare the histogram with a density curve or a theoretical law.
  Its values depend on the unit of x: with the bills in cents, they would be a hundred times smaller.

The Plotly examples `MRHistogramPlotPlotlyExamples exampleProbability`, `exampleNormalization` (density) and
`exampleStyled` (percents) show them in Plotly's gallery.
