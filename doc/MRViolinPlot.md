# MRViolinPlot

I am a violin plot of a `MRChart`: for each dataset, a body showing the estimated density of its values on both sides of its position, with lines at its extrema, an inner box (quartiles, whiskers and median) and, on demand, at its mean, median and quantiles. Where a `MRBoxPlot` summarizes a dataset by its quartiles, I show the shape of its distribution, such as two groups of values. A `MRViolinStatistics` per dataset computes what I draw; I draw it with `MRPolygonPatch`es that `parts` gives by role.

## Examples

```
MRViolinPlot examplePlotType.
MRViolinPlot exampleViolinPlotBasics.
MRViolinPlot exampleSplitViolins.
MRViolinPlot exampleInteraction
```

## Design Rationale

- Each body is scaled on its own: its highest density is half its width (`widths:`, 0.5 by default) away from its position. Bodies show shapes, not densities that could be compared across violins.
- The body spans the values of the dataset, from its minimum to its maximum, extended by `cut:` kernel widths (0 by default; seaborn uses 2).
- `showInnerBox`, the default as in seaborn and Roassal, draws a narrow box from the first to the third quartile, whiskers out to 1.5 interquartile ranges (`MRBoxStatistics`) and the median in white; `hideInnerBox` removes it.
- A body is outlined in its own color, or in `bodyEdgeColor:` with `bodyLineWidth:` and my line style.
- `MRViolinPlot class>>groups:labels:` answers one violin plot per group, each `dodgedAt:among:` the others around the same positions, labeled by `positionLabels:`: seaborn's hue and Roassal's added violin plots.
- `displayedAsLowHalf` or `displayedAsHighHalf` draws only half of each violin (two Booleans, not a Symbol), so that two `MRViolinPlot`s at the same positions compare two groups side by side.
- All violins share one color of the palette of their chart: the bodies are filled with it at 0.3 opacity (`alpha:` changes it) and the lines are drawn with it opaque. `faceColor:`, `edgeColor:` (the lines) and `color:` (both) take one color, or one per violin, as `MRFillBetweenPlot`; the line style messages of `TMRLineStyled` style the lines.
- The extrema are shown by default, the means, medians and quantiles are not: `showExtrema`/`hideExtrema`, `showMeans`/`hideMeans`, `showMedians`/`hideMedians` and `quantiles:` choose them.
- The bandwidth of the density estimates is an `MRBandwidth`: `bandwidthByScott` (the default), `bandwidthBySilverman` or `bandwidthFactor:`, as `MRDensityPlot`. `quantiles:` takes fractions for all violins, or one collection of fractions per violin.

## Usage

1. `MRViolinPlot class>>values:` (positions 1, 2, 3, ...) and `MRViolinPlot class>>values:positions:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. Each setter recomputes my statistics and rebuilds my patches.
3. My chart reads my patches for autoscaling and my `legendEntries` (a rectangle filled as my bodies).

## Implementation Notes

- My patches are drawn bodies first, then the lines: means, maxima, minima, bars, medians and quantiles, then the inner boxes: whiskers, boxes and medians.
- I have one slot and setter per option, hence many slots.
- Not supported yet: the shaded bands of Roassal's `showBands`.

## Invariants and Assumptions

- There is one position and, when widths are a collection, one width per dataset; set the data before them.
- Each dataset has at least two different values, otherwise its density cannot be estimated.

## Base examples

### baseRoassalColors

Two violins of the same data, one green, one blue, of a density going on beyond the values: Roassal's exampleViolinPlotColors.

![baseRoassalColors](images/MRViolinPlotRoassalExamples-baseRoassalColors.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRViolinPlot values: #( #( -5 12 12 13 14 14 15 24 ) #( -5 12 12 13 14 14 15 24 ) ))
		cut: 2;
		hideExtrema;
		alpha: 1;
		faceColor: { Color green. Color blue };
		bodyEdgeColor: Color black;
		edgeColor: Color black;
		yourself);
	yourself.
chart
```

### baseRoassalDays

Three groups of three violins, one per day: Roassal's exampleDays.

![baseRoassalDays](images/MRViolinPlotRoassalExamples-baseRoassalDays.png)

