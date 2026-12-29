# MRStemPlot

I am a stem plot of a `MRChart`. For each location I draw a vertical line (a stem) from a baseline to its head, and a marker on the head; a horizontal baseline joins the first and the last location. Messages style these parts: the line style messages of `TMRLineStyled` (`lineStyleDashed`, ...) the stems, `marker:` the markers (an `MRMarker`, `MRMarker circle` by default), and `baseLineStyleDashed`, ... or `hideBaseLine` the baseline.

## Examples

```
MRStemPlot examplePlotType.
MRStemPlot exampleStemPlot.
MRStemPlot exampleInteraction
```

## Design Rationale

- My parts are `stemLines` (one open `MRPolygonPatch` of two vertices per stem), `markerLine` (one `MRMarkerPatch` per head) and `baseLine` (one `MRPolygonPatch`, nil when hidden). They are drawn in that order, above the grid.
- I take the next color of the palette of my chart, as `MRLinePlot`: stems and markers are drawn in it, and the baseline in the fourth color of the palette, unless `color:`, `markerEdgeColor:` or `baseColor:` gives another. Markers take the color of the stems by default.
- The styles are chosen by messages, not by matplotlib format strings: nothing has to be parsed.
- `markerFaceColor:` sets the fill of the markers, the only part style the gallery changes; `Color transparent` gives hollow markers.

## Usage

1. `MRStemPlot class>>yValues:` (heads only, located from 0) and `MRStemPlot class>>xValues:yValues:` create me with my data (`setXValues:yValues:`), and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. My chart reads my `legendEntries`: a stem with its marker on a piece of baseline.

## Implementation Notes

- I have one slot and setter per option, hence many slots.

## Invariants and Assumptions

- `xValues` (the locations) and `yValues` (the heads) have the same size; `setXValues:yValues:` changes both at once.

## Base examples

### baseEightStems

Eight stems at 0.5, 1.5, ... 7.5.

![baseEightStems](images/MRStemPlot-baseEightStems.png)

```smalltalk
| plot chart |
plot := MRStemPlot xValues: ((0 to: 7) collect: [ :each | each + 0.5 ]) yValues: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 ).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseExpSine

exp(sin(x)) at 41 locations between 0.1 and 2 pi.

![baseExpSine](images/MRStemPlot-baseExpSine.png)

```smalltalk
| plot chart |
plot := MRStemPlot xValues: MRStemPlot stemPlotLocations yValues: (MRStemPlot stemPlotLocations collect: [ :each | each sin exp ]).
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRStemPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the stems up from the baseline, or lay them along the x axis. |
| Bottom | `bottom:` | `0` | Start the stems at this value, where the baseline lies. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the stems solid, with dashes, dots, or both. |
| Line width | `lineWidth:` | `1.5` | Set the width of the stems, in points. |
| Color | `color:` | `-` | Set the color of the stems and, by default, of their markers. Without it, the stems take the next color of the palette of their chart. |
| Marker | `marker:` | `MRMarker circle` | Draw a circle, a square or a diamond on each head. |
| Marker face color | `markerFaceColor:` | `-` | Fill the markers with another color than the stems. |
| Marker edge color | `markerEdgeColor:` | `-` | Set the color of the edges of the markers, the color of the stems by default. |
| Base line style | `baseLineStyleDashed, baseLineStyleDotted, baseLineStyleSolid, hideBaseLine` | `#solid` | Draw the baseline solid, with dashes or dots, or hide it. |
| Base color | `baseColor:` | `-` | Set the color of the baseline, the fourth color of the palette by default. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Orientation

Stand the stems up from the baseline, or lay them along the x axis. Shown on `baseEightStems`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRStemPlot-orientation-vertical.png) | ![horizontal](images/MRStemPlot-orientation-horizontal.png) |

### Bottom

Start the stems at this value, where the baseline lies. Shown on `baseExpSine`.

| `bottom: 0` | `bottom: 1.1` |
| --- | --- |
| ![0](images/MRStemPlot-bottom-0.png) | ![1.1](images/MRStemPlot-bottom-1.1.png) |

### Line style

Draw the stems solid, with dashes, dots, or both. Shown on `baseEightStems`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRStemPlot-lineStyle-solid.png) | ![dashed](images/MRStemPlot-lineStyle-dashed.png) | ![dotted](images/MRStemPlot-lineStyle-dotted.png) | ![dashdot](images/MRStemPlot-lineStyle-dashdot.png) |

### Line width

Set the width of the stems, in points. Shown on `baseEightStems`.

