# MRHistogram

I am a histogram of a `MRChart`. I bin one or several datasets with a `MRHistogramBinning`, chosen by `binNumber:` (10 by default), `binEdges:` or `binStrategy:`, compute the values of the bins (normalization, stacking, cumulative sums), and build the patches that draw them. Two independent choices say how: the arrangement of the datasets in the bins (`beGrouped`, the default, `beStacked` or `beOverlaid`) and the shape of each (`displayedAsBars`, the default, one `MRRectanglePatch` per bin; `displayedAsAreas` or `displayedAsOutlines`, one `MRPolygonPatch` per dataset, closed and filled or open). `whenPatch:do:` adds an interaction handler to all my patches.

## Examples

```
MRHistogram exampleHistTypes.
MRHistogram exampleMultiHist.
MRHistogram exampleMultiHistStyles.
MRHistogram exampleHist.
MRHistogram exampleOptions.
MRHistogram exampleInteraction.
MRHistogram exampleArrangementsAndShapes.
MRHistogram exampleGrouped.
MRHistogram exampleStacked.
MRHistogram exampleOverlaid.
MRHistogram exampleAreas.
MRHistogram exampleOutlines
```

## Design Rationale

- Each configuration has one spelling: matplotlib's histtype #bar is the default, #barstacked is `beStacked`, #stepfilled is `beOverlaid; displayedAsAreas` and #step is `displayedAsOutlines`. Areas and outlines cannot be split within a bin, so grouped they are overlaid: `displayedAsOutlines` alone draws matplotlib's #step. Nothing is filled but bars and areas, so there is no fill: setting.
- Bar-like plotters share their vocabulary: as `MRBarPlot`, I answer `beGrouped`, `beStacked`, `beHorizontal`, `beVertical`, `width:` (the part of its bin a group takes, a fraction since bins can have different widths) and `barGap:` (the part of the slot of each bar left empty).
- The normalization is one choice among four messages, `normalizedAsCounts` (the default), `normalizedAsProbabilities`, `normalizedAsPercents` and `normalizedAsDensity`, rather than booleans that could contradict each other; doc/histogramNormalisation.md explains them.
- Some settings take symbols (`binStrategy: #auto`, `lineStyle: #dashed`). The results are `counts`, `binEdges` and `patches`.
- The datasets share their edges; stacked values are running sums, normalized together (by the total of the top of the stack), while side by side or overlaid datasets are normalized each on its own; a group of bars fills its bin unless `width:` says otherwise; an outline is drawn with the color of its dataset, not with `faceColor:`.
- I have one slot and setter per option, hence many slots and methods.

## Usage

1. `MRHistogram class>>xValues:` creates me with the data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which takes one color of its palette per dataset (`colorCount`). `MRHistogram class>>exampleHistTypes` adds two of us to the same chart.
2. My chart reads my `stickyValuesOn:` (the bottoms of the bins) and `logAxes` (the value axis when `log:` is true).

- The style setters take one value or one per dataset.

## Implementation Notes

- Not supported yet: hatches, the data keyword, the `stone` bin strategy.

## Base examples

### baseOneDistribution

1000 standard normal samples in 20 bins.

![baseOneDistribution](images/MRHistogram-baseOneDistribution.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: MRHistogram thousandNormalSamples)
	  binNumber: 20;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyAspect

Plotly Aspect of the histogram plot: translucent indian red bars on a logarithmic scale.

![basePlotlyAspect](images/MRHistogramPlotlyExamples-basePlotlyAspect.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: MRHistogramPlotlyExamples tipsBills)
	"opacity=0.8: let the grid and the other plots show through the bars."
	alpha: 0.8;
	"log_y=True: a logarithmic scale for the counts."
	log: true;
	"color_discrete_sequence=['indianred']."
	faceColor: (Color r: 205 g: 92 b: 92 range: 255);
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyBasic

Plotly Basic Histogram: 500 standard normal values.

![basePlotlyBasic](images/MRHistogramPlotlyExamples-basePlotlyBasic.png)