```smalltalk
| chart |
chart := MRChart new.
(MRViolinPlot
	 groups: {
			 #( #( 1 2 3 4 5 ) #( 5 6 7 5 10 ) #( 12 12 13 14 15 24 ) ).
			 #( #( 1 2 2 2 3 4 3 5 12 ) #( 1 12 7 10 11 11 15 10 ) #( 12 12 13 15 18 20 21 24 ) ).
			 #( #( 1 2 3 3 3 5 3 5 5 7 8 5 6 10 11 ) #( 12 7 10 11 11 13 10 11 12 11 15 16 ) #( 12 12 13 15 18 20 21 24 25 24 25 26 24 23 23 25 25 ) ) }
	 labels: #( 'Day 1' 'Day 2' 'Day 3' )) do: [ :each |
	chart addPlotter: (each
			 cut: 2;
			 hideExtrema;
			 alpha: 1;
			 bodyEdgeColor: Color black;
			 edgeColor: Color black;
			 yourself) ].
chart
```

### baseRoassalHorizontal

Two horizontal violins: Roassal's example03HorizontalVionlins.

![baseRoassalHorizontal](images/MRViolinPlotRoassalExamples-baseRoassalHorizontal.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRViolinPlot values: #( #( 6 8 7 5 7 11 9 ) #( 2 2 2 3 3 12 4 2 4 2 2 2 6 2 2 8 2 5 9 2 2 2 2 2 ) ))
		beHorizontal;
		cut: 2;
		hideExtrema;
		alpha: 1;
		bodyEdgeColor: Color black;
		edgeColor: Color black;
		yourself);
	yourself.
chart
```

### baseRoassalStyledBorders

Three violins outlined in red with dashes, and medians shown: Roassal's exampleStyleBorder.

![baseRoassalStyledBorders](images/MRViolinPlotRoassalExamples-baseRoassalStyledBorders.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRViolinPlot values: #( #( 12 12 13 15 18 20 21 24 ) #( 15 15 18 12 13 10 11 14 ) #( 14 14 16 12 13 10 11 14 ) ))
		cut: 2;
		hideExtrema;
		alpha: 1;
		bodyEdgeColor: { Color red. Color orange. Color green };
		bodyLineWidth: 2;
		lineStyleDashed;
		edgeColor: Color black;
		yourself);
	yourself.
chart
```

### baseSeabornTitanicAge

The ages of the passengers, one horizontal violin with its inner box: seaborn's default.

![baseSeabornTitanicAge](images/MRViolinPlotSeabornExamples-baseSeabornTitanicAge.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRViolinPlot values: (MRViolinPlotSeabornExamples titanicAgesByClass flatCollect: [ :each | each ]))
		beHorizontal;
		widths: 0.8;
		cut: 2;
		hideExtrema;
		color: MRViolinPlotSeabornExamples deepColors first;
		edgeColor: Color darkGray;
		yourself);
	xLabel: 'age';
	hideYTicks;
	yourself.
chart
```

### baseSeabornTitanicAgeByClass

The ages of the passengers of each class, horizontal violins along the age axis, with their inner boxes.

![baseSeabornTitanicAgeByClass](images/MRViolinPlotSeabornExamples-baseSeabornTitanicAgeByClass.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRViolinPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		beHorizontal;
		widths: 0.8;
		cut: 2;
		hideExtrema;
		color: MRViolinPlotSeabornExamples deepColors first;
		edgeColor: Color darkGray;
		positionLabels: #( 'First' 'Second' 'Third' );
		yourself);
	xLabel: 'age';
	yLabel: 'class';
	yourself.
chart
```

### baseSeabornTitanicDodged

The ages in each class of the passengers who died and who survived, side by side: seaborn's hue alive.

![baseSeabornTitanicDodged](images/MRViolinPlotSeabornExamples-baseSeabornTitanicDodged.png)

```smalltalk
| chart |
chart := MRChart new.
(MRViolinPlot groups: { (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1). (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) } labels: #( 'First' 'Second' 'Third' ))
	withIndexDo: [ :violins :index |
		chart addPlotter: (violins
				 cut: 2;
				 hideExtrema;
				 edgeColor: Color darkGray;
				 color: (MRViolinPlotSeabornExamples deepColors at: index);
				 label: (#( 'no' 'yes' ) at: index);
				 yourself) ].
chart := chart
	xLabel: 'class';
	yLabel: 'age';
	legend;
	yourself.
chart
```

### baseSeabornTitanicSplit

The same ages as split violins: who died on the left half, who survived on the right half, with their quartiles; seaborn's split=True, inner quart.

