# MRDotIntervalPlot

I am a dot and interval plot, also called a forest plot: for each category, one dot per series (`MRDotIntervalSeries`) at its value, on a line from the low to the high end of its interval, such as a mean and its confidence interval. The dots of a category are spread across it so that the series can be compared side by side. Each dot is an `MRMarkerPatch` (a circle outlined in white) and each interval an `MRPolygonPatch`.

## Examples

```
MRDotIntervalPlot exampleBenchmarks.
MRDotIntervalPlot exampleVertical
```

## Design Rationale

- I follow `MRBarPlot`: my class creates me with my categories (`MRDotIntervalPlot class>>categories:`), `addSeries:values:lows:highs:` adds each series and answers it, and what describes a measure (label, color, alpha) belongs to the series, what describes the layout (`width:`, `markerSize:`, `lineWidth:`, `beHorizontal` / `beVertical`) to me.
- Horizontal is my default, unlike `MRBarPlot`: the categories are often long names (benchmarks, studies), easier to read on the y axis.
- The series spread evenly over `width:` of their category, the first one lowest (leftmost when vertical), as the series of a grouped bar plot.
- A nil value leaves its category empty for that series, so that missing measures need no other data.
- I draw no line at 0: my chart does (`MRChart>>showXZeroLine`, `MRChart>>showYZeroLine`).

## Usage

1. My class creates me, `addSeries:values:lows:highs:` adds the series, and `MRChart>>addPlotter:` gives me one color of its palette per series (`colorCount`).
2. My chart reads my `managedTicksOn:` (the categories at 0, 1, 2… on my position axis), my `requiredValuesOn:` (half a category of room around them) and my `legendEntries` (one per series with a label not starting with an underscore).

- I am mutable: each setter, mine or of a series, rebuilds my patches.
- Each dot knows its series (`dataset`), its category (`index`) and its value (`amount`), so that a handler given to `whenPatch:do:` can tell them apart.

## Implementation Notes

- `showBands` shades every other category with an `MRBandPatch`, which spans the value axis whatever its limits and does not widen it.
- Not supported yet: text annotations next to a category.

## Invariants and Assumptions

- Each series has one value, low and high per category; `addSeries:values:lows:highs:` checks it.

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
plot := plot.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseShadedBenchmarks

The benchmarks of `baseBenchmarks`, every other one shaded.

![baseShadedBenchmarks](images/MRDotIntervalPlot-baseShadedBenchmarks.png)

```smalltalk
| plot chart |
plot := self baseBenchmarks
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

### accessing - data

- `addSeries: aString values: valueNumbers lows: lowNumbers highs: highNumbers`: Add a series named aString, with in each category a value, drawn as a dot, and the low and high ends of its interval, and answer it (an `MRDotIntervalSeries`), to style it. A nil value leaves its category empty.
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

### axes

- `colorCount`: Answer one color of the palette per series.
- `legendEntries`: Answer one entry per series, except those whose label is missing or starts with an underscore.
- `managedTicksOn: anAxis`: Answer a tick at each category on my position axis, named by it.
- `positionAxis`: Answer the axis (#x or #y) along which my categories are placed.
- `requiredValuesOn: anAxis`: Answer room for half a category around the first and last ones on my position axis.

### options

- `beHorizontal`: Place my categories along the y axis and my values along the x axis, the default.
- `beVertical`: Place my categories along the x axis and my values along the y axis.
- `hideBands`: Draw no shaded bands behind my categories, the default.
- `showBands`: Shade every other category, from the first one, across the whole value axis, to guide the eye along the rows.

## API inherited from MRPlotter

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
