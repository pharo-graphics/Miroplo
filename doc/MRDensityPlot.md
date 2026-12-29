# MRDensityPlot

I am a density plot of a `MRChart`: I draw the estimated density of one or several datasets (`MRKernelDensity`) as curves over filled areas. Unlike a histogram, I have no bins to choose, but a bandwidth: `bandwidthByScott` (the default), `bandwidthBySilverman` or `bandwidthFactor:`.

## Examples

```
MRDensityPlot exampleThreeSamples.
MRDensityPlot exampleOptions.
MRDensityPlot exampleInteraction
```

## Design Rationale

- A curve goes beyond its values by three times the width of the kernel (`cut:`), where it is nearly 0. `cut: 0` stops it at the values, as the body of a violin (`MRViolinPlot`).
- The curves are drawn above all the areas. `alpha:` is the one of the areas (0.3 by default), which overlap.
- The bandwidth is an object (`MRBandwidth`), not a Symbol or a number tested when computing.
- `displayedAsOutlines` draws the curves only, as `MRHistogramPlot>>displayedAsOutlines`.
- `stacked` and `stackedAsFractions` are seaborn's kdeplot multiple stack and fill: the densities are estimated over a common range and weighted by the share of each dataset in all the values, as seaborn's common_norm, so that the top curve is the density of all the values; `stackedAsFractions` scales them to sum to 1 at each value. `bottoms` answers the curve under each area.
- A single `label:` is the one of the first dataset; give one per dataset otherwise.

## Usage

1. `MRDensityPlot class>>values:` creates me with my datasets, and `MRChart>>addPlotter:` adds me to a chart, as `MRDensityPlot class>>exampleOptions` does with three curves of different bandwidths (see `MRPlotter`).
2. My patches answer their `dataset`, which interaction handlers given to `whenPatch:do:` use. `estimates` and `curves` answer my results.

## Invariants and Assumptions

- Each dataset holds at least two different numbers: an error is raised otherwise.

## Base examples

### baseSeabornTips

The density of the total bills of all the meals.

![baseSeabornTips](images/MRDensityPlotSeabornExamples-baseSeabornTips.png)

```smalltalk
| chart |
chart := MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
	   displayedAsOutlines;
	   color: MRDensityPlotSeabornExamples deepColors first;
	   yourself).
chart
```

### baseSeabornTipsByTime

One density per time of the meal, Lunch and Dinner.

![baseSeabornTipsByTime](images/MRDensityPlotSeabornExamples-baseSeabornTipsByTime.png)

```smalltalk
| chart |
chart := (MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: { MRDensityPlotSeabornExamples tipsLunchBills. MRDensityPlotSeabornExamples tipsDinnerBills })
	   displayedAsOutlines;
	   color: MRDensityPlotSeabornExamples deepColors;
	   label: #( 'Lunch' 'Dinner' );
	   yourself))
	  legend;
	  yourself.
chart
```

### baseSeabornTipsFractions

The stacked densities scaled to sum to 1 at each bill: the fraction of lunches and dinners around each bill, seaborn's multiple fill.

![baseSeabornTipsFractions](images/MRDensityPlotSeabornExamples-baseSeabornTipsFractions.png)

```smalltalk
| chart |
chart := (MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: { MRDensityPlotSeabornExamples tipsLunchBills. MRDensityPlotSeabornExamples tipsDinnerBills })
	   stackedAsFractions;
	   alpha: 0.25;
	   color: MRDensityPlotSeabornExamples deepColors;
	   label: #( 'Lunch' 'Dinner' );
	   yourself))
	  legend;
	  yourself.
chart
```

### baseSeabornTipsLessSmoothing

Less smoothing: Scott's factor times 0.2, seaborn's bw_adjust=.2.

![baseSeabornTipsLessSmoothing](images/MRDensityPlotSeabornExamples-baseSeabornTipsLessSmoothing.png)

```smalltalk
| chart |
chart := MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
	   bandwidthFactor: 244 ** -0.2 * 0.2;
	   displayedAsOutlines;
	   color: MRDensityPlotSeabornExamples deepColors first;
	   yourself).
chart
```

### baseSeabornTipsMoreSmoothingCut

More smoothing, Scott's factor times 5, stopped at the extreme values: seaborn's bw_adjust=5, cut=0.

![baseSeabornTipsMoreSmoothingCut](images/MRDensityPlotSeabornExamples-baseSeabornTipsMoreSmoothingCut.png)

```smalltalk
| chart |
chart := MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
	   bandwidthFactor: 244 ** -0.2 * 5;
	   cut: 0;
	   displayedAsOutlines;
	   color: MRDensityPlotSeabornExamples deepColors first;
	   yourself).
chart
```

### baseSeabornTipsOnY

The same density along the y axis.

![baseSeabornTipsOnY](images/MRDensityPlotSeabornExamples-baseSeabornTipsOnY.png)