![baseSeabornTitanicSplit](images/MRViolinPlotSeabornExamples-baseSeabornTitanicSplit.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRViolinPlot values: (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1))
		displayedAsLowHalf;
		widths: 0.8;
		cut: 2;
		quantiles: #( 0.25 0.5 0.75 );
		hideExtrema;
		hideInnerBox;
		color: MRViolinPlotSeabornExamples deepColors first;
		positionLabels: #( 'First' 'Second' 'Third' );
		label: 'no';
		yourself);
	addPlotter: ((MRViolinPlot values: (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2))
		displayedAsHighHalf;
		widths: 0.8;
		cut: 2;
		quantiles: #( 0.25 0.5 0.75 );
		hideExtrema;
		hideInnerBox;
		color: MRViolinPlotSeabornExamples deepColors last;
		positionLabels: #( 'First' 'Second' 'Third' );
		label: 'yes';
		yourself);
	xLabel: 'class';
	yLabel: 'age';
	legend;
	yourself.
chart
```

### baseSixSpreads

Six violins of 100 normal values of mean 0 and deviations 1, 2, 4, 5, 7 and 8, at those positions.

![baseSixSpreads](images/MRViolinPlot-baseSixSpreads.png)

```smalltalk
| plot chart |
plot := MRViolinPlot values: MRViolinPlot basicsData positions: #( 1 2 4 5 7 8 ).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseThreeViolins

Three violins of growing spread.

![baseThreeViolins](images/MRViolinPlot-baseThreeViolins.png)

```smalltalk
| random plot chart |
random := Random seed: 3.
plot := MRViolinPlot values: ((1 to: 3) collect: [ :each |
		   (1 to: 200) collect: [ :index | random nextNormalMean: each deviation: each / 2 ] ]).
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRViolinPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Halves | `displayedAsBothHalves, displayedAsHighHalf, displayedAsLowHalf` | `#both` | Draw both halves of each violin, or only the half below or above its position, for split violins. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the violins up, or lay them along the x axis. |
| Extrema | `hideExtrema, showExtrema` | `#shown` | Draw lines at the minimum and maximum of each violin and a bar between them, or not. |
| Medians | `hideMedians, showMedians` | `#hidden` | Draw a line at the median of each violin, or not. |
| Inner box | `hideInnerBox, showInnerBox` | `#shown` | Draw inside each violin a box from its first to its third quartile, with whiskers and its median, or not. |
| Cut | `cut:` | `0` | Extend each body beyond its extreme values by this many kernel widths; 0 stops it at the values. |
| Body edge color | `bodyEdgeColor:` | `-` | Outline the bodies in this color, in the line style. |
| Body line width | `bodyLineWidth:` | `1` | Set the width of the outline of the bodies, in points. |
| Means | `hideMeans, showMeans` | `#hidden` | Draw a line at the mean of each violin, or not. |
| Bandwidth | `bandwidthByScott, bandwidthBySilverman` | `#scott` | Give the kernels of the density estimates the width of Scott's rule or of Silverman's rule. |
| Bandwidth factor | `bandwidthFactor:` | `0.3` | Give the kernels the width of the standard deviation times this factor: smaller shows more details. |
| Widths | `widths:` | `0.5` | Set the largest width of the violins, in data units. |
| Color | `color:` | `-` | Draw the bodies and the lines in this color. |
| Face color | `faceColor:` | `-` | Fill the bodies with this color. |
| Edge color | `edgeColor:` | `-` | Draw the lines (extrema, means, medians, quantiles) in this color. |
| Line width | `lineWidth:` | `1.5` | Set the width of the lines, in points. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the lines solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Halves

Draw both halves of each violin, or only the half below or above its position, for split violins. Shown on `baseSixSpreads`.

| `displayedAsBothHalves` | `displayedAsLowHalf` | `displayedAsHighHalf` |
| --- | --- | --- |
| ![both](images/MRViolinPlot-halves-both.png) | ![low](images/MRViolinPlot-halves-low.png) | ![high](images/MRViolinPlot-halves-high.png) |

### Orientation

Stand the violins up, or lay them along the x axis. Shown on `baseSixSpreads`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRViolinPlot-orientation-vertical.png) | ![horizontal](images/MRViolinPlot-orientation-horizontal.png) |

### Extrema

Draw lines at the minimum and maximum of each violin and a bar between them, or not. Shown on `baseSixSpreads`.

| `showExtrema` | `hideExtrema` |
| --- | --- |
| ![shown](images/MRViolinPlot-extrema-shown.png) | ![hidden](images/MRViolinPlot-extrema-hidden.png) |

### Medians

Draw a line at the median of each violin, or not. Shown on `baseSixSpreads`.

| `hideMedians` | `showMedians` |
| --- | --- |
| ![hidden](images/MRViolinPlot-medians-hidden.png) | ![shown](images/MRViolinPlot-medians-shown.png) |

### Inner box

Draw inside each violin a box from its first to its third quartile, with whiskers and its median, or not. Shown on `baseSixSpreads`.

