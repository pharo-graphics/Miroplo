# MRErrorBarPlot

I am a line plot with error bars, in a `MRChart`: around each point, a bar on y (`yErrors:`), on x (`xErrors:`) or both shows the uncertainty of the measure. As a `MRLinePlot`, I draw the points with my line and markers (`color:`, `marker:`, `lineStyleDashed`, ...; `hideLine` and `hideMarkers` draw only the bars). The bars can end with caps (`capSize:`), and a value can be marked as a limit, which draws its bar on one side only with an arrow (`lowerLimits:`, `upperLimits:`, `xLowerLimits:`, `xUpperLimits:`).

## Examples

```
MRErrorBarPlot examplePlotType.
MRErrorBarPlot exampleErrorBarFunction.
MRErrorBarPlot exampleErrorBarFeatures.
MRErrorBarPlot exampleLimits.
MRErrorBarPlot exampleSubsample.
MRErrorBarPlot exampleInteraction.
MRErrorBarPlotSeabornExamples examplePenguinsDodged
```

## Design Rationale

- I am a `MRLinePlot` rather than a plotter holding one: the points keep all the settings, the line style, the markers and the legend of a line plot, and I only add the bars.
- An error is a number for every point or one number per point; `yLowerErrors:upperErrors:` and `xLowerErrors:upperErrors:` give different errors below and above the points. I keep them as a pair, the lower then the upper errors, so symmetric errors are a pair of the same value. They are lengths, never negative. `noYErrors` removes the bars on y.
- A lower limit means the true value is above the point: its bar goes only up and ends with an arrow pointing up (`caret:`); an upper limit is the opposite. Limits are booleans for all points or one per point.
- The bars, caps and arrows take the color and width of my line unless `errorColor:` and `errorLineWidth:` are given, and are drawn below my line and markers unless `barsAboveLine` (`barsBelowLine` is the default). Caps and arrows are 1 point thick (`capLineWidth:`).
- With many points, `errorEvery:` draws one bar in n, and `errorEvery:startingAt:` shifts them so that two series sharing x values do not hide each other's bars.

## Usage

1. `MRLinePlot class>>xValues:yValues:` creates me with my points, `yErrors:` and `xErrors:` give my errors, and `MRChart>>addPlotter:` adds me to a chart, as `MRErrorBarPlot class>>exampleLimits` does with four series; see `MRPlotter` for the rest of the life cycle.
2. Each setter rebuilds my patches: `barPatches` (`MRPolygonPatch`es whose `dataset` is the index of their point) and `capPatches` (`MRMarkerPatch`es for caps and arrows), then those of my line.
3. My legend entry is the swatch of my line crossed by an error bar.

## Implementation Notes

- My patches are the x bars then the y bars, then the caps: at both ends of the bars that are not limits, then the arrows of the lower limits, then those of the upper limits, each followed by a cap on its point when I have caps.
- Arrows are open markers whose base is at the end of the bar, so they point away from it.
- I have one slot and setter per option, hence many slots.

## Invariants and Assumptions

- Errors and limit collections have one value per point; errors are checked each time I am rebuilt.

## Base examples

### baseAsymmetricErrors

A decaying curve of circles whose errors on x are smaller on the left.

![baseAsymmetricErrors](images/MRErrorBarPlot-baseAsymmetricErrors.png)

```smalltalk
| plot chart |
plot := MRErrorBarPlot instanceAsymmetricErrors.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseDecay

A decaying curve with the same errors on every point, on x and on y.

![baseDecay](images/MRErrorBarPlot-baseDecay.png)

```smalltalk
| plot chart |
plot := MRErrorBarPlot instanceSameErrors.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseMeasures

Five measures drawn as circles with error bars and caps.

![baseMeasures](images/MRErrorBarPlot-baseMeasures.png)

