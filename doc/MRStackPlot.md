# MRStackPlot

I am a stack plot of a `MRChart`: layers drawn on top of each other over the same x values, each one filled from the top of the previous layer to its own top. The running sums of the layers are my `stacks`; the curve the first layer starts from is my `baselineValues`, chosen by `stackedOnZero` (the default), `centered`, `wiggled` or `weightedWiggled` (`MRStackBaseline`). I draw one closed `MRPolygonPatch` per layer, its `dataset` being the index of the layer.

## Examples

```
MRStackPlot examplePlotType.
MRStackPlot exampleWorldPopulation.
MRStackPlot exampleStreamGraph.
MRStackPlot exampleBaselines.
MRStackPlot exampleInteraction
```

## Design Rationale

- A layer is the area between two curves, so its polygon has the vertices of a `MRFillBetweenPlot` filling everywhere: its start on the bottom curve, along the top curve, its end, and back along the bottom curve.
- The baselines are objects (`MRStackBaseline`), not Symbols: `stackedOnZero` stacks on 0; `centered` centers the stack on 0; `wiggled` minimizes the sum of the squared slopes of the layers, which gives streamgraphs; `weightedWiggled` does the same, weighting each slope by the size of its layer.
- `normalizedAsPercents` scales the layers at each x so that they sum to 100, as `MRHistogramPlot>>normalizedAsPercents`.
- `beHorizontal` lays the stack along the y axis, keeping the vocabulary: x stays the independent variable.
- Each layer takes the next color of the palette of my chart; `colors:` gives one color per layer, repeated when there are fewer colors than layers. Layers have no outline unless `edgeColor:` is given, and `alpha:` makes them transparent; `displayedAsOutlines` draws only their outlines, in their colors, and the line style messages of `TMRLineStyled` style the outlines.
- `label:` takes one label per layer (nil for none); a single string labels the first layer only.
- Like all patches, my polygons are drawn above the grid.

## Usage

1. `MRStackPlot class>>xValues:layers:` creates me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette per layer.
2. My chart reads my polygons (`patches`) for autoscaling and my `legendEntries` (one filled rectangle per labeled layer).

## Implementation Notes

- Not supported yet: hatches, and baselines given as a curve.
- I take colors of the palette even when `colors:` is given, because my chart gives them to me before I am configured.

## Invariants and Assumptions

- Each layer has one value per x; `xValues:layers:` changes the data at once. A single collection of numbers is one layer.

## Base examples

### baseOutlinedLayers

The same three layers, outlined in black.

![baseOutlinedLayers](images/MRStackPlot-baseOutlinedLayers.png)

```smalltalk
| plot chart |
plot := (MRStackPlot xValues: (1 to: 6) layers: #( #( 1 2 3 2 3 4 ) #( 2 2 1 2 3 2 ) #( 1 1 2 2 1 1 ) ))
	  edgeColor: Color black;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornHealthExpShares

The share of each country in the total spending of each year, in percents, over the years where all six countries have data.

![baseSeabornHealthExpShares](images/MRStackPlotSeabornExamples-baseSeabornHealthExpShares.png)

```smalltalk
| spending complete chart |
spending := MRStackPlotSeabornExamples healthExpSpending.
complete := (1 to: MRStackPlotSeabornExamples healthExpYears size) select: [ :index |
	            spending allSatisfy: [ :country | (country at: index) > 0 ] ].
chart := MRChart new
	addPlotter: ((MRStackPlot
		  xValues: (complete collect: [ :index | MRStackPlotSeabornExamples healthExpYears at: index ])
		  layers: (spending collect: [ :country | complete collect: [ :index | country at: index ] ]))
		normalizedAsPercents;
		colors: MRStackPlotSeabornExamples deepColors;
		alpha: 0.7;
		label: MRStackPlotSeabornExamples healthExpCountries;
		yourself);
	xLabel: 'Year';
	yLabel: 'Spending_USD (%)';
	legend;
	yourself.
