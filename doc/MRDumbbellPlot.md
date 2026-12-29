# MRDumbbellPlot

I am a dumbbell plot: for each category, the dots of two (or more) series on one line, joined by a thick segment from the lowest value to the highest one, painted with a gradient between the colors of the series at its ends. I compare two measures per category, such as the values of women and men at each education level.

## Examples

```
MRDumbbellPlot exampleEducationLevels
```

## Design Rationale

- I am a `MRDotIntervalPlot` whose series have no intervals (`addSeries:values:`): I keep its categories, series, markers, orientation, bands and texts, and add my segments through its `newSegments` hook, drawn after the bands and before the dots. My `width` is 0, so that the dots of a category are on one line.
- A segment is an open `MRPolygonPatch` whose border is a `BlLinearGradientPaint`. Its colors are those of the series at its ends, half transparent (`segmentAlpha`), so the dots stand out. A Bloc gradient is laid in the coordinates of its element, so the segment lays it from its low end to its high end each time its element is laid out (`layGradient:along:`): left to right, or bottom to top when vertical.
- `showValues` writes each value in the color of its series on the outer side of its category: before the lowest value, after the others (above and below when vertical), `markerSize / 2 + 3` points from the center of the dot to clear it (`MRPointLabel>>distance:`). `valueFormat:` formats the values, as `MRBarPlot>>valueFormat:`.
- `showSeriesNames` names each series once, on the top row (my last category), beyond its value, instead of a legend: the name and the value are one `MRPointLabel`, so they never overlap.

## Usage

1. `MRDotIntervalPlot class>>categories:` creates me, `addSeries:values:` adds each series and answers it to style it, and `MRChart>>addPlotter:` adds me to a chart, as `MRDumbbellPlot class>>exampleEducationLevels` does; see `MRDotIntervalPlot` for the rest.
2. My chart reads my `annotations`: the texts of my series, then my values and series names.

- I am mutable: each setter rebuilds my patches and labels.

## Invariants and Assumptions

- A category with fewer than two values has no segment.

## Base examples

### baseEducationLevels

A dumbbell plot of the values of women and men at eight education levels, the lowest level on the top row, each value written on the outer side of its dot and the series named on the top row instead of a legend, after a Plotly chart.

![baseEducationLevels](images/MRDumbbellPlot-baseEducationLevels.png)

```smalltalk
| plot chart |
plot := MRDumbbellPlot categories: #( 'Doctorate Degree' 'Master''s Degree' 'Bachelor''s Degree' 'Associate Degree' 'Some college, no degree' 'High School' '9th 12th (no degree)' 'Less Than 9th Grade' ).
(plot addSeries: 'Women' values: #( 91 69 54 38 35 29 22 21 ))
	color: (Color r: 211 g: 84 b: 0 range: 255).
(plot addSeries: 'Men' values: #( 151 99 84 56 53 47 37 34 ))
	color: (Color r: 31 g: 112 b: 101 range: 255).
plot
	showValues;
	showSeriesNames.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseShadedEducationLevels

The education levels of baseEducationLevels with every other level shaded.

![baseShadedEducationLevels](images/MRDumbbellPlot-baseShadedEducationLevels.png)

```smalltalk
| plot chart |
plot := MRDumbbellPlot baseEducationLevels
	  showBands;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRDumbbellPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Orientation | `beHorizontal, beVertical` | `#horizontal` | Put the categories on the y axis and the values along the x axis, or the other way around. |
| Bands | `hideBands, showBands` | `false` | Shade every other category across the whole value axis. |
| Band color | `bandColor:` | `-` | Set the color of the shaded bands. |
| Marker size | `markerSize:` | `10` | Set the diameter of the dots, in points. |
| Segment width | `segmentWidth:` | `6` | Set the width of the segments joining the dots of a category, in points. |
| Values | `hideValues, showValues` | `true` | Write each value next to its dot, on the outer side of its category. |
| Series names | `hideSeriesNames, showSeriesNames` | `true` | Write the name of each series on the top row, instead of a legend. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Orientation

Put the categories on the y axis and the values along the x axis, or the other way around. Shown on `baseEducationLevels`.

| `beHorizontal` | `beVertical` |
| --- | --- |
| ![horizontal](images/MRDumbbellPlot-orientation-horizontal.png) | ![vertical](images/MRDumbbellPlot-orientation-vertical.png) |

### Bands

Shade every other category across the whole value axis. Shown on `baseEducationLevels`.

| `hideBands` | `showBands` |
| --- | --- |
| ![false](images/MRDumbbellPlot-bandsShown-false.png) | ![true](images/MRDumbbellPlot-bandsShown-true.png) |

### Band color

Set the color of the shaded bands. Shown on `baseShadedEducationLevels`.

| `bandColor: Color paleBlue` |
| --- |
| ![paleBlue](images/MRDumbbellPlot-bandColor-paleBlue.png) |

### Marker size

Set the diameter of the dots, in points. Shown on `baseEducationLevels`.

| `markerSize: 6` | `markerSize: 14` |
| --- | --- |
| ![6](images/MRDumbbellPlot-markerSize-6.png) | ![14](images/MRDumbbellPlot-markerSize-14.png) |

### Segment width

Set the width of the segments joining the dots of a category, in points. Shown on `baseEducationLevels`.

| `segmentWidth: 2` | `segmentWidth: 12` |
| --- | --- |
| ![2](images/MRDumbbellPlot-segmentWidth-2.png) | ![12](images/MRDumbbellPlot-segmentWidth-12.png) |

### Values

Write each value next to its dot, on the outer side of its category. Shown on `baseEducationLevels`.

| `hideValues` | `showValues` |
| --- | --- |
| ![false](images/MRDumbbellPlot-valuesShown-false.png) | ![true](images/MRDumbbellPlot-valuesShown-true.png) |

### Series names

Write the name of each series on the top row, instead of a legend. Shown on `baseEducationLevels`.

| `hideSeriesNames` | `showSeriesNames` |
| --- | --- |
| ![false](images/MRDumbbellPlot-seriesNamesShown-false.png) | ![true](images/MRDumbbellPlot-seriesNamesShown-true.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseEducationLevels`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRDumbbellPlot-alpha-0.4.png) | ![1](images/MRDumbbellPlot-alpha-1.png) |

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

### accessing

- `annotations`: Answer the texts of my series, then, when shown, my values and the names of my series, each next to its dot on the outer side of its category.
- `seriesNamesShown`
- `valuesShown`

### accessing - style

- `segmentAlpha`: Answer the opacity of the colors of the segments, lighter than their dots.
- `segmentWidth: aNumber`: Set the width of the segments joining the dots of a category, in points (6 by default).
- `valueFormat: aBlock`: Write each value as aBlock answers it for the value (printString by default).

### axes

- `requiredValuesOn: anAxis`: Answer, besides the room for my categories, room for my values and series names on my value axis when they are shown: 15% of the range of my values on each side, as Plotly widens its axes for texts, since the plot area clips what overflows it.

### options

- `hideSeriesNames`: Stop writing the names of the series on the top row (see showSeriesNames).
- `hideValues`: Stop writing the values next to the dots (see showValues).
- `showSeriesNames`: Write the name of each series once, on the top row (my last category), on the outer side of its dot, beyond its value: in place of a legend.
- `showValues`: Write each value next to its dot, in the color of its series, on the outer side: before the lowest value of its category, after the highest one.

## API inherited from MRDotIntervalPlot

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
