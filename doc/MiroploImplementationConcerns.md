# Miroplo implementation concerns

[MiroploOverview](MiroploOverview.md) tells how figures, charts, composite charts and plotters share the work. This page covers what cuts across them:

- the design rules of the API;
- limits and scales, ticks, legends, fonts, colors;
- export;
- the Studio and this documentation;
- how Miroplo compares with matplotlib, seaborn and Plotly;
- two topics of the histogram compared with those libraries: normalisation and weights.

## Design rules of the API

- **No nil in the API.** A setter takes a real value; what nil would mean is a message of its own: `automaticSizeLimits`, `automaticLetterValueDepth`, `hideBand`.
- **Messages, not flags.** A Boolean setting is a pair of messages, such as `showXTicks` / `hideXTicks`, `shareAxes` / `independentAxes`, `clusterRows` / `keepRowOrder`, and a choice among several is one message per choice (`normalizedAsDensity`, `beStacked`, `squareBins`).
- **Objects, not Symbols, inside.** The API may take a Symbol (`legendLocation: #best`), but a setting is kept as an object that does the work: `MRLegendLocation`, `MRAxisLimits`, `MRAxisTicks`, `MRErrorInterval`, `MRStackBaseline`, `MRStepping`, `MRWhiskers`. Booleans are slots read directly (`isHorizontal`, `isNormalized`).
- **One vocabulary.** The same idea has the same message in every plotter: `xValues:`, `yValues:`, `values:`, `color:`, `alpha:`, `label:`, `beHorizontal`, `displayedAsAreas`, `showValues`.
- **Extend before adding a plot.** When an existing plotter can draw a variant, it gets new messages rather than a new class:
  - bubbles are `MRScatterPlot sizeValues:`;
  - the count plot is `MRBarPlot countsOf:`;
  - the point plot is `MRDotIntervalPlot pointsOf:by:`;
  - the boxen plot is `MRBoxPlot showLetterValues`;
  - the 2D histogram is `MRHexbinPlot squareBins`;
  - Marimekko and mosaic charts are `MRBarPlot proportionalWidths` and `mosaicOf:hue:`;
  - the mean line with its band is `MRLinePlot meansOf:at:`.
- **Every plot class name ends with `Plot`**, except the charts and the composites, which say what they are (`MRFacetGrid`, `MRClusterMap`).
- **Deprecation, then removal.** A renamed message is kept for a while as `deprecated:on:in:` with its date and Pharo version, then removed.

## Limits and scales

- Autoscaling covers the data of every plotter of a chart, plus 5% on each side, stopped by sticky values: the bars of a histogram start exactly at 0.
- A plotter can require values to be covered (`requiredValuesOn:`): a box plot keeps half a unit around its positions, a 2D histogram its whole grid.
- Limits are objects:
  - `MRAutomaticLimits`, the default;
  - given limits, `xLimits:`;
  - `MRSharedLimits`, copied from another chart by `shareXOf:`, as in a joint plot;
  - `MRCommonLimits`, covering the data of a group of charts by `shareLimitsAmong:`, as in a facet grid.
- Scales are linear or log (`xScale: #log`), and a plotter can ask for a log axis (`logAxes`) or turn an axis around (`invertedAxes`: the rows of a heatmap go down).

## Ticks

There are three sources, in this order:

1. ticks given explicitly: `xTicks:`, `xTicks:labels:`;
2. ticks a plotter places: one per category of a bar plot, one per box (`managedTicksOn:`);
3. ticks chosen by the chart for its limits: `xTickCount:`, 6 by default for x and 8 for y.

The number of ticks is a setting, not computed from the size of the chart. Computing it from the size would change the children of the chart during its layout and trigger another layout.

When the labels of chosen or placed ticks would overlap, the chart keeps every second one, then every third one, and so on, until they stand apart (`MRChart>>thinTickLabels`). Explicit ticks keep all their labels. Turning them (`xTickLabelAngle:`) is the other way to make room.

Eighteen years, one label every other year:

