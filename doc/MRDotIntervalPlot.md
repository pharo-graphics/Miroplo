# MRDotIntervalPlot

I am a dot and interval plot, also called a forest plot: for each category, one dot per series (`MRDotIntervalSeries`) at its value, on a line from the low to the high end of its interval, such as a mean and its confidence interval. The dots of a category are spread across it so that the series can be compared side by side. Each dot is an `MRMarkerPatch` (a circle outlined in white by default) and each interval an `MRPolygonPatch`. A series added with `addSeries:values:` has no intervals: I am then a dot plot (`MRDotIntervalPlotPlotlyExamples`).

## Examples

```
MRDotIntervalPlot exampleBenchmarks.
MRDotIntervalPlot exampleVertical
```

## Design Rationale

- Seaborn's pointplot is not a class of its own: `MRDotIntervalPlot class>>pointsOf:by:` and `pointsOf:by:hue:` group observations by category, each series (`addSeries:samples:`) keeping its observations and taking their means as values and an `MRErrorInterval` around them as intervals (`errorInterval:`, `showConfidenceIntervals`, `showStandardDeviations`, `showStandardErrors`); `joinDots` joins the dots of each series with a line.
- I follow `MRBarPlot`: my class creates me with my categories (`MRDotIntervalPlot class>>categories:`), `addSeries:values:lows:highs:` adds each series and answers it, and what describes a measure (label, color, alpha) belongs to the series, what describes the layout (`width:`, `markerSize:`, `lineWidth:`, `beHorizontal` / `beVertical`) to me.
- Horizontal is my default, unlike `MRBarPlot`: the categories are often long names (benchmarks, studies), easier to read on the y axis.
- The series spread evenly over `width:` of their category, the first one lowest (leftmost when vertical), as the series of a grouped bar plot.
- With `width: 0` all the series of a category are on one line, as in Plotly's dot plots. It stays a setting rather than the default without intervals, so that adding a series never moves the others.
- `texts:` of a series writes a text by each of its dots, at my `textPosition:`, with an `MRPointLabel` per dot (my `annotations`).
- A nil value leaves its category empty for that series, so that missing measures need no other data.
- I draw no line at 0: my chart does (`MRChart>>showXZeroLine`, `MRChart>>showYZeroLine`).

## Usage

1. My class creates me, `addSeries:values:lows:highs:` adds the series, and `MRChart>>addPlotter:` gives me one color of its palette per series (`colorCount`).
2. My chart reads my `managedTicksOn:` (the categories at 0, 1, 2… on my position axis), my `requiredValuesOn:` (half a category of room around them) and my `legendEntries` (one per series with a label not starting with an underscore).

- I am mutable: each setter, mine or of a series, rebuilds my patches.
- Each dot knows its series (`dataset`), its category (`index`) and its value (`amount`), so that a handler given to `whenPatch:do:` can tell them apart.

## Implementation Notes

- `showBands` shades every other category with an `MRBandPatch`, which spans the value axis whatever its limits and does not widen it.

## Invariants and Assumptions

- Each series has one value per category, and one low and high per category or none; `addSeries:values:lows:highs:` checks it.

## Base examples

### baseBenchmarks

Three series of means and intervals over four benchmarks.