| `showInnerBox` | `hideInnerBox` |
| --- | --- |
| ![shown](images/MRViolinPlot-innerBox-shown.png) | ![hidden](images/MRViolinPlot-innerBox-hidden.png) |

### Cut

Extend each body beyond its extreme values by this many kernel widths; 0 stops it at the values. Shown on `baseSixSpreads`.

| `cut: 0` | `cut: 2` |
| --- | --- |
| ![0](images/MRViolinPlot-cut-0.png) | ![2](images/MRViolinPlot-cut-2.png) |

### Body edge color

Outline the bodies in this color, in the line style. Shown on `baseSixSpreads`.

| `bodyEdgeColor: Color black` |
| --- |
| ![black](images/MRViolinPlot-bodyEdgeColor-black.png) |

### Body line width

Set the width of the outline of the bodies, in points. Shown on `baseSixSpreads`.

| `bodyLineWidth: 0` | `bodyLineWidth: 3` |
| --- | --- |
| ![0](images/MRViolinPlot-bodyLineWidth-0.png) | ![3](images/MRViolinPlot-bodyLineWidth-3.png) |

### Means

Draw a line at the mean of each violin, or not. Shown on `baseSixSpreads`.

| `hideMeans` | `showMeans` |
| --- | --- |
| ![hidden](images/MRViolinPlot-means-hidden.png) | ![shown](images/MRViolinPlot-means-shown.png) |

### Bandwidth

Give the kernels of the density estimates the width of Scott's rule or of Silverman's rule. Shown on `baseSixSpreads`.

| `bandwidthByScott` | `bandwidthBySilverman` |
| --- | --- |
| ![scott](images/MRViolinPlot-bandwidth-scott.png) | ![silverman](images/MRViolinPlot-bandwidth-silverman.png) |

### Bandwidth factor

Give the kernels the width of the standard deviation times this factor: smaller shows more details. Shown on `baseSixSpreads`.

| `bandwidthFactor: 0.1` | `bandwidthFactor: 1` |
| --- | --- |
| ![0.1](images/MRViolinPlot-bandwidthFactor-0.1.png) | ![1](images/MRViolinPlot-bandwidthFactor-1.png) |

### Widths

Set the largest width of the violins, in data units. Shown on `baseSixSpreads`.

| `widths: 0.3` | `widths: 0.9` |
| --- | --- |
| ![0.3](images/MRViolinPlot-widths-0.3.png) | ![0.9](images/MRViolinPlot-widths-0.9.png) |

### Color

Draw the bodies and the lines in this color. Shown on `baseSixSpreads`.

| `color: Color black` |
| --- |
| ![black](images/MRViolinPlot-color-black.png) |

### Face color

Fill the bodies with this color. Shown on `baseSixSpreads`.

| `faceColor: Color gray` |
| --- |
| ![gray](images/MRViolinPlot-faceColor-gray.png) |

### Edge color

Draw the lines (extrema, means, medians, quantiles) in this color. Shown on `baseSixSpreads`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRViolinPlot-edgeColor-black.png) |

### Line width

Set the width of the lines, in points. Shown on `baseSixSpreads`.

| `lineWidth: 1.5` | `lineWidth: 4` |
| --- | --- |
| ![1.5](images/MRViolinPlot-lineWidth-1.5.png) | ![4](images/MRViolinPlot-lineWidth-4.png) |

### Line style