![thinned](images/MRBarPlotPlotlyExamples-basePlotlyColoredAndStyled.png)

## Legends

A plotter answers its legend entries (`legendEntries`): a label and a swatch drawn like its patches (a bar, a line with its marker, a bubble of each size). The chart gathers them in one `MRLegend`. A composite chart shows one legend for all its charts.

`legendLocation:` places it. The location is an `MRLegendLocation`:

| Location | Where |
| --- | --- |
| `#automatic` (default) | upper right, or beside the plot area when a plotter fills it (normalized stacked bars: `fillsPlotArea`) |
| `#upperRight`, `#upperLeft`, `#lowerLeft`, `#lowerRight` | a corner of the plot area |
| `#centerRight`, `#centerLeft`, `#upperCenter`, `#lowerCenter`, `#center` | the middle of a side, or the center |
| `#best` | the place covering the fewest patches, as matplotlib's `loc='best'` |
| `#outsideRight` | beside the plot area, which narrows for it, as matplotlib's `bbox_to_anchor=(1, 1)` |

| `#automatic` on Marimekko bars | `#best` | `#outsideRight` |
| --- | --- | --- |
| ![automatic](images/MRChart-legendLocation-automatic.png) | ![best](images/MRChart-legendLocation-best.png) | ![outside](images/MRChart-legendLocation-outsideRight.png) |

A legend inside the plot area is placed once the patches are, so that `#best` can see them. A legend beside it is a child of the chart, since the plot area clips its children.

## Fonts

All the texts of a chart share one font family, `fontFamily:`, Source Sans Pro by default. Their sizes are set:

- one by one: `titleFontSize:` (14), `axisLabelFontSize:` (12), `tickLabelFontSize:` (11), `legendFontSize:` (11);
- together: `fontScale:` multiplies the defaults, as seaborn's `font_scale` (1.5 for a slide).

| `fontFamily: 'Inria Serif'` | `fontScale: 1.5` |
| --- | --- |
| ![serif](images/MRChart-fontFamily-InriaSerif.png) | ![scale](images/MRChart-fontScale-1.5.png) |

## Colors