```smalltalk
| chart |
chart := MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
	   displayedAsOutlines;
	   beHorizontal;
	   color: MRDensityPlotSeabornExamples deepColors first;
	   yourself).
chart
```

### baseSeabornTipsStacked

The densities of lunch and dinner stacked, each weighted by its share of the meals: seaborn's multiple stack.

![baseSeabornTipsStacked](images/MRDensityPlotSeabornExamples-baseSeabornTipsStacked.png)

```smalltalk
| chart |
chart := (MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: { MRDensityPlotSeabornExamples tipsLunchBills. MRDensityPlotSeabornExamples tipsDinnerBills })
	   stacked;
	   alpha: 0.25;
	   color: MRDensityPlotSeabornExamples deepColors;
	   label: #( 'Lunch' 'Dinner' );
	   yourself))
	  legend;
	  yourself.
chart
```

### baseThreeSamples

The densities of three samples of different means and deviations.

![baseThreeSamples](images/MRDensityPlot-baseThreeSamples.png)

```smalltalk
| plot chart |
plot := (MRDensityPlot values: MRDensityPlot threeSamples)
	  label: #( 'first' 'second' 'third' );
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseTwoGroups

The density of numbers gathered in two groups, around 0 and around 4.

![baseTwoGroups](images/MRDensityPlot-baseTwoGroups.png)

```smalltalk
| plot chart |
plot := MRDensityPlot values: MRDensityPlot twoGroups.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRDensityPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Bandwidth | `bandwidthByScott, bandwidthBySilverman` | `#scott` | Give the kernel the width of Scott's rule or of Silverman's rule. |
| Bandwidth factor | `bandwidthFactor:` | `0.3` | Give the kernel the width of the standard deviation times this factor: smaller shows more details. |
| Multiple | `layered, stacked, stackedAsFractions` | `#layered` | Draw each density on its own, stack them weighted by the size of their dataset, or stack them as fractions summing to 1. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Put the values on the x axis, or on the y axis. |
| Shape | `displayedAsAreas, displayedAsOutlines` | `#areas` | Fill the area under each curve, or draw the curves only. |
| Cut | `cut:` | `3` | Extend each curve beyond its extreme values by this many kernel widths; 0 stops it at the values. |
| Color | `color:` | `-` | Draw every curve and area in this color. |
| Line width | `lineWidth:` | `1.5` | Set the width of the curves, in points. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the curves solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Bandwidth

Give the kernel the width of Scott's rule or of Silverman's rule. Shown on `baseTwoGroups`.

| `bandwidthByScott` | `bandwidthBySilverman` |
| --- | --- |
| ![scott](images/MRDensityPlot-bandwidth-scott.png) | ![silverman](images/MRDensityPlot-bandwidth-silverman.png) |

### Bandwidth factor

Give the kernel the width of the standard deviation times this factor: smaller shows more details. Shown on `baseTwoGroups`.

| `bandwidthFactor: 0.1` | `bandwidthFactor: 1` |
| --- | --- |
| ![0.1](images/MRDensityPlot-bandwidthFactor-0.1.png) | ![1](images/MRDensityPlot-bandwidthFactor-1.png) |

### Multiple

Draw each density on its own, stack them weighted by the size of their dataset, or stack them as fractions summing to 1. Shown on `baseThreeSamples`.

| `layered` | `stacked` | `stackedAsFractions` |
| --- | --- | --- |
| ![layered](images/MRDensityPlot-multiple-layered.png) | ![stacked](images/MRDensityPlot-multiple-stacked.png) | ![fractions](images/MRDensityPlot-multiple-fractions.png) |

### Orientation

Put the values on the x axis, or on the y axis. Shown on `baseThreeSamples`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRDensityPlot-orientation-vertical.png) | ![horizontal](images/MRDensityPlot-orientation-horizontal.png) |

### Shape

Fill the area under each curve, or draw the curves only. Shown on `baseThreeSamples`.

| `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- |
| ![areas](images/MRDensityPlot-shape-areas.png) | ![outlines](images/MRDensityPlot-shape-outlines.png) |

### Cut

Extend each curve beyond its extreme values by this many kernel widths; 0 stops it at the values. Shown on `baseThreeSamples`.

| `cut: 0` | `cut: 3` |
| --- | --- |
| ![0](images/MRDensityPlot-cut-0.png) | ![3](images/MRDensityPlot-cut-3.png) |

### Color

Draw every curve and area in this color. Shown on `baseThreeSamples`.

| `color: Color black` |
| --- |
| ![black](images/MRDensityPlot-color-black.png) |

### Line width

Set the width of the curves, in points. Shown on `baseThreeSamples`.

| `lineWidth: 1.5` | `lineWidth: 4` |
| --- | --- |
| ![1.5](images/MRDensityPlot-lineWidth-1.5.png) | ![4](images/MRDensityPlot-lineWidth-4.png) |

### Line style

Draw the curves solid, with dashes, dots, or both. Shown on `baseThreeSamples`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRDensityPlot-lineStyle-solid.png) | ![dashed](images/MRDensityPlot-lineStyle-dashed.png) | ![dotted](images/MRDensityPlot-lineStyle-dotted.png) | ![dashdot](images/MRDensityPlot-lineStyle-dashdot.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseThreeSamples`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRDensityPlot-alpha-0.4.png) | ![1](images/MRDensityPlot-alpha-1.png) |