| `lineWidth: 1.5` | `lineWidth: 4` |
| --- | --- |
| ![1.5](images/MRStemPlot-lineWidth-1.5.png) | ![4](images/MRStemPlot-lineWidth-4.png) |

### Color

Set the color of the stems and, by default, of their markers. Without it, the stems take the next color of the palette of their chart. Shown on `baseEightStems`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRStemPlot-color-orange.png) | ![gray](images/MRStemPlot-color-gray.png) |

### Marker

Draw a circle, a square or a diamond on each head. Shown on `baseEightStems`.

| `marker: MRMarker circle` | `marker: MRMarker square` | `marker: MRMarker diamond` |
| --- | --- | --- |
| ![circle](images/MRStemPlot-marker-circle.png) | ![square](images/MRStemPlot-marker-square.png) | ![diamond](images/MRStemPlot-marker-diamond.png) |

### Marker face color

Fill the markers with another color than the stems. Shown on `baseEightStems`.

| `markerFaceColor: Color white` |
| --- |
| ![white](images/MRStemPlot-markerFaceColor-white.png) |

### Marker edge color

Set the color of the edges of the markers, the color of the stems by default. Shown on `baseEightStems`.

| `markerEdgeColor: Color black` |
| --- |
| ![black](images/MRStemPlot-markerEdgeColor-black.png) |

### Base line style

Draw the baseline solid, with dashes or dots, or hide it. Shown on `baseEightStems`.

| `baseLineStyleSolid` | `baseLineStyleDashed` | `baseLineStyleDotted` | `hideBaseLine` |
| --- | --- | --- | --- |
| ![solid](images/MRStemPlot-baseLineStyle-solid.png) | ![dashed](images/MRStemPlot-baseLineStyle-dashed.png) | ![dotted](images/MRStemPlot-baseLineStyle-dotted.png) | ![none](images/MRStemPlot-baseLineStyle-none.png) |

### Base color

Set the color of the baseline, the fourth color of the palette by default. Shown on `baseEightStems`.

| `baseColor: Color black` |
| --- |
| ![black](images/MRStemPlot-baseColor-black.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseEightStems`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRStemPlot-alpha-0.4.png) | ![1](images/MRStemPlot-alpha-1.png) |

## API

### instance creation (class side)

- `xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers`: Answer a stem plot of the heads anotherCollectionOfNumbers at the locations aCollectionOfNumbers, of the same size. As MRLinePlot class>>xValues:yValues:.
- `yValues: aCollectionOfNumbers`: Answer a stem plot of the heads aCollectionOfNumbers, located at 0, 1, 2, ..., to be configured with marker:, lineStyleDashed, baseLineStyleDotted, hideBaseLine, bottom:, beHorizontal, ... (see `MRStemPlot`).

### accessing

- `baseLineStyle`
- `lineStyle`
- `marker`
- `marker: aMarker`: Set the marker drawn on each head, such as MRMarker circle (the default).

### accessing - data

- `xValues`: Answer the locations of my stems: as given, or 0, 1, 2, ... when only the y values were given.
- `yValues`: Answer the heads of my stems.

### accessing - options

- `bottom`
- `bottom: aNumber`: Set the value where the stems start and the baseline lies (0 by default).
- `isHorizontal`

### accessing - results

- `baseLine`: Answer my baseline patch, nil when hidden.
- `markerLine`: Answer my markers, one patch per head.
- `stemLines`: Answer my stems, one line patch per head.

### accessing - style

- `baseColor`
- `baseColor: aColor`: Set the color of the baseline, the fourth color of my palette by default.
- `color`
- `color: aColor`: Set the color of my stems and, by default, of my markers. Without it, they take the next color of the palette of my chart. As MRLinePlot>>color:.
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of my stems, in points. As MRLinePlot>>lineWidth:.
- `markerEdgeColor`
- `markerEdgeColor: aColor`: Set the color of the edges of my markers; by default it is the color of my stems. As MRLinePlot>>markerEdgeColor:.
- `markerFaceColor`
- `markerFaceColor: aColor`: Set the fill color of the markers; `Color transparent` gives hollow markers.

### axes

- `legendEntries`: Answer my label with a stem and its marker on a piece of baseline.

### options

- `beHorizontal`: Lay the stems along the x axis, going right from the baseline.
- `beVertical`: Stand the stems up from the baseline, the default.

### options - base line

- `baseLineStyleDashdot`: Draw the baseline with dashes and dots in turn.
- `baseLineStyleDashed`: Draw the baseline with dashes.
- `baseLineStyleDotted`: Draw the baseline with dots.
- `baseLineStyleSolid`: Draw the baseline solid, the default.
- `hideBaseLine`: Draw no baseline.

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
