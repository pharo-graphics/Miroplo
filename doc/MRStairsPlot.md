# MRStairsPlot

I am a step curve of a `MRChart`: one horizontal step per value, between two consecutive `binEdges`, joined by vertical risers. I suit data that is constant over intervals, such as a histogram computed beforehand. I draw one `MRPolygonPatch`: an open outline, or a closed and filled polygon after `displayedAsAreas`.

## Examples

```
MRStairsPlot examplePlotType.
MRStairsPlot exampleStairsDemo.
MRStairsPlot exampleInteraction
```

## Design Rationale

- Unlike a line through points, my values hold over intervals: there is one more edge than values, and the edges default to 0, 1, 2, ...
- `bottom:` sets where the outline starts and ends: a number (0 by default), one value per step for a bottom that varies (the outline then comes back along it), or nil for no vertical lines at both ends. Autoscaling adds no margin beyond the lowest bottom value, so steps stand on the axis as bars do.
- `color:` colors what I show: the outline when I am not filled, the fill when I am. A filled curve has no outline unless `lineWidth:` is given; `faceColor:` and `edgeColor:` set the fill and the outline one at a time.
- `beHorizontal` puts the edges on the y axis, keeping the same vocabulary.
- Like all patches, I am drawn above the grid.

## Usage

1. `MRStairsPlot class>>values:` (edges 0, 1, 2, ...) and `MRStairsPlot class>>values:binEdges:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. My chart reads my polygon (`patches`) for autoscaling and my `legendEntries` (a rectangle drawn as my outline or fill).

## Implementation Notes

- My vertices follow the outline of a step patch: with a number as bottom, (e0, b), (e0, v1), (e1, v1), (e1, v2), ... (en, vn), (en, b); some vertices repeat, which draws nothing more.
- I have one slot and setter per option, hence many slots.
- Not supported yet: hatches, NaN values splitting the curve.

## Invariants and Assumptions

- There is one more edge than values, and a bottom collection has one value per step; `values:binEdges:` changes both at once.

## Base examples

### baseEightSteps

Eight steps between the edges 0 to 8.

![baseEightSteps](images/MRStairsPlot-baseEightSteps.png)

```smalltalk
| plot chart |
plot := MRStairsPlot values: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 ).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseStepHistogram

The counts of 5000 normal samples drawn as steps on their 20 bin edges.

![baseStepHistogram](images/MRStairsPlot-baseStepHistogram.png)

```smalltalk
| plot chart |
plot := MRStairsPlot values: MRStairsPlot stepHistogramCounts binEdges: MRStairsPlot stepHistogramEdges.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRStairsPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Shape | `displayedAsAreas, displayedAsOutlines` | `#outlines` | Draw only the outline of the steps, or fill the area between them and the bottom. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Put the bin edges on the x axis, or lay the steps along the x axis with the edges on the y axis. |
| Bottom | `bottom:` | `0` | Start and end the outline at this value: the steps stand on it. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the outline solid, with dashes, dots, or both. |
| Line width | `lineWidth:` | `1` | Set the width of the outline, in points. Filled steps have no outline unless it is given. |
| Color | `color:` | `-` | Set the color of the outline, or of the fill when the steps are filled. Without it, the steps take the next color of the palette of their chart. |
| Edge color | `edgeColor:` | `-` | Set the color of the outline only, also when the steps are filled. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Shape

Draw only the outline of the steps, or fill the area between them and the bottom. Shown on `baseEightSteps`.

| `displayedAsOutlines` | `displayedAsAreas` |
| --- | --- |
| ![outlines](images/MRStairsPlot-shape-outlines.png) | ![areas](images/MRStairsPlot-shape-areas.png) |

### Orientation

Put the bin edges on the x axis, or lay the steps along the x axis with the edges on the y axis. Shown on `baseEightSteps`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRStairsPlot-orientation-vertical.png) | ![horizontal](images/MRStairsPlot-orientation-horizontal.png) |

### Bottom

Start and end the outline at this value: the steps stand on it. Shown on `baseEightSteps`.