```smalltalk
| plot chart |
plot := MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyBySex

Plotly Several histograms for the different values of one column: the total bills of the tables paid by women and by men, stacked as Plotly Express does.

![basePlotlyBySex](images/MRHistogramPlotlyExamples-basePlotlyBySex.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: {
		MRHistogramPlotlyExamples tipsBillsOfWomen.
		MRHistogramPlotlyExamples tipsBillsOfMen })
	"Plotly Express stacks the datasets (its barmode is 'relative')."
	beStacked;
	label: #( 'Female' 'Male' );
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyCumulative

Plotly Cumulative Histogram: 500 standard normal values, each bin counting the values up to its end.

![basePlotlyCumulative](images/MRHistogramPlotlyExamples-basePlotlyCumulative.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0))
	"cumulative_enabled=True: each bin adds the bins before it, the last one holds all the values."
	cumulative: true;
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyHorizontal

Plotly Horizontal Histogram: 500 standard normal values along the y axis.

![basePlotlyHorizontal](images/MRHistogramPlotlyExamples-basePlotlyHorizontal.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0))
	"go.Histogram(y=...): the bins on the y axis, the bars along the x axis."
	beHorizontal;
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyNormalization

Plotly Type of normalization: the total bills as a probability density.

![basePlotlyNormalization](images/MRHistogramPlotlyExamples-basePlotlyNormalization.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: MRHistogramPlotlyExamples tipsBills)
	"histnorm='probability density': divide each count by the number of bills and by the bin width, so that the area of the bars is 1."
	normalizedAsDensity;
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyNumberOfBins

Plotly Choosing the number of bins: the total bills of the tips dataset in 20 bins.

![basePlotlyNumberOfBins](images/MRHistogramPlotlyExamples-basePlotlyNumberOfBins.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: MRHistogramPlotlyExamples tipsBills)
	"nbins=20: cut the range of the bills into 20 bins of equal width."
	binNumber: 20;
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyOverlaid

Plotly Overlaid Histogram: two traces of 500 normal values, the second shifted by 1, over each other.

![basePlotlyOverlaid](images/MRHistogramPlotlyExamples-basePlotlyOverlaid.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: {
		(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0).
		(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 1) })
	"barmode='overlay': each dataset on whole bins, drawn over the previous one."
	beOverlaid;
	"opacity=0.75: see the first dataset through the second."
	alpha: 0.75;
	"The names of the traces, shown in the legend."
	label: #( 'trace 0' 'trace 1' );
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyProbability

Plotly Normalized Histogram: 500 standard normal values, each bin giving the fraction of the values in it.

![basePlotlyProbability](images/MRHistogramPlotlyExamples-basePlotlyProbability.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: (MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0))
	"histnorm='probability': divide each count by the number of values, so that the bars sum to 1."
	normalizedAsProbabilities;
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlySharedBins

Plotly Share bins between histograms: 100 and 20 random integers from 0 to 6, overlaid in the same bins.

![basePlotlySharedBins](images/MRHistogramPlotlyExamples-basePlotlySharedBins.png)

```smalltalk
| random plot chart |
random := Random seed: 7.
plot := (MRHistogram xValues: (#( 100 20 ) collect: [ :size | (1 to: size) collect: [ :each | (random nextInteger: 7) - 1 ] ]))
	"One bin per integer, centered on it. bingroup=1 is not needed: the datasets of a histogram share their bins."
	binEdges: (-0.5 to: 6.5) asArray;
	"barmode='overlay'."
	beOverlaid;
	"bargap=0.1."
	width: 0.9;
	"Plotly names the traces it is not given a name for: shown in the legend."
	label: #( 'trace 0' 'trace 1' );
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyStacked

Plotly Stacked Histograms: two traces of 2000 normal values, the second shifted by 1, on top of each other.

![basePlotlyStacked](images/MRHistogramPlotlyExamples-basePlotlyStacked.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: {
		(MRHistogramPlotlyExamples normalSamples: 2000 shiftedBy: 0).
		(MRHistogramPlotlyExamples normalSamples: 2000 shiftedBy: 1) })
	"barmode='stack': the bar of the second dataset starts on top of the first."
	beStacked;
	label: #( 'trace 0' 'trace 1' );
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyStyled

Plotly Styled Histogram: a control and an experimental group in percents, in bins of 0.5, with gaps between and within the bins.

![basePlotlyStyled](images/MRHistogramPlotlyExamples-basePlotlyStyled.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: {
		(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 0).
		(MRHistogramPlotlyExamples normalSamples: 500 shiftedBy: 1) })
	"xbins=dict(start=-4, end=4, size=0.5): the edges of the bins, shared by both datasets."
	binEdges: (-4 to: 4 by: 0.5) asArray;
	"histnorm='percent': each dataset sums to 100."
	normalizedAsPercents;
	"bargap=0.2: the group of bars takes 0.8 of its bin."
	width: 0.8;
	"bargroupgap=0.1: a tenth of the slot of each bar is left empty."
	barGap: 0.1;
	alpha: 0.75;
	"marker_color of each trace."
	faceColor: {
		(Color fromHexString: 'EB89B5').
		(Color fromHexString: '330C73') };
	label: #( 'control' 'experimental' );
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseShiftedDistributions

Three overlapping distributions: how they share the bins and what they are drawn as.

![baseShiftedDistributions](images/MRHistogram-baseShiftedDistributions.png)

```smalltalk
| plot chart |
plot := (MRHistogram xValues: MRHistogram shiftedDatasets)
	  binNumber: 20;
	  label: #( 'A' 'B' 'C' );
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRHistogram

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Arrangement | `beGrouped, beOverlaid, beStacked` | `#grouped` | Put the bars of the datasets side by side in each bin, on top of each other, or over each other on whole bins. |
| Shape | `displayedAsAreas, displayedAsBars, displayedAsOutlines` | `#bars` | Draw a box per bin, one filled shape per dataset, or one open line per dataset. Areas and outlines cannot be grouped: they are then overlaid. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the bars up, or lay them along the x axis with the bins on the y axis. |
| Width | `width:` | `1` | Give each group of bars this part of its bin. |
| Bar gap | `barGap:` | `0` | Leave this fraction of the slot of each bar empty, so that the bars do not touch. |
| Bin number | `binNumber:` | `10` | Cut the values into this number of bins of equal width. |
| Normalization | `normalizedAsCounts, normalizedAsDensity, normalizedAsPercents, normalizedAsProbabilities` | `#counts` | Show in each bin the number of values, their fraction, their percentage, or their fraction divided by the bin width so that the area is 1. |
| Cumulative | `cumulative:` | `false` | Show in each bin the count of the values up to its end. |
| Log | `log:` | `false` | Use a logarithmic scale for the counts. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Arrangement

Put the bars of the datasets side by side in each bin, on top of each other, or over each other on whole bins. Shown on `baseShiftedDistributions`.

| `beGrouped` | `beStacked` | `beOverlaid` |
| --- | --- | --- |
| ![grouped](images/MRHistogram-arrangement-grouped.png) | ![stacked](images/MRHistogram-arrangement-stacked.png) | ![overlaid](images/MRHistogram-arrangement-overlaid.png) |

### Shape

Draw a box per bin, one filled shape per dataset, or one open line per dataset. Areas and outlines cannot be grouped: they are then overlaid. Shown on `baseShiftedDistributions`.

| `displayedAsBars` | `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- | --- |
| ![bars](images/MRHistogram-shape-bars.png) | ![areas](images/MRHistogram-shape-areas.png) | ![outlines](images/MRHistogram-shape-outlines.png) |

### Orientation

Stand the bars up, or lay them along the x axis with the bins on the y axis. Shown on `baseOneDistribution`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRHistogram-orientation-vertical.png) | ![horizontal](images/MRHistogram-orientation-horizontal.png) |

### Width

Give each group of bars this part of its bin. Shown on `baseShiftedDistributions`.

| `width: 0.5` | `width: 0.8` | `width: 1` |
| --- | --- | --- |
| ![0.5](images/MRHistogram-width-0.5.png) | ![0.8](images/MRHistogram-width-0.8.png) | ![1](images/MRHistogram-width-1.png) |

### Bar gap

Leave this fraction of the slot of each bar empty, so that the bars do not touch. Shown on `baseShiftedDistributions`.

| `barGap: 0` | `barGap: 0.1` | `barGap: 0.3` |
| --- | --- | --- |
| ![0](images/MRHistogram-barGap-0.png) | ![0.1](images/MRHistogram-barGap-0.1.png) | ![0.3](images/MRHistogram-barGap-0.3.png) |

### Bin number

Cut the values into this number of bins of equal width. Shown on `baseOneDistribution`.

| `binNumber: 5` | `binNumber: 40` |
| --- | --- |
| ![5](images/MRHistogram-binNumber-5.png) | ![40](images/MRHistogram-binNumber-40.png) |

### Normalization

Show in each bin the number of values, their fraction, their percentage, or their fraction divided by the bin width so that the area is 1. Shown on `baseOneDistribution`.

| `normalizedAsCounts` | `normalizedAsProbabilities` | `normalizedAsPercents` | `normalizedAsDensity` |
| --- | --- | --- | --- |
| ![counts](images/MRHistogram-normalization-counts.png) | ![probabilities](images/MRHistogram-normalization-probabilities.png) | ![percents](images/MRHistogram-normalization-percents.png) | ![density](images/MRHistogram-normalization-density.png) |

### Cumulative

Show in each bin the count of the values up to its end. Shown on `baseOneDistribution`.

| `cumulative: false` | `cumulative: true` |
| --- | --- |
| ![false](images/MRHistogram-cumulative-false.png) | ![true](images/MRHistogram-cumulative-true.png) |

### Log

Use a logarithmic scale for the counts. Shown on `baseOneDistribution`.

| `log: false` | `log: true` |
| --- | --- |
| ![false](images/MRHistogram-log-false.png) | ![true](images/MRHistogram-log-true.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseOneDistribution`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRHistogram-alpha-0.4.png) | ![1](images/MRHistogram-alpha-1.png) |

## API

### constants (class side)

- `dashArrays`: Answer the dash pattern of each line style (#solid '-', #dashed '--', #dotted ':', #dashdot '-.').

### instance creation (class side)

- `xValues: aCollection`: Answer a histogram of aCollection: numbers, or one collection of numbers per dataset (see `MRHistogram>>xValues:`).

### accessing

- `arrangement`: Answer how my datasets share the bins: #grouped, #stacked or #overlaid.
- `barGap`
- `binning`: Answer how my bins are chosen: a `MREqualBinning`, a `MREdgeBinning` or a `MRStrategyBinning`.
- `normalization`: Answer how the bins are normalized: #counts, #probabilities, #percents or #density.
- `patches`: Answer the patches drawing the histogram: for one dataset its patches, for several an array of them per dataset.
- `shape`: Answer what each dataset is drawn as: #bars, #areas or #outlines.

### accessing - data

- `datasets`
- `isSingleDataset`: Answer whether x is one collection of numbers rather than a collection of datasets.
- `weights`: Answer the weights of my values, a `MRWeights`: `MRNoWeights` unless weights: was sent.
- `weights: aCollection`: Set a weight for each value, shaped as x: one number per value of a single dataset, or one collection of numbers per dataset. Each value counts for its weight instead of 1.
- `x`
- `xValues: aCollection`: Set the data: a collection of numbers, or a collection of such collections (one dataset each, of any size).

### accessing - options

- `align`
- `align: aSymbol`: Set where bars are centered: #left (on the left edge of their bin), #mid (in the middle) or #right (on the right edge).
- `bottom`
- `bottom: aNumberOrCollection`: Set where the bars start: one value, or one value per bin.
- `cumulative`
- `cumulative: aBooleanOrNumber`: When true, each bin also counts the bins before it; a negative number accumulates from the last bin.
- `isHorizontal`: Answer whether my bars grow along the x axis (see beHorizontal).
- `isStacked`: Answer whether my datasets are stacked on each other (see beStacked).
- `log`
- `log: aBoolean`: When true, the value axis of my chart uses a log scale.
- `orientation`
- `range`
- `range: aCollectionOrNil`: Set the lower and upper values covered by the bins; values outside are ignored.
- `width`
- `width: aNumber`: Set the part of its bin a group of bars takes, from more than 0 to 1 (1 by default: the bins touch, as in a classic histogram). As MRBarPlot>>width:, in fractions of a bin since bins can have different widths.

### accessing - results

- `binEdges`: Answer the edges of the bins, shared by all datasets.
- `counts`: Answer the values of the bins: an array for one dataset, an array of arrays for several. Stacked datasets answer their running sums.

### accessing - style

- `alpha`
- `color`
- `color: aColorOrCollection`: Set the color of the datasets: one color, or one per dataset. Without it, the datasets take the next colors of the palette of my chart.
- `edgeColor`
- `edgeColor: aColorOrCollection`: Set the outline color of the patches, one or one per dataset. Bars have no outline by default.
- `faceColor`
- `faceColor: aColorOrCollection`: Set the fill color of the patches, one or one per dataset, instead of their color.
- `label`
- `lineStyle`
- `lineStyle: aSymbolOrCollection`: Set the style of the outlines, one or one per dataset: #solid, #dashed, #dotted or #dashdot.
- `lineWidth`
- `lineWidth: aNumberOrCollection`: Set the width of the outlines in points (1 by default), one or one per dataset.

### axes

- `allPatches`: Answer the patches of all my datasets in one collection.
- `colorCount`: Answer one color of the palette per dataset.
- `legendEntries`: Answer, for each dataset with a label, its label and a swatch drawn like its patches.
- `logAxes`: With log true, my value axis is on a log scale.
- `stickyValuesOn: anAxis`: Answer the values autoscaling margins must not go past on anAxis: the bottoms of the bins on the value axis.

### options

- `barGap: aNumber`: Leave this fraction of the slot of each bar empty, half on each side, so that the bars do not touch (0 by default): side by side, the bars of a bin; stacked or overlaid, the columns of neighbouring bins. width: sets the part of its bin a group of bars takes. As MRBarPlot>>barGap:.
- `beGrouped`: Put the bars of my datasets side by side in each bin, the default. Areas and outlines cannot be split within a bin: grouped, they are overlaid.
- `beHorizontal`: Lay the bars along the x axis, the bins on the y axis. As MRBarPlot>>beHorizontal.
- `beOverlaid`: Draw each dataset over whole bins and from the bottom, over the previous one: later datasets can hide earlier ones, which alpha: can make visible.
- `beStacked`: Draw each dataset on top of the previous one, so that the top of the last one is the sum of all.
- `beVertical`: Stand the bars up, the bins on the x axis, the default. As MRBarPlot>>beVertical.
- `binEdges: aCollection`: Put the bins between the increasing edges of aCollection, so they can have different widths; the range is then ignored. This replaces the number of bins or the strategy set before.
- `binNumber: anInteger`: Cut the values, or the range when one is set, into anInteger bins of equal width. A new histogram has 10. This replaces the edges or the strategy set before.
- `binStrategy: aSymbol`: Let a rule compute the bin width from the values, as numpy: #auto, #fd, #doane, #scott, #rice, #sturges or #sqrt (MRStrategyBinning strategies). It cannot be used with weights. This replaces the number of bins or the edges set before.
- `displayedAsAreas`: Draw each dataset as one filled shape under the tops of its bins, with a single contour.
- `displayedAsBars`: Draw one filled box per bin and dataset, the default.
- `displayedAsOutlines`: Draw each dataset as one open line along the tops of its bins, in its color, with nothing filled: several datasets stay visible over each other.

### options - normalization

- `normalizedAsCounts`: Give each bin the number of values in it, the default. Plotly's histnorm=''.
- `normalizedAsDensity`: Give each bin the fraction of the values in it divided by its width, so that the area of the histogram is 1 and a density curve can be drawn over it. Plotly's histnorm='probability density', numpy's and matplotlib's density=True.
- `normalizedAsPercents`: Give each bin the percentage of the values in it, so that the bins sum to 100. Plotly's histnorm='percent'.
- `normalizedAsProbabilities`: Give each bin the fraction of the values in it, so that the bins sum to 1. Plotly's histnorm='probability'.

### testing

- `isSideBySide`: Answer whether the bars of my datasets share each bin side by side: only bars can be grouped.

## API inherited from MRPlotter

### accessing (class side)

- `pixelsPerPoint`: Answer how many pixels a typographic point (1/72 inch) takes: figures are drawn at 100 dots per inch.

### constants (class side)

- `dashPatterns`: Answer the dash pattern of each line style in points for a line one point wide.
- `lineStyleNames`: Answer the line style of each line style string.
- `lineStyleOf: aSymbolOrString`: Answer the line style #solid, #dashed, #dashdot, #dotted or #none named by aSymbolOrString, a symbol or a string ('-', '--', '-.', ':', 'None', ...).

### testing (class side)

- `readsTables`: Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane.

### accessing

- `alpha`: Answer the opacity of my patches, from 0 to 1.
- `annotations`: Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them.
- `chart`
- `chart: aChart`
- `patches`: Answer the patches I currently draw.

### accessing - style

- `alpha: aNumberOrNil`: Set the opacity of my patches, between 0 and 1 (nil for opaque).
- `label: aStringOrCollection`: Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets.

### axes

- `allPatches`: Answer all my patches, as a flat collection.
- `colorCount`: Answer how many colors of the palette of my chart I take.
- `defaultColors: aCollectionOfColors`: Set the colors my chart gives me from its palette, one per color I need (colorCount).
- `invertedAxes`: Answer the axes (#x, #y) I turn around: their values go down to the left or to the top, unless the limits of my chart are given.
- `legendEntries`: Answer my legend entries: associations from a label to a swatch element.
- `logAxes`: Answer the axes (#x, #y) I put on a log scale.
- `managedTicksOn: anAxis`: Answer the ticks I place on anAxis, as location -> label associations, or nil to let my chart choose them.
- `palette`: Answer the palette of my chart, or the default one while I am in no chart.
- `requiredValuesOn: anAxis`: Answer values on anAxis (#x or #y) that autoscaling must cover besides my patches.
- `showsNumbersByColors`: Answer whether the colors of my patches show numbers, on the `MRColorScale` answered by colorScale: I can then have a color bar.
- `stickyValuesOn: anAxis`: Answer the values autoscaling margins must not go past on anAxis (#x or #y).

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### testing

- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