```smalltalk
| plot chart |
plot := MRErrorBarPlot instanceMeasures.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornPenguinsBySex

The same means for the males and the females: seaborn's hue='sex'.

![baseSeabornPenguinsBySex](images/MRErrorBarPlotSeabornExamples-baseSeabornPenguinsBySex.png)

```smalltalk
| chart |
chart := (MRErrorBarPlotSeabornExamples chartOf: {
	   ((MRErrorBarPlotSeabornExamples
		     pointsOf: MRErrorBarPlotSeabornExamples penguinMassOfMales
		     shiftedBy: 0
		     errors: 3
		     color: MRLinePlotSeabornExamples deepColors first)
		    label: 'Male';
		    yourself).
	   ((MRErrorBarPlotSeabornExamples
		     pointsOf: MRErrorBarPlotSeabornExamples penguinMassOfFemales
		     shiftedBy: 0
		     errors: 3
		     color: (MRLinePlotSeabornExamples deepColors at: 2))
		    label: 'Female';
		    yourself) })
	  legend;
	  yourself.
chart
```

### baseSeabornPenguinsDodged

The means of each sex side by side, without lines, with error bars of one standard deviation ending with caps: seaborn's dodge=.4, linestyle='none', errorbar='sd', capsize=.4.

![baseSeabornPenguinsDodged](images/MRErrorBarPlotSeabornExamples-baseSeabornPenguinsDodged.png)

```smalltalk
| chart |
chart := (MRErrorBarPlotSeabornExamples chartOf: ({
	    MRErrorBarPlotSeabornExamples penguinMassOfMales.
	    MRErrorBarPlotSeabornExamples penguinMassOfFemales } withIndexCollect: [ :stats :index |
		    (MRErrorBarPlotSeabornExamples
			     pointsOf: stats
			     shiftedBy: index * 0.4 - 0.6
			     errors: 2
			     color: (MRLinePlotSeabornExamples deepColors at: index))
			    hideLine;
			    capSize: 8;
			    label: (#( 'Male' 'Female' ) at: index);
			    yourself ]))
	  legend;
	  yourself.
chart
```

### baseSeabornPenguinsMass

The mean body mass of the penguins of each island and its 95% confidence interval: seaborn's pointplot(data=penguins, x='island', y='body_mass_g').

![baseSeabornPenguinsMass](images/MRErrorBarPlotSeabornExamples-baseSeabornPenguinsMass.png)

```smalltalk
| chart |
chart := MRErrorBarPlotSeabornExamples chartOf: { (MRErrorBarPlotSeabornExamples
	   pointsOf: MRErrorBarPlotSeabornExamples penguinMassOfAll
	   shiftedBy: 0
	   errors: 3
	   color: MRLinePlotSeabornExamples deepColors first) }.
chart
```

## Parameters of MRErrorBarPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Bars | `barsAboveLine, barsBelowLine` | `#below` | Draw the error bars below the line and markers, or above them. |
| Cap size | `capSize:` | `0` | Set the length of the caps at the ends of the error bars in points, on each side of the bar; 0 draws no cap. |
| Cap line width | `capLineWidth:` | `1` | Set the width of the lines of the caps and limit arrows, in points. |
| Error line width | `errorLineWidth:` | `1.5` | Set the width of the error bars, in points (the width of the line by default). |
| Error color | `errorColor:` | `-` | Draw the error bars and the caps in this color (the color of the line by default). |
| Error every | `errorEvery:` | `1` | Draw the error bars of one point in this many only. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the line solid, with dashes, dots, or both. |
| Line width | `lineWidth:` | `1.5` | Set the width of the line, in points. |
| Color | `color:` | `-` | Set the color of the line and, by default, of its markers. Without it, the line takes the next color of the palette of its chart. |
| Marker | `hideMarkers, marker:` | `#none` | Draw no marker, or a circle, a square or a triangle at each point. |
| Marker size | `markerSize:` | `6` | Set the size of the markers, in points. |
| Marker face color | `markerFaceColor:` | `-` | Fill the markers with another color than the line. |
| Marker edge width | `markerEdgeWidth:` | `1` | Set the width of the edges of the markers, in points. |
| Band | `hideBand, showBand` | `true` | Draw the band around the line, for a line of means (meansOf:at:) or with bandFrom:to:. |
| Error interval | `showConfidenceIntervals, showStandardDeviations, showStandardErrors` | `#confidence` | For a line of means: draw as band the 95% confidence interval of each mean, one standard deviation or one standard error. |
| Band alpha | `bandAlpha:` | `0.2` | Set the opacity of the band. |
| Text position | `textPosition:` | `#topCenter` | Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Bars

Draw the error bars below the line and markers, or above them. Shown on `baseAsymmetricErrors`.

| `barsBelowLine` | `barsAboveLine` |
| --- | --- |
| ![below](images/MRErrorBarPlot-bars-below.png) | ![above](images/MRErrorBarPlot-bars-above.png) |

### Cap size

Set the length of the caps at the ends of the error bars in points, on each side of the bar; 0 draws no cap. Shown on `baseAsymmetricErrors`.

| `capSize: 0` | `capSize: 6` |
| --- | --- |
| ![0](images/MRErrorBarPlot-capSize-0.png) | ![6](images/MRErrorBarPlot-capSize-6.png) |

### Cap line width

Set the width of the lines of the caps and limit arrows, in points. Shown on `baseAsymmetricErrors`.

| `capLineWidth: 1` | `capLineWidth: 3` |
| --- | --- |
| ![1](images/MRErrorBarPlot-capLineWidth-1.png) | ![3](images/MRErrorBarPlot-capLineWidth-3.png) |

### Error line width

Set the width of the error bars, in points (the width of the line by default). Shown on `baseAsymmetricErrors`.

| `errorLineWidth: 0.5` | `errorLineWidth: 3` |
| --- | --- |
| ![0.5](images/MRErrorBarPlot-errorLineWidth-0.5.png) | ![3](images/MRErrorBarPlot-errorLineWidth-3.png) |

### Error color

Draw the error bars and the caps in this color (the color of the line by default). Shown on `baseAsymmetricErrors`.

| `errorColor: Color red` |
| --- |
| ![red](images/MRErrorBarPlot-errorColor-red.png) |

### Error every

Draw the error bars of one point in this many only. Shown on `baseAsymmetricErrors`.

| `errorEvery: 2` |
| --- |
| ![2](images/MRErrorBarPlot-errorEvery-2.png) |

### Line style

Draw the line solid, with dashes, dots, or both. Shown on `baseAsymmetricErrors`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRErrorBarPlot-lineStyle-solid.png) | ![dashed](images/MRErrorBarPlot-lineStyle-dashed.png) | ![dotted](images/MRErrorBarPlot-lineStyle-dotted.png) | ![dashdot](images/MRErrorBarPlot-lineStyle-dashdot.png) |