Draw the lines solid, with dashes, dots, or both. Shown on `baseSixSpreads`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRViolinPlot-lineStyle-solid.png) | ![dashed](images/MRViolinPlot-lineStyle-dashed.png) | ![dotted](images/MRViolinPlot-lineStyle-dotted.png) | ![dashdot](images/MRViolinPlot-lineStyle-dashdot.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseSixSpreads`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRViolinPlot-alpha-0.4.png) | ![1](images/MRViolinPlot-alpha-1.png) |

## API

### instance creation (class side)

- `groups: someGroups labels: someStrings`: Answer one violin plot per group of someGroups, dodged side by side at the positions 1, 2, 3, ... labeled someStrings: each group holds one collection of numbers per position. Add them all to a chart, which gives each the next color of its palette. As Roassal's added violin plots and seaborn's hue.
- `values: aCollection`: Answer violins of the data aCollection (a collection of numbers for one violin, or one collection per violin) at the positions 1, 2, 3, ...
- `values: aCollection positions: someNumbers`: Answer violins of the data aCollection (a collection of numbers for one violin, or one collection per violin) at the positions someNumbers, one per violin.

### accessing

- `bandwidth`: Answer the `MRBandwidth` of the kernels of my density estimates.
- `cut`
- `cut: aNumber`: Extend each body beyond its smallest and largest values by aNumber kernel widths, where the density goes on: 0, the default, stops it at the values; seaborn uses 2.
- `faceColor: aColorOrCollection`: Set the color of the bodies: one for all violins or one per violin.
- `isHorizontal`
- `lineWidth: aNumberOfPoints`: Set the width of the lines in points (1.5 by default).
- `parts`: Answer my patches by role: #bodies, #means, #maxima, #minima, #bars, #medians, #quantiles, #innerWhiskers, #innerBoxes and #innerMedians.
- `points: anInteger`: Set at how many points the density of each violin is estimated (100 by default).
- `positionLabels`
- `positionLabels: someStrings`: Label my positions with someStrings, one per position, instead of their numbers.
- `positions`: Answer where the violins are on the position axis: the given positions, or 1, 2, 3, ...
- `positions: aCollectionOfNumbersOrNil`: Set where the violins are on the position axis, one per violin (1, 2, 3, ... by default).
- `quantiles`
- `quantiles: aCollection`: Draw a line at each quantile, given as fractions between 0 and 1: one collection for all violins, or one collection per violin.
- `statistics`: Answer the `MRViolinStatistics` of each violin.
- `values: aCollection`: Set the data: a collection of numbers for one violin, or one collection of numbers per violin.
- `widths`
- `widths: aNumberOrCollection`: Set the largest width of the violins, in data units: one number for all (0.5 by default) or one per violin.

### accessing - data

- `values`: Answer my datasets, one array of numbers per violin.

### accessing - style

- `bodyEdgeColor`
- `bodyEdgeColor: aColorOrCollection`: Outline the bodies in this color, one for all violins or one per violin, in my line style. Without it, a body is outlined in its own color.
- `bodyLineWidth`
- `bodyLineWidth: aNumberOfPoints`: Set the width of the outline of the bodies, in points (1 by default); 0 removes it.
- `color: aColorOrCollection`: Set the color of the bodies and of the lines: one for all violins or one per violin.
- `edgeColor`
- `edgeColor: aColorOrCollection`: Set the color of the lines (extrema, means, medians and quantiles): one for all violins or one per violin.
- `faceColor`
- `lineStyle`
- `lineWidth`

### axes

- `legendEntries`: Answer my label with a rectangle filled as my bodies.
- `managedTicksOn: anAxis`: Answer a tick at each of my positions on my position axis, labeled by my position labels, else by the position.
- `positionAxis`: Answer the axis along which my violins are placed.

### options

- `beHorizontal`: Lay the violins along the x axis, their values on it and their positions on the y axis.
- `beVertical`: Stand the violins up, their values on the y axis, the default.

### options - bandwidth

- `bandwidthByScott`: Give the kernels of the density estimates the width of Scott's rule, the default (see `MRBandwidth`).
- `bandwidthBySilverman`: Give the kernels of the density estimates the width of Silverman's rule.
- `bandwidthFactor: aNumber`: Give the kernels of the density estimates the width of the sample standard deviation times aNumber.

### options - groups

- `dodgedAt: anIndex among: aCount`: Make me the violin plot anIndex of aCount drawn side by side at the same positions: each takes 1/aCount of the width, shifted from the position so that the group is centered on it. As seaborn's hue and Roassal's added violin plots.

### options - halves

- `displayedAsBothHalves`: Draw both halves of each violin, the default.
- `displayedAsHighHalf`: Draw only the half of each violin above or right of its position.
- `displayedAsLowHalf`: Draw only the half of each violin below or left of its position: with another plot displayed as high halves at the same positions, it makes split violins.

### options - lines

- `hideExtrema`: Draw neither the extrema nor the bar between them.
- `hideInnerBox`: Draw no box inside the violins.
- `hideMeans`: Draw no line at the means, the default.
- `hideMedians`: Draw no line at the medians, the default.
- `showExtrema`: Draw lines at the minimum and maximum of each violin and a bar between them, the default.
- `showInnerBox`: Draw inside each violin a narrow box from its first to its third quartile, whiskers out to 1.5 interquartile ranges, and its median as a white line, the default. As the violins of seaborn and Roassal.
- `showMeans`: Draw a line at the mean of each violin.
- `showMedians`: Draw a line at the median of each violin.

### testing

- `showsExtrema`
- `showsHighHalf`: Answer whether the half of each violin above or right of its position is drawn.
- `showsInnerBox`
- `showsLowHalf`: Answer whether the half of each violin below or left of its position is drawn.
- `showsMeans`
- `showsMedians`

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