![baseBenchmarks](images/MRDotIntervalPlot-baseBenchmarks.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot categories: #( 'Queens' 'List' 'NBody' 'Bounce' ).
plot
	addSeries: 'baseline'
	values: #( -1.2 -0.2 -2.6 4.8 )
	lows: #( -2.4 -2.1 -5.8 2.4 )
	highs: #( 0.5 2.7 3.6 6.4 );
	addSeries: 'tuned'
	values: #( -2 -0.3 -2.7 3.2 )
	lows: #( -2.8 -2.1 -5.7 0.8 )
	highs: #( -0.4 2.7 3 6.6 );
	addSeries: 'optimized'
	values: #( -2.3 -0.8 3 7 )
	lows: #( -4.6 -0.8 -5.5 6.3 )
	highs: #( 0 1.1 6.3 7.5 ).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseLabeledBenchmarks

The benchmarks of baseBenchmarks, the mean of the optimized series written above its dot.

![baseLabeledBenchmarks](images/MRDotIntervalPlot-baseLabeledBenchmarks.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot categories: #( 'Queens' 'List' 'NBody' 'Bounce' ).
plot
	addSeries: 'baseline'
	values: #( -1.2 -0.2 -2.6 4.8 )
	lows: #( -2.4 -2.1 -5.8 2.4 )
	highs: #( 0.5 2.7 3.6 6.4 );
	addSeries: 'tuned'
	values: #( -2 -0.3 -2.7 3.2 )
	lows: #( -2.8 -2.1 -5.7 0.8 )
	highs: #( -0.4 2.7 3 6.6 ).
(plot
	 addSeries: 'optimized'
	 values: #( -2.3 -0.8 3 7 )
	 lows: #( -4.6 -0.8 -5.5 6.3 )
	 highs: #( 0 1.1 6.3 7.5 )) texts: #( '-2.3' '-0.8' '+3.0' '+7.0' ).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyBasicDotPlot



![basePlotlyBasicDotPlot](images/MRDotIntervalPlotPlotlyExamples-basePlotlyBasicDotPlot.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot categories: #( 'South Korea' 'China' 'Canada' ).
plot
	width: 0;
	markerSize: 10.
(plot addSeries: 'gold' values: #( 24 10 9 )) marker: MRMarker circle.
(plot addSeries: 'silver' values: #( 13 15 12 )) marker: MRMarker diamond.
(plot addSeries: 'bronze' values: #( 11 8 12 )) marker: MRMarker square.
chart := MRChart new
	  addPlotter: plot;
	  xLabel: 'count';
	  yLabel: 'nation';
	  legend;
	  yourself.
chart
```

### basePlotlyGenderEarnings



![basePlotlyGenderEarnings](images/MRDotIntervalPlotPlotlyExamples-basePlotlyGenderEarnings.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot categories: #( 'Brown' 'NYU' 'Notre Dame' 'Cornell' 'Tufts' 'Yale' 'Dartmouth' 'Chicago' 'Columbia' 'Duke' 'Georgetown' 'Princeton' 'U.Penn' 'Stanford' 'MIT' 'Harvard' ).
plot width: 0.
plot addSeries: 'Men' values: #( 92 94 100 107 112 114 114 118 119 124 131 137 141 151 152 165 ).
plot addSeries: 'Women' values: #( 72 67 73 80 76 79 84 78 86 93 94 90 92 96 94 112 ).
chart := MRChart new
	  addPlotter: plot;
	  title: 'Gender Earnings Disparity';
	  xLabel: 'Annual Salary (in thousands)';
	  yLabel: 'school';
	  legend;
	  legendLocation: #lowerRight;
	  yourself.
chart
```

### basePlotlyGenderEarningsGraphObjects



![basePlotlyGenderEarningsGraphObjects](images/MRDotIntervalPlotPlotlyExamples-basePlotlyGenderEarningsGraphObjects.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot categories: #( 'Brown' 'NYU' 'Notre Dame' 'Cornell' 'Tufts' 'Yale' 'Dartmouth' 'Chicago' 'Columbia' 'Duke' 'Georgetown' 'Princeton' 'U.Penn' 'Stanford' 'MIT' 'Harvard' ).
plot
	width: 0;
	markerSize: 12.
(plot addSeries: 'Women' values: #( 72 67 73 80 76 79 84 78 86 93 94 90 92 96 94 112 ))
	color: (Color r: 220 g: 20 b: 60 range: 255).
(plot addSeries: 'Men' values: #( 92 94 100 107 112 114 114 118 119 124 131 137 141 151 152 165 ))
	color: (Color r: 255 g: 215 b: 0 range: 255).
chart := MRChart new
	  addPlotter: plot;
	  title: 'Gender Earnings Disparity';
	  xLabel: 'Annual Salary (in thousands)';
	  yLabel: 'School';
	  legend;
	  legendLocation: #lowerRight;
	  yourself.
chart
```

### basePlotlyStyledCategoricalDotPlot



![basePlotlyStyledCategoricalDotPlot](images/MRDotIntervalPlotPlotlyExamples-basePlotlyStyledCategoricalDotPlot.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot categories: #( 'Switzerland (2011)' 'Chile (2013)' 'Japan (2014)' 'United States (2012)' 'Slovenia (2014)' 'Canada (2011)' 'Poland (2010)' 'Estonia (2015)' 'Luxembourg (2013)' 'Portugal (2011)' ).
plot
	width: 0;
	markerSize: 16.
(plot addSeries: 'Percent of estimated voting age population' values: #( 40 45.7 52 53.6 54.1 54.2 54.5 54.7 55.1 56.6 ))
	color: ((Color r: 156 g: 165 b: 196 range: 255) alpha: 0.95);
	markerEdgeColor: (Color r: 156 g: 165 b: 196 range: 255).
(plot addSeries: 'Percent of estimated registered voters' values: #( 49.1 42 52.7 84.3 51.7 61.1 55.3 64.2 91.1 58.9 ))
	color: ((Color r: 204 g: 204 b: 204 range: 255) alpha: 0.95);
	markerEdgeColor: (Color r: 217 g: 217 b: 217 range: 255).
chart := MRChart new
	  addPlotter: plot;
	  title: 'Votes cast for ten lowest voting age population in OECD countries';
	  xTicks: (40 to: 90 by: 10);
	  legend;
	  legendLocation: #lowerRight;
	  yourself.
chart
```

### baseSeabornTitanicAges

The mean age of the Titanic passengers per class, of those who died and those who survived, with 95% confidence intervals: seaborn's pointplot(titanic, x='class', y='age', hue='alive').

![baseSeabornTitanicAges](images/MRDotIntervalPlot-baseSeabornTitanicAges.png)

```smalltalk
| rows plot chart |
rows := MRViolinPlotSeabornExamples titanicRows.
plot := MRDotIntervalPlot pointsOf: rows first by: rows second hue: rows third.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornTitanicAgesDeviations

The point plot of `baseSeabornTitanicAges` with one standard deviation around each mean, horizontal and without lines: seaborn's pointplot(..., errorbar='sd', linestyle='none', orient='h').

![baseSeabornTitanicAgesDeviations](images/MRDotIntervalPlot-baseSeabornTitanicAgesDeviations.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot baseSeabornTitanicAges
	  showStandardDeviations;
	  separateDots;
	  beHorizontal;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseShadedBenchmarks

The benchmarks of `baseBenchmarks`, every other one shaded.

![baseShadedBenchmarks](images/MRDotIntervalPlot-baseShadedBenchmarks.png)

```smalltalk
| plot chart |
plot := MRDotIntervalPlot baseBenchmarks
	  showBands;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRDotIntervalPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Orientation | `beHorizontal, beVertical` | `#horizontal` | Put the categories on the y axis and the values along the x axis, or the other way around. |
| Bands | `hideBands, showBands` | `false` | Shade every other category across the whole value axis. |
| Band color | `bandColor:` | `-` | Set the color of the shaded bands. |
| Width | `width:` | `0.6` | Set the part of its category over which the series are spread. |
| Marker size | `markerSize:` | `8` | Set the diameter of the dots, in points. |
| Line width | `lineWidth:` | `2` | Set the thickness of the intervals, in points. |
| Join dots | `joinDots, separateDots` | `false` | Join the dots of each series with a line, as a point plot. |
| Error interval | `showConfidenceIntervals, showStandardDeviations, showStandardErrors` | `#confidence` | For series of observations: draw around each mean its 95% confidence interval, one standard deviation or one standard error. |
| Text position | `textPosition:` | `#topCenter` | Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Orientation

Put the categories on the y axis and the values along the x axis, or the other way around. Shown on `baseBenchmarks`.

| `beHorizontal` | `beVertical` |
| --- | --- |
| ![horizontal](images/MRDotIntervalPlot-orientation-horizontal.png) | ![vertical](images/MRDotIntervalPlot-orientation-vertical.png) |

### Bands

Shade every other category across the whole value axis. Shown on `baseBenchmarks`.

| `hideBands` | `showBands` |
| --- | --- |
| ![false](images/MRDotIntervalPlot-bandsShown-false.png) | ![true](images/MRDotIntervalPlot-bandsShown-true.png) |

### Band color

Set the color of the shaded bands. Shown on `baseShadedBenchmarks`.

| `bandColor: Color paleBlue` |
| --- |
| ![paleBlue](images/MRDotIntervalPlot-bandColor-paleBlue.png) |

### Width

Set the part of its category over which the series are spread. Shown on `baseBenchmarks`.

| `width: 0` | `width: 0.6` | `width: 0.9` |
| --- | --- | --- |
| ![0](images/MRDotIntervalPlot-width-0.png) | ![0.6](images/MRDotIntervalPlot-width-0.6.png) | ![0.9](images/MRDotIntervalPlot-width-0.9.png) |

### Marker size

Set the diameter of the dots, in points. Shown on `baseBenchmarks`.

| `markerSize: 5` | `markerSize: 8` | `markerSize: 12` |
| --- | --- | --- |
| ![5](images/MRDotIntervalPlot-markerSize-5.png) | ![8](images/MRDotIntervalPlot-markerSize-8.png) | ![12](images/MRDotIntervalPlot-markerSize-12.png) |

### Line width

Set the thickness of the intervals, in points. Shown on `baseBenchmarks`.

| `lineWidth: 1` | `lineWidth: 2` | `lineWidth: 4` |
| --- | --- | --- |
| ![1](images/MRDotIntervalPlot-lineWidth-1.png) | ![2](images/MRDotIntervalPlot-lineWidth-2.png) | ![4](images/MRDotIntervalPlot-lineWidth-4.png) |

### Join dots

Join the dots of each series with a line, as a point plot. Shown on `baseSeabornTitanicAges`.

| `separateDots` | `joinDots` |
| --- | --- |
| ![false](images/MRDotIntervalPlot-joinsDots-false.png) | ![true](images/MRDotIntervalPlot-joinsDots-true.png) |

### Error interval

For series of observations: draw around each mean its 95% confidence interval, one standard deviation or one standard error. Shown on `baseSeabornTitanicAges`.

| `showConfidenceIntervals` | `showStandardDeviations` | `showStandardErrors` |
| --- | --- | --- |
| ![confidence](images/MRDotIntervalPlot-errorInterval-confidence.png) | ![deviation](images/MRDotIntervalPlot-errorInterval-deviation.png) | ![error](images/MRDotIntervalPlot-errorInterval-error.png) |

### Text position

Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. Shown on `baseLabeledBenchmarks`.

| `textPosition: #topLeft` | `textPosition: #topCenter` | `textPosition: #topRight` | `textPosition: #middleLeft` | `textPosition: #middleCenter` | `textPosition: #middleRight` | `textPosition: #bottomLeft` | `textPosition: #bottomCenter` | `textPosition: #bottomRight` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ![topLeft](images/MRDotIntervalPlot-textPosition-topLeft.png) | ![topCenter](images/MRDotIntervalPlot-textPosition-topCenter.png) | ![topRight](images/MRDotIntervalPlot-textPosition-topRight.png) | ![middleLeft](images/MRDotIntervalPlot-textPosition-middleLeft.png) | ![middleCenter](images/MRDotIntervalPlot-textPosition-middleCenter.png) | ![middleRight](images/MRDotIntervalPlot-textPosition-middleRight.png) | ![bottomLeft](images/MRDotIntervalPlot-textPosition-bottomLeft.png) | ![bottomCenter](images/MRDotIntervalPlot-textPosition-bottomCenter.png) | ![bottomRight](images/MRDotIntervalPlot-textPosition-bottomRight.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseBenchmarks`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRDotIntervalPlot-alpha-0.4.png) | ![1](images/MRDotIntervalPlot-alpha-1.png) |

## Parameters of MRDotIntervalSeries (shown on the first one)

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Color | `color:` | `-` | Set the color of my dots and intervals. Without it, they take the color my plot gets from the palette of its chart for me. |
| Alpha | `alpha:` | `1` | Set the opacity of this series alone; by default it is that of the plot. |

### Color

Set the color of my dots and intervals. Without it, they take the color my plot gets from the palette of its chart for me. Shown on `baseBenchmarks`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRDotIntervalSeries-color-orange.png) | ![gray](images/MRDotIntervalSeries-color-gray.png) |

### Alpha

Set the opacity of this series alone; by default it is that of the plot. Shown on `baseBenchmarks`.

| `alpha: 0.5` | `alpha: 1` |
| --- | --- |
| ![0.5](images/MRDotIntervalSeries-alpha-0.5.png) | ![1](images/MRDotIntervalSeries-alpha-1.png) |

## API

### instance creation (class side)

- `categories: aCollection`: Answer a dot and interval plot of one row per element of aCollection, placed at 0, 1, 2... and named by it on the position axis. Add its series with addSeries:values:lows:highs:.
- `pointsOf: someValues by: someLabels`: Answer a point plot: one category per distinct label of someLabels, in the order of their first occurrence, with the mean of the values of its rows and a 95% confidence interval around it, as seaborn's pointplot. someValues and someLabels have one element per row.
- `pointsOf: someValues by: someLabels hue: otherLabels`: Answer a point plot of someValues by someLabels, with one series per distinct label of otherLabels, each joining the means of its rows in every category (seaborn's pointplot with hue).

### accessing

- `addSeries: aString samples: someSamples`: Add a series named aString summarizing the observations of each category (one collection of numbers per category, empty when it has none): its value is their mean, its interval the one of my error interval (a 95% confidence interval by default), and answer it.
- `annotations`: Answer the label of each dot whose series was given texts.
- `errorInterval`

### accessing - data

- `addSeries: aString values: valueNumbers`: Add a series named aString, with in each category a value drawn as a dot, without interval (a dot plot), and answer it (an `MRDotIntervalSeries`), to style it. A nil value leaves its category empty.
- `addSeries: aString values: valueNumbers lows: lowNumbers highs: highNumbers`: Add a series named aString, with in each category a value, drawn as a dot, and the low and high ends of its interval, and answer it (an `MRDotIntervalSeries`), to style it. A nil value leaves its category empty. Empty lows and highs draw no interval (see addSeries:values:).
- `categories`
- `series`

### accessing - options

- `bandsShown`
- `isHorizontal`: Answer whether my categories are on the y axis, the default.
- `width`
- `width: aNumber`: Set the part of its category over which the series are spread, between 0 and 1: 0 puts them on one line.

### accessing - style

- `bandColor`
- `bandColor: aColor`: Set the color of the shaded bands; by default a light, translucent gray that lets the grid show through.
- `lineWidth: aNumber`: Set the thickness of the intervals, in points.
- `markerSize: aNumber`: Set the diameter of the dots, in points.

### accessing - texts

- `textPosition: aSymbol`: Write the texts of my series at this position around their dot: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition).

### axes

- `colorCount`: Answer one color of the palette per series.
- `legendEntries`: Answer one entry per series, except those whose label is missing or starts with an underscore.
- `managedTicksOn: anAxis`: Answer a tick at each category on my position axis, named by it.
- `positionAxis`: Answer the axis (#x or #y) along which my categories are placed.
- `requiredValuesOn: anAxis`: Answer room for half a category around the first and last ones on my position axis.

### configuring

- `errorInterval: anErrorInterval`: Set the interval drawn around the mean of the series summarizing observations: an MRConfidenceInterval (the default, at 95%), an MRStandardDeviationInterval or an MRStandardErrorInterval.
- `joinDots`: Join the dots of each series, from category to category, with a line in its color (seaborn's pointplot).
- `separateDots`: Leave the dots of each series apart, the default.
- `showConfidenceIntervals`: Draw around each mean its 95% confidence interval, the default (see errorInterval:).
- `showStandardDeviations`: Draw around each mean one standard deviation of the observations on each side (see errorInterval:).
- `showStandardErrors`: Draw around each mean one standard error on each side (see errorInterval:).

### options

- `beHorizontal`: Place my categories along the y axis and my values along the x axis, the default.
- `beVertical`: Place my categories along the x axis and my values along the y axis.
- `hideBands`: Draw no shaded bands behind my categories, the default.
- `showBands`: Shade every other category, from the first one, across the whole value axis, to guide the eye along the rows.

### testing

- `joinsDots`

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