## API

### instance creation (class side)

- `values: aCollection`: Answer a density plot of aCollection: numbers, or one collection of numbers per dataset.

### accessing - data

- `values`: Answer my datasets, one array of numbers each.
- `values: aCollection`: Set the numbers whose density I show: numbers, or one collection of numbers per dataset.

### accessing - options

- `bandwidth`: Answer the `MRBandwidth` giving the width of my kernels.
- `color: aColorOrCollection`: Set the color of the curves and of their areas: one for all or one per dataset.
- `cut`
- `cut: aNumber`: Set how far each curve goes beyond its smallest and largest values, in widths of the kernel: 3 by default, where it is nearly 0; 0 stops it at the values.
- `isHorizontal`: Answer whether my densities are on the x axis (see beHorizontal).
- `lineWidth: aNumberOfPoints`: Set the width of the curves in points (1.5 by default).
- `points`
- `points: anInteger`: Set at how many points each density is estimated (200 by default).

### accessing - results

- `bottoms`: Answer the curve under each area, one density per point of its curve: 0 unless I am stacked.
- `curves`: Answer the points of each curve, as value @ density.
- `estimates`: Answer the `MRKernelDensity` of each dataset.

### accessing - style

- `color`
- `lineStyle`
- `lineWidth`

### axes

- `colorCount`: Answer one color of the palette per dataset.
- `labelAt: anIndex`: Answer the label of a dataset, nil without one. A single label is the one of the first dataset.
- `legendEntries`: Answer, for each dataset with a label, its label and a rectangle painted as its area and its curve.
- `stickyValuesOn: anAxis`: Answer 0 on the axis of the densities: the areas stand on it.

### options

- `beHorizontal`: Put the values on the y axis and the densities on the x axis.
- `beVertical`: Put the values on the x axis and the densities on the y axis, the default.
- `displayedAsAreas`: Fill the area under each curve, the default. As MRHistogramPlot>>displayedAsAreas.
- `displayedAsOutlines`: Draw the curves only. As MRHistogramPlot>>displayedAsOutlines.

### options - bandwidth

- `bandwidthByScott`: Give the kernel the width of Scott's rule, the default: the sample standard deviation times n^(-1/5).
- `bandwidthBySilverman`: Give the kernel the width of Silverman's rule: the sample standard deviation times (3n/4)^(-1/5).
- `bandwidthFactor: aNumber`: Give the kernel the width of the sample standard deviation times aNumber: a smaller one shows more details, a larger one a smoother curve.

### options - multiple

- `layered`: Draw each density on its own, over the others, the default.
- `stacked`: Stack the densities over a common range, each weighted by its share of all the values: the top curve is the density of all the values together. As seaborn's kdeplot with multiple stack.
- `stackedAsFractions`: Stack the weighted densities and scale them so that they sum to 1 at each value: each shows the fraction of the values of its dataset around it. As seaborn's kdeplot with multiple fill.

### testing

- `isFilled`: Answer whether the areas under my curves are filled (see displayedAsAreas).
- `isNormalized`: Answer whether my stacked densities sum to 1 at each value (see stackedAsFractions).
- `isStacked`: Answer whether my densities are stacked (see stacked).

## API inherited from MRPlotter

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer whether my instances can stand in the main chart of a composite chart of aCompositeClass (see `MRCompositeChart`). By default they cannot: the plotters showing pairs of values answer what the composite needs.

### studio (class side)

- `firstParagraph`: Answer the first paragraph of my comment, which says what I am.
- `summary`: Answer the first paragraph of my comment, which says what I am, then the composite charts I can stand in, asking them at the time (see `canBeDisplayedIn:`).

### testing (class side)

- `readsTables`: Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane.

### accessing

- `alpha`: Answer the opacity of my patches, from 0 to 1.
- `annotations`: Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them.
- `chart`
- `chart: aChart`
- `patches`: Answer the patches I currently draw.

### accessing - style

- `alpha: aNumber`: Set the opacity of my patches, between 0 (transparent) and 1 (opaque).
- `label: aStringOrCollection`: Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets.

### axes

- `allPatches`: Answer all my patches, as a flat collection.
- `aspectRatio`: Answer the ratio of the width to the height that my chart must give its plot area, or nil to let it fill the room.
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

### composites

- `colorOfPoints`: Answer the color standing for my data, for the marginal plots of a composite chart: the first color my chart gave me, or the first of my palette.

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### options

- `opaque`: Draw my patches opaque, without changing the transparency of their colors, the default.

### testing

- `fillsPlotArea`: Answer whether my patches cover my whole plot area, leaving no room for a legend inside it: the automatic legend location then puts it beside.
- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