A chart has a palette (`palette:`, `MRPalette`, built on [Rainbows](https://github.com/pharo-graphics/Rainbows)). It gives the next colors to each plotter added, so that the series of several plotters differ. A plotter keeps the colors it is given (`color:`) over the palette. A figure can give all its charts one palette (`uniquePalette:`), so the same series has the same color everywhere. Numbers become colors through color maps and scales (`MRColorScale`), shown by color bars (`addColorBarFor:`).

## Export

A figure is exported by Bloc's Alexandrie exporters: `saveAsPNG:`, `saveAsPDF:`, `saveAsSVG:`. `saveAsPNG:dpi:` scales the image (100 dpi gives the extent in pixels).

Bloc's `BAExporter>>export` scales the canvas but keeps its clipping rectangle in pixels, and Bloc skips the elements outside it. Below 100 dpi, the right and bottom of a figure were missing. `MRPngExporter` works around it by giving the canvas a clipping rectangle of the unscaled extent. It can go once `BAExporter>>export` sets that rectangle itself.

## The Studio and this documentation

A class describes its settings once, in `parametersOn:` on its class side, with:

- the message or pair of messages;
- the default and the values worth showing;
- a help text;
- the base example the values are shown on.

Its examples are class-side methods marked `<baseExample>`. Both are used twice:

- `MRStudioPresenter` builds its editors from them, on three levels: the chart, the plot, and each part of the plot;
- `MRDocumentationGenerator` writes the page of each class from them, with one image per base example and per shown value, then the index of the pages.

To regenerate the pages and their images:

```smalltalk
MRDocumentationGenerator new
	directory: 'doc' asFileReference;
	writeAll
```

Every page follows the same pattern:

1. what the class is, with its overview image;
2. a quick start, the shortest base example creating it through its API;
3. how each message configures it, with images;
4. more examples;
5. its design, from its class comment;
6. its public API.

A plot that stands in the Studio and has its page has had its API checked against the others.

## Compared with matplotlib, seaborn and Plotly

| Miroplo | matplotlib | seaborn | Plotly |
| --- | --- | --- | --- |
| `MRFigure` | `Figure` | the figure of a grid | `make_subplots` |
| `MRChart` | `Axes` | axes | a subplot |
| `MRJointPlot`, `MRPairPlot`, `MRFacetGrid`, `MRClusterMap` | shared axes by hand | `jointplot`, `pairplot`, `FacetGrid` / `relplot` / `displot`, `clustermap` | `marginal_x`, `scatter_matrix`, `facet_col` |
| `MRBarPlot countsOf:` | | `countplot` | `histogram` of categories |
| `MRDotIntervalPlot pointsOf:by:` | | `pointplot` | |
| `MRScatterPlot sizeValues:` | `scatter(s=)` | `scatterplot(size=)` | `scatter(size=)` |
| `MRLinePlot meansOf:at:` | | `lineplot` with its error band | |
| `MRBoxPlot showLetterValues` | | `boxenplot` | |
| `MRHexbinPlot squareBins` | `hist2d` | `histplot(x, y)` | `density_heatmap` |
| `MRBarPlot proportionalWidths` | | | Marimekko |
| `legendLocation: #best` | `legend(loc='best')` | | |
| `fontScale:` | `rcParams` | `set_context(font_scale=)` | `font.size` |

Where they differ:

- Miroplo has no data frame. Plots take collections of values, and splits take one label per data row (`countsOf:hue:`, `MRFacetGrid columns:plot:`).
- The facets of a grid compute their own statistics: a histogram bins each facet on its own data, where seaborn uses the same bins for all.
- Seaborn's examples are the reference: the classes `MR…SeabornExamples` draw its documentation examples, with its datasets (penguins, Titanic, fmri, flights, mpg).

## Histogram or stairs

`MRChart` holds both `MRHistogramPlot` and `MRStairsPlot`. The two can look the same on screen; the difference is what you give them.

- `MRHistogramPlot` computes the counts from raw data. You give it observations, such as 1,000 measurements. It sorts them into bins (`binNumber:`, `binEdges:` or `binStrategy:`) and computes the height of each bin. It can normalize the heights, stack them, or make them cumulative. It handles several datasets at once: grouped, stacked or overlaid, drawn as bars, areas or outlines.
- `MRStairsPlot` draws values you already have. You give it the heights and, optionally, the edges between them (one more edge than values). It draws one horizontal step per value, joined by vertical risers, as an open outline or filled. It computes nothing, and suits any value that holds over an interval: a price per period, a rate per time slot.

| | `MRHistogramPlot` | `MRStairsPlot` |
| --- | --- | --- |
| Input | raw observations | values per interval (and edges) |
| Computes | bins, counts, normalization, stacking, cumulative sums | nothing |
| Datasets | one or several | one per plotter |
| Shapes | bars (default), areas, outlines | outline, or filled polygon |
| Patches | one rectangle per bin, or one polygon per dataset | one polygon |

## Histogram normalisation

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

### The four normalisations on the same data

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

### Why density divides by the width: unequal bins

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

### Several datasets: per dataset or together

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

### With cumulative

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

### With weights

When the histogram has weights (`weights:`), a bin counts the sum of the weights of its values instead of their number
(see [Histogram weights](#histogram-weights)). Normalisation then divides by the sum of all the weights.

### Which one to choose

- **Counts** when the number of values matters, for one dataset or datasets of the same size.
- **Percents** or **probabilities** to compare datasets of different sizes, or to read "what share of the values"
  directly on the axis. They do not depend on the unit of x.
- **Density** for bins of different widths, and to compare the histogram with a density curve or a theoretical law.
  Its values depend on the unit of x: with the bills in cents, they would be a hundred times smaller.

The Plotly examples `MRHistogramPlotPlotlyExamples exampleProbability`, `exampleNormalization` (density) and
`exampleStyled` (percents) show them in Plotly's gallery.

## Histogram weights

By default each value of a `MRHistogramPlot` adds 1 to the bar of its bin. With `weights:`, each value adds its own weight instead, so a bar is the sum of the weights of the values in its bin.

Weights are shaped like the values: one number per value for a single dataset, or one collection of numbers per dataset.

### One shape rule for the values and the weights

The histogram cuts both its values (`xValues:`) and its weights (`weights:`) into datasets with the same rule:

```smalltalk
MRHistogramPlot >> isFlat: aCollection
	^ aCollection isEmpty or: [ aCollection first isNumber ]

MRHistogramPlot >> datasetsOf: aCollection
	(self isFlat: aCollection) ifTrue: [ ^ { aCollection asArray } ].
	^ aCollection asArray collect: [ :each | each asArray ]
```

`datasetsOf:` always answers a list of datasets: a flat collection is wrapped in a one-element list, a nested one is kept as it is. The weights are then held by a `MRGivenWeights`, which always has one list per dataset (`perDataset`) and all of them end to end (`all`). Without `weights:`, the histogram holds a `MRNoWeights`, for which every value weighs 1.

### Example 1: one dataset

```smalltalk
histogram := MRHistogramPlot new.
histogram xValues: #( 1 3 ).
histogram weights: #( 2 0.5 ).
histogram binEdges: #( 0 2 4 ).
histogram counts. "#( 2 0.5 )"
```

`xValues: #( 1 3 )`: the first element, 1, is a number, so the values are flat:

```
datasets = #( #( 1 3 ) )          one dataset, wrapped
```

`weights: #( 2 0.5 )`: the same rule, so the weights are flat too:

```
perDataset = #( #( 2 0.5 ) )
all        = #( 2 0.5 )
```

When it computes, the histogram:

1. checks that the weights match the values (`checkMatch:`): one dataset on each side, and dataset 1 has 2 values and 2 weights;
2. gives the binning all the values and all the weights (`concatenated`): `#( 2 0.5 )`;
3. counts dataset 1 with its weights (`ofDataset: 1`):
   - value 1 falls in the bin 0–2 and adds its weight 2,
   - value 3 falls in the bin 2–4 and adds its weight 0.5.

The counts are `#( 2 0.5 )`.

### Example 2: two datasets

```smalltalk
histogram := MRHistogramPlot new.
histogram xValues: #( #( 1 3 ) #( 1 ) ).
histogram weights: #( #( 2 0.5 ) #( 4 ) ).
histogram binEdges: #( 0 2 4 ).
histogram counts. "#( #( 2 0.5 ) #( 4 0 ) )"
```

`xValues:`: the first element, `#( 1 3 )`, is not a number, so the values are nested:

```
datasets = #( #( 1 3 ) #( 1 ) )
```

`weights:`: nested too, kept as it is:

```
perDataset = #( #( 2 0.5 ) #( 4 ) )
all        = #( 2 0.5 4 )           the datasets end to end
```

When it computes, the histogram:

1. checks the match: 2 datasets on each side; dataset 1 has 2 values and 2 weights, dataset 2 has 1 value and 1 weight;
2. gives the binning all the values `#( 1 3 1 )` and all the weights `#( 2 0.5 4 )`: position 3 is the first value of dataset 2, and its weight is at position 3 too, so the two lists line up;
3. counts each dataset with its own weights:
   - `ofDataset: 1` is `#( 2 0.5 )`, so the counts are `#( 2 0.5 )`,
   - `ofDataset: 2` is `#( 4 )`: value 1 falls in the bin 0–2 and adds 4, so the counts are `#( 4 0 )`.

### When the weights do not fit the values

Since the values and the weights are cut the same way, the histogram can compare them. Flat weights for two datasets:

```smalltalk
MRHistogramPlot new
	xValues: #( #( 1 3 ) #( 1 ) );
	weights: #( 2 0.5 ).
```

raise `The values have 2 datasets, the weights 1`, and a dataset with more values than weights raises, for example, `Dataset 1 has 3 values and 2 weights`.