### Line width

Set the width of the line, in points. Shown on `baseAsymmetricErrors`.

| `lineWidth: 1.5` | `lineWidth: 4` |
| --- | --- |
| ![1.5](images/MRErrorBarPlot-lineWidth-1.5.png) | ![4](images/MRErrorBarPlot-lineWidth-4.png) |

### Color

Set the color of the line and, by default, of its markers. Without it, the line takes the next color of the palette of its chart. Shown on `baseAsymmetricErrors`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRErrorBarPlot-color-orange.png) | ![gray](images/MRErrorBarPlot-color-gray.png) |

### Marker

Draw no marker, or a circle, a square or a triangle at each point. Shown on `baseAsymmetricErrors`.

| `hideMarkers` | `marker: MRMarker circle` | `marker: MRMarker square` | `marker: MRMarker triangleUp` |
| --- | --- | --- | --- |
| ![none](images/MRErrorBarPlot-marker-none.png) | ![circle](images/MRErrorBarPlot-marker-circle.png) | ![square](images/MRErrorBarPlot-marker-square.png) | ![triangleUp](images/MRErrorBarPlot-marker-triangleUp.png) |

### Marker size

Set the size of the markers, in points. Shown on `baseSineWithMarkers`.

| `markerSize: 6` | `markerSize: 12` |
| --- | --- |
| ![6](images/MRErrorBarPlot-markerSize-6.png) | ![12](images/MRErrorBarPlot-markerSize-12.png) |

### Marker face color

Fill the markers with another color than the line. Shown on `baseSineWithMarkers`.

| `markerFaceColor: Color white` |
| --- |
| ![white](images/MRErrorBarPlot-markerFaceColor-white.png) |

### Marker edge width

Set the width of the edges of the markers, in points. Shown on `baseSineWithMarkers`.

| `markerEdgeWidth: 1` | `markerEdgeWidth: 3` |
| --- | --- |
| ![1](images/MRErrorBarPlot-markerEdgeWidth-1.png) | ![3](images/MRErrorBarPlot-markerEdgeWidth-3.png) |