| `bottom: 0` | `bottom: 2` |
| --- | --- |
| ![0](images/MRStairsPlot-bottom-0.png) | ![2](images/MRStairsPlot-bottom-2.png) |

### Line style

Draw the outline solid, with dashes, dots, or both. Shown on `baseEightSteps`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRStairsPlot-lineStyle-solid.png) | ![dashed](images/MRStairsPlot-lineStyle-dashed.png) | ![dotted](images/MRStairsPlot-lineStyle-dotted.png) | ![dashdot](images/MRStairsPlot-lineStyle-dashdot.png) |

### Line width

Set the width of the outline, in points. Filled steps have no outline unless it is given. Shown on `baseEightSteps`.

| `lineWidth: 1` | `lineWidth: 3` |
| --- | --- |
| ![1](images/MRStairsPlot-lineWidth-1.png) | ![3](images/MRStairsPlot-lineWidth-3.png) |

### Color

Set the color of the outline, or of the fill when the steps are filled. Without it, the steps take the next color of the palette of their chart. Shown on `baseEightSteps`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRStairsPlot-color-orange.png) | ![gray](images/MRStairsPlot-color-gray.png) |

### Edge color

Set the color of the outline only, also when the steps are filled. Shown on `baseEightSteps`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRStairsPlot-edgeColor-black.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseEightSteps`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRStairsPlot-alpha-0.4.png) | ![1](images/MRStairsPlot-alpha-1.png) |

## API

### instance creation (class side)

- `values: aCollectionOfNumbers`: Answer steps of the heights aCollectionOfNumbers between the edges 0, 1, 2, ...
- `values: aCollectionOfNumbers binEdges: anotherCollectionOfNumbers`: Answer steps of the heights aCollectionOfNumbers between the bin edges anotherCollectionOfNumbers, one more than the heights.

### accessing

- `color: aColor`: Set the color of the outline, or of the fill when I am filled.
- `edgeColor: aColor`: Set the color of the outline.
- `faceColor: aColor`: Set the fill color, used when I am filled.
- `lineWidth: aNumberOfPoints`: Set the width of the outline in points.

### accessing - data

- `binEdges`: Answer the edges of the bins: the given ones, or 0, 1, 2, ... one more than the values. As MRHistogramPlot>>binEdges.
- `binEdges: aCollection`: Set the edges of the bins, one more than the values. As MRHistogramPlot>>binEdges:.
- `values`: Answer the heights of the steps, one per bin.
- `values: aCollectionOfNumbers`: Set the heights of the steps, one per bin.
- `values: aCollectionOfNumbers binEdges: aCollectionOrNil`: Set the heights of the steps and the edges of their bins at once.

### accessing - options

- `bottom`: Answer where my outline starts and ends: a number, one value per step, or nil.
- `bottom: aNumberOrCollection`: Set where the outline starts and ends: a number (0 by default), or one value per step for a varying bottom. As MRHistogramPlot>>bottom:.
- `isHorizontal`: Answer whether my edges are on the y axis (see beHorizontal).

### accessing - style

- `color`
- `edgeColor`
- `faceColor`
- `lineStyle`
- `lineWidth`

### axes

- `legendEntries`: Answer my label with a rectangle filled and outlined as my steps.
- `stickyValuesOn: anAxis`: Answer the lowest value of my bottom on my value axis: autoscaling adds no margin beyond it.

### options

- `beHorizontal`: Put my edges on the y axis and my values on the x axis, keeping the same vocabulary.
- `beVertical`: Put my edges on the x axis and my values on the y axis, the default.
- `defaultLineWidth`: Draw an outline of 1 point when I am not filled, and none when I am, the default.
- `displayedAsAreas`: Fill the area between the steps and my bottom. As MRHistogramPlot>>displayedAsAreas.
- `displayedAsOutlines`: Draw only the outline of the steps, the default. As MRHistogramPlot>>displayedAsOutlines.
- `openEnds`: Leave the ends of the outline open, without vertical lines down to a bottom.
- `unitBins`: Put the edges of the bins at 0, 1, 2, ..., the default.

### testing

- `isFilled`: Answer whether the area under my steps is filled (see displayedAsAreas).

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