chart
```

### baseSeabornHealthExpStacked

The health spending per person of six countries from 1970 to 2020, stacked: the top of the stack is their total.

![baseSeabornHealthExpStacked](images/MRStackPlotSeabornExamples-baseSeabornHealthExpStacked.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRStackPlot xValues: MRStackPlotSeabornExamples healthExpYears layers: MRStackPlotSeabornExamples healthExpSpending)
		colors: MRStackPlotSeabornExamples deepColors;
		alpha: 0.7;
		label: MRStackPlotSeabornExamples healthExpCountries;
		yourself);
	xLabel: 'Year';
	yLabel: 'Spending_USD';
	legend;
	yourself.
chart
```

### baseThreeLayers

Three labeled layers stacked over six x values.

![baseThreeLayers](images/MRStackPlot-baseThreeLayers.png)

```smalltalk
| plot chart |
plot := (MRStackPlot xValues: (1 to: 6) layers: #( #( 1 2 3 2 3 4 ) #( 2 2 1 2 3 2 ) #( 1 1 2 2 1 1 ) ))
	  label: #( 'first' 'second' 'third' );
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseWorldPopulation

The population of each continent from 1950 to 2018, in billions.

![baseWorldPopulation](images/MRStackPlot-baseWorldPopulation.png)

```smalltalk
| plot chart |
plot := (MRStackPlot
	   xValues: #( 1950 1960 1970 1980 1990 2000 2010 2018 )
	   layers: #( #( 0.228 0.284 0.365 0.477 0.631 0.814 1.044 1.275 ) #( 0.340 0.425 0.519 0.619 0.727 0.840 0.943 1.006 ) #( 1.394 1.686 2.120 2.625 3.202 3.714 4.169 4.560 ) #( 0.220 0.253 0.276 0.295 0.310 0.303 0.294 0.293 ) #( 0.012 0.015 0.019 0.022 0.026 0.031 0.036 0.039 ) ))
	  label: #( 'Africa' 'the Americas' 'Asia' 'Europe' 'Oceania' );
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRStackPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Baseline | `centered, stackedOnZero, weightedWiggled, wiggled` | `#zero` | Stack the layers on 0, center the stack on 0, or start it on the curve that keeps the layers flattest (a streamgraph), weighting each layer by its size or not. |
| Normalization | `normalizedAsPercents, normalizedAsValues` | `#values` | Stack the values as given, or scale them at each x so that they sum to 100: the share of each layer. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stack the layers up, or lay the stack along the y axis. |
| Shape | `displayedAsAreas, displayedAsOutlines` | `#areas` | Fill each layer, or draw only its outline in its color. |
| Edge color | `edgeColor:` | `-` | Outline every layer in this color. Without it, filled layers have no outline. |
| Line width | `lineWidth:` | `1` | Set the width of the outlines, in points; 0 removes them. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the outlines solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Baseline

Stack the layers on 0, center the stack on 0, or start it on the curve that keeps the layers flattest (a streamgraph), weighting each layer by its size or not. Shown on `baseWorldPopulation`.

| `stackedOnZero` | `centered` | `wiggled` | `weightedWiggled` |
| --- | --- | --- | --- |
| ![zero](images/MRStackPlot-baseline-zero.png) | ![centered](images/MRStackPlot-baseline-centered.png) | ![wiggle](images/MRStackPlot-baseline-wiggle.png) | ![weightedWiggle](images/MRStackPlot-baseline-weightedWiggle.png) |

### Normalization

Stack the values as given, or scale them at each x so that they sum to 100: the share of each layer. Shown on `baseWorldPopulation`.

| `normalizedAsValues` | `normalizedAsPercents` |
| --- | --- |
| ![values](images/MRStackPlot-normalization-values.png) | ![percents](images/MRStackPlot-normalization-percents.png) |

### Orientation

Stack the layers up, or lay the stack along the y axis. Shown on `baseOutlinedLayers`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRStackPlot-orientation-vertical.png) | ![horizontal](images/MRStackPlot-orientation-horizontal.png) |