### Band

Draw the band around the line, for a line of means (meansOf:at:) or with bandFrom:to:. Shown on `baseSeabornFmriFrontalDeviations`.

| `hideBand` | `showBand` |
| --- | --- |
| ![false](images/MRErrorBarPlot-showsBand-false.png) | ![true](images/MRErrorBarPlot-showsBand-true.png) |

### Error interval

For a line of means: draw as band the 95% confidence interval of each mean, one standard deviation or one standard error. Shown on `baseSeabornFmriFrontalDeviations`.

| `showConfidenceIntervals` | `showStandardDeviations` | `showStandardErrors` |
| --- | --- | --- |
| ![confidence](images/MRErrorBarPlot-errorInterval-confidence.png) | ![deviation](images/MRErrorBarPlot-errorInterval-deviation.png) | ![error](images/MRErrorBarPlot-errorInterval-error.png) |

### Band alpha

Set the opacity of the band. Shown on `baseSeabornFmriFrontalDeviations`.

| `bandAlpha: 0.5` |
| --- |
| ![0.5](images/MRErrorBarPlot-bandAlpha-0.5.png) |

### Text position

Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. Shown on `basePlotlyConnectedScatter`.

| `textPosition: #topLeft` | `textPosition: #topCenter` | `textPosition: #topRight` | `textPosition: #middleLeft` | `textPosition: #middleCenter` | `textPosition: #middleRight` | `textPosition: #bottomLeft` | `textPosition: #bottomCenter` | `textPosition: #bottomRight` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ![topLeft](images/MRErrorBarPlot-textPosition-topLeft.png) | ![topCenter](images/MRErrorBarPlot-textPosition-topCenter.png) | ![topRight](images/MRErrorBarPlot-textPosition-topRight.png) | ![middleLeft](images/MRErrorBarPlot-textPosition-middleLeft.png) | ![middleCenter](images/MRErrorBarPlot-textPosition-middleCenter.png) | ![middleRight](images/MRErrorBarPlot-textPosition-middleRight.png) | ![bottomLeft](images/MRErrorBarPlot-textPosition-bottomLeft.png) | ![bottomCenter](images/MRErrorBarPlot-textPosition-bottomCenter.png) | ![bottomRight](images/MRErrorBarPlot-textPosition-bottomRight.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseAsymmetricErrors`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRErrorBarPlot-alpha-0.4.png) | ![1](images/MRErrorBarPlot-alpha-1.png) |

## API

### markers (class side)

- `caret: aSymbol`: Answer the arrow drawn at the end of the error bar of a limit, pointing #up, #down, #left or #right, with its base on the end of the bar.

### accessing

- `areBarsAbove`
- `barPatches`
- `capLineWidth`: Answer the width of the lines of the caps and limit arrows, in points: 1 unless set.
- `capLineWidth: aNumberOfPoints`: Set the width of the lines of the caps and limit arrows in points (1 by default).
- `capPatches`
- `capSize`
- `capSize: aNumberOfPoints`: Set the length of the caps at the ends of the error bars in points, on each side of the bar (0, no caps, by default).
- `errorColor`
- `errorColor: aColor`: Set the color of the error bars and caps (the color of my line by default).
- `errorEvery: anInteger`: Draw the error bars of one point in anInteger only, from the first point.
- `errorEvery: anInteger startingAt: anIndex`: Draw the error bars of one point in anInteger only, from the point at anIndex, so that the bars of several series sharing x values do not overlap.
- `errorLineWidth`: Answer the width of the error bars, in points: the width of my line unless set.
- `errorLineWidth: aNumberOfPoints`: Set the width of the error bars in points (the width of my line by default).
- `errorStart`
- `errorStep`
- `lowerLimits`
- `lowerLimits: aBooleanOrCollection`: Mark y values as lower limits, all of them or one boolean per point: their error bar goes only up, and ends with an arrow pointing up.
- `upperLimits`
- `upperLimits: aBooleanOrCollection`: Mark y values as upper limits, all of them or one boolean per point: their error bar goes only down, and ends with an arrow pointing down.
- `xErrors`: Answer the lower and the upper errors on x, each a number or one number per point, or nil.
- `xErrors: aNumberOrCollection`: Set the errors on x, the same left and right of each point: a number for every point, or one number per point.
- `xLowerErrors: someLowerErrors upperErrors: someUpperErrors`: Set the errors on x left and right of each point: each a number for every point, or one number per point.
- `xLowerLimits`
- `xLowerLimits: aBooleanOrCollection`: Mark x values as lower limits, all of them or one boolean per point: their error bar goes only right, and ends with an arrow pointing right.
- `xUpperLimits`
- `xUpperLimits: aBooleanOrCollection`: Mark x values as upper limits, all of them or one boolean per point: their error bar goes only left, and ends with an arrow pointing left.
- `yErrors`: Answer the lower and the upper errors on y, each a number or one number per point, or nil.
- `yErrors: aNumberOrCollection`: Set the errors on y, the same below and above each point: a number for every point, or one number per point.
- `yLowerErrors: someLowerErrors upperErrors: someUpperErrors`: Set the errors on y below and above each point: each a number for every point, or one number per point.

### options

- `barsAboveLine`: Draw the error bars above my line and markers.
- `barsBelowLine`: Draw the error bars below my line and markers, the default.
- `noYErrors`: Draw no error bar on y.

## API inherited from MRLinePlot

### instance creation (class side)

- `meansOf: someValues at: someXs`: Answer a line through the mean of the values of each distinct x value, in increasing x, with the 95% confidence interval of the mean as band, as seaborn's lineplot aggregates its rows. someValues and someXs have one element per row.
- `points: aCollectionOfPoints`: Answer a line through aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }, in their order.
- `xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers`: Answer a line through the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size.

### accessing

- `annotations`: Answer the label of each of my points when I was given texts.
- `xValues`
- `yValues`: Answer the y value of each of my points; for a line of means (see class side meansOf:at:), the means.

### accessing - band

- `bandFrom: someLows to: someHighs`: Draw a band around my line, from someLows to someHighs, one of each per point: an interval computed elsewhere.
- `bandHighs`
- `bandLows`
- `errorInterval`
- `samples`: Answer the observations of each of my points, when I show their means (see class side meansOf:at:).
- `samples: someSamples`: Show the mean of the observations of each point (one collection per x value, in the order of my x values) and, as a band, my error interval around it.

### accessing - results

- `linePatch`
- `markerPatches`
- `points`

### accessing - style

- `color: aColor`: Set the color of my line and, by default, of my markers.
- `lineWidth: aNumber`: Set the width of my line, in points.
- `marker: aMarker`: Set the marker drawn at each point, such as MRMarker circle. hideMarkers removes them.
- `markerEdgeColor: aColor`: Set the color of the edges of my markers; by default it is the color of my line.
- `markerEdgeWidth: aNumber`: Set the width of the edges of my markers, in points.
- `markerFaceColor: aColor`: Set the fill color of my markers; by default it is the color of my line.
- `markerSize: aNumber`: Set the size of my markers, in points.

### accessing - texts

- `textPosition: aSymbol`: Write my texts at this position around their point: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition).
- `texts: aCollectionOfStrings`: Write these texts next to my points, one per point, at my text position (Plotly's text).

### axes

- `legendEntries`: Answer my label with a short piece of my line, with one marker in its middle.

### configuring

- `bandAlpha: aFraction`: Set the opacity of my band (0.2 by default).
- `errorInterval: anErrorInterval`: Set the band drawn around the means of my observations: an MRConfidenceInterval (the default, at 95%), an MRStandardDeviationInterval or an MRStandardErrorInterval.
- `hideBand`: Draw my line without its band.
- `showBand`: Draw my band, when I have one, the default.
- `showConfidenceIntervals`: Draw as band the 95% confidence interval of each mean, the default (see errorInterval:).
- `showStandardDeviations`: Draw as band one standard deviation of the observations on each side of each mean (see errorInterval:).
- `showStandardErrors`: Draw as band one standard error on each side of each mean (see errorInterval:).

### options

- `hideLine`: Draw no line between the points, only the markers: Plotly's mode 'markers'.
- `hideMarkers`: Draw no marker at my points, the default.

### testing

- `hasBand`: Answer whether I have a band around my line (see bandFrom:to: and class side meansOf:at:).
- `showsBand`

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