### Shape

Fill each layer, or draw only its outline in its color. Shown on `baseOutlinedLayers`.

| `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- |
| ![areas](images/MRStackPlot-shape-areas.png) | ![outlines](images/MRStackPlot-shape-outlines.png) |

### Edge color

Outline every layer in this color. Without it, filled layers have no outline. Shown on `baseOutlinedLayers`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRStackPlot-edgeColor-black.png) |

### Line width

Set the width of the outlines, in points; 0 removes them. Shown on `baseOutlinedLayers`.

| `lineWidth: 1` | `lineWidth: 3` |
| --- | --- |
| ![1](images/MRStackPlot-lineWidth-1.png) | ![3](images/MRStackPlot-lineWidth-3.png) |

### Line style

Draw the outlines solid, with dashes, dots, or both. Shown on `baseOutlinedLayers`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRStackPlot-lineStyle-solid.png) | ![dashed](images/MRStackPlot-lineStyle-dashed.png) | ![dotted](images/MRStackPlot-lineStyle-dotted.png) | ![dashdot](images/MRStackPlot-lineStyle-dashdot.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseOutlinedLayers`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRStackPlot-alpha-0.4.png) | ![1](images/MRStackPlot-alpha-1.png) |

## API

### instance creation (class side)

- `xValues: aCollection layers: aCollectionOfCollections`: Answer the layers aCollectionOfCollections (one value per x each) stacked over aCollection.

### accessing

- `colors: aColorOrCollection`: Set the fill colors of the layers, one color for all or one per layer, repeated when there are fewer colors than layers. Without it, each layer takes the next color of the palette of my chart.
- `edgeColor: aColor`: Outline each layer with aColor.
- `lineWidth: aNumberOfPoints`: Set the width of the outlines, in points (1 by default).
- `xValues: aCollection layers: aCollectionOfCollections`: Set the x values and the layers to stack: one collection of numbers per layer, one number per x. A single collection of numbers is one layer.

### accessing - data

- `layers`: Answer my layers as arrays: one collection of numbers is a single layer.
- `xValues`

### accessing - style

- `colors`
- `edgeColor`
- `lineStyle`
- `lineWidth`

### axes

- `colorCount`: Answer one color of the palette per layer.
- `legendEntries`: Answer, for each layer with a label, its label and a rectangle filled as the layer.

### options

- `beHorizontal`: Lay the stack along the y axis: the x values on y, the layers stacked along x.
- `beVertical`: Stack the layers up along the y axis, the default.
- `displayedAsAreas`: Fill each layer, the default. As MRHistogramPlot>>displayedAsAreas.
- `displayedAsOutlines`: Draw only the outline of each layer, in its color unless I have an edge color. As MRHistogramPlot>>displayedAsOutlines.
- `noEdges`: Draw no outline around the layers, the default.

### options - baseline

- `centered`: Center the stack on 0: its first layer starts at minus half the total.
- `stackedOnZero`: Stack the layers on 0, the default.
- `weightedWiggled`: Start the stack on the curve minimizing the slopes of the layers weighted by their size: a streamgraph where large layers stay flat.
- `wiggled`: Start the stack on the curve minimizing the sum of the squared slopes of the layers: a streamgraph.

### options - normalization

- `normalizedAsPercents`: Scale the layers at each x so that they sum to 100: each layer shows its share of the total. As MRHistogramPlot>>normalizedAsPercents.
- `normalizedAsValues`: Stack the layers as given, the default.

### results

- `baselineValues`: Answer the curve the first layer starts from, one value per x.
- `stacks`: Answer the top of each layer, one value per x: the running sums of the layers, shifted by my baseline.

### testing

- `isFilled`: Answer whether my layers are filled (see displayedAsAreas).
- `isHorizontal`: Answer whether my x values are on the y axis (see beHorizontal).
- `isNormalized`: Answer whether my layers are scaled to sum to 100 at each x (see normalizedAsPercents).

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
