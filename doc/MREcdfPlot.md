# MREcdfPlot

I am an ECDF plot of a `MRChart`, the empirical cumulative distribution function of one or several datasets: a step curve rising from 0, below the smallest value, to all the values, above the largest, one step up at each value. It compares distributions without choosing bins (`MRHistogramPlot`) or a bandwidth (`MRDensityPlot`): the median is where the curve crosses one half, and a steep part is where many values are.

## Examples

```
MREcdfPlot exampleVariations
```

## Design Rationale

- I speak the vocabulary of `MRDensityPlot`: `values:` takes numbers or one collection per dataset, each with a color of the palette of my chart or of `color:`, and a label of `label:`; `beHorizontal` / `beVertical`; the line styles of `TMRLineStyled`.
- What the heights are is an `MREcdfStatistic` chosen by `asProportions` (the default), `asCounts` or `asPercents`, as seaborn's stat, and not a Symbol: it computes the height and names the axis.
- `complementary` counts the values above each value instead, a curve falling to 0, as seaborn's complementary; `cumulative` comes back.
- Equal values make one higher step. The curve is computed once per setting (`curves`, value @ height) and drawn as one open `MRPolygonPatch` per dataset.

## Usage

1. `MREcdfPlot class>>values:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting recomputes my curves; `whenPatch:do:` adds an interaction handler to my curves, kept across refreshes.

## Base examples

### baseThreeSamples

Three samples, one step curve each, rising from 0 to 1.

![baseThreeSamples](images/MREcdfPlot-baseThreeSamples.png)

```smalltalk
| chart |
chart := MREcdfPlot chartOf: MREcdfPlot instanceThreeSamples title: 'Three samples'.
chart
```

### baseTipsByTime

The bills of the lunches and of the dinners: the lunches rise first, they are smaller.

![baseTipsByTime](images/MREcdfPlot-baseTipsByTime.png)

```smalltalk
| chart |
chart := (MREcdfPlot chartOf: MREcdfPlot instanceTipsByTime title: 'Bills by time')
	  xLabel: 'total_bill';
	  yourself.
chart
```

## Parameters of MREcdfPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Stat | `asCounts, asPercents, asProportions` | `#proportions` | Show the fraction, the number or the percent of the values at or below each value. |
| Direction | `complementary, cumulative` | `#cumulative` | Count the values at or below each value (rising), or above it (falling). |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Put the values on the x axis, or on the y axis. |
| Color | `color:` | `-` | Draw every curve in this color. |
| Line width | `lineWidth:` | `1.5` | Set the width of the curves, in points. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the curves solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Stat

Show the fraction, the number or the percent of the values at or below each value. Shown on `baseThreeSamples`.

| `asProportions` | `asCounts` | `asPercents` |
| --- | --- | --- |
| ![proportions](images/MREcdfPlot-stat-proportions.png) | ![counts](images/MREcdfPlot-stat-counts.png) | ![percents](images/MREcdfPlot-stat-percents.png) |

### Direction

Count the values at or below each value (rising), or above it (falling). Shown on `baseThreeSamples`.

| `cumulative` | `complementary` |
| --- | --- |
| ![cumulative](images/MREcdfPlot-direction-cumulative.png) | ![complementary](images/MREcdfPlot-direction-complementary.png) |

### Orientation

Put the values on the x axis, or on the y axis. Shown on `baseThreeSamples`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MREcdfPlot-orientation-vertical.png) | ![horizontal](images/MREcdfPlot-orientation-horizontal.png) |

### Color

Draw every curve in this color. Shown on `baseThreeSamples`.

| `color: Color black` |
| --- |
| ![black](images/MREcdfPlot-color-black.png) |

### Line width

Set the width of the curves, in points. Shown on `baseThreeSamples`.

| `lineWidth: 3` |
| --- |
| ![3](images/MREcdfPlot-lineWidth-3.png) |

### Line style

Draw the curves solid, with dashes, dots, or both. Shown on `baseThreeSamples`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MREcdfPlot-lineStyle-solid.png) | ![dashed](images/MREcdfPlot-lineStyle-dashed.png) | ![dotted](images/MREcdfPlot-lineStyle-dotted.png) | ![dashdot](images/MREcdfPlot-lineStyle-dashdot.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseThreeSamples`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MREcdfPlot-alpha-0.4.png) | ![1](images/MREcdfPlot-alpha-1.png) |

## API

### instance creation (class side)

- `values: aCollection`: Answer the ECDF of aCollection: numbers, or one collection of numbers per dataset.

### accessing

- `curves`: Answer the vertices of the step curve of each dataset, as value @ height.
- `labelAt: anIndex`: Answer the label of a dataset, nil without one. A single label is the one of the first dataset.
- `statistic`: Answer what my value axis shows (`MREcdfStatistic`).

### accessing - data

- `values`
- `values: aCollection`: Set the numbers whose distribution I show: numbers, or one collection of numbers per dataset.

### accessing - style

- `color`
- `color: aColorOrCollection`: Set the color of the curves: one for all or one per dataset.
- `colorAt: anIndex`: Answer the color of a dataset: my color, or the one my chart gave it.
- `lineStyle`
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the curves in points (1.5 by default).

### axes

- `colorCount`: Answer one color of the palette per dataset.
- `legendEntries`: Answer, for each dataset with a label, its label and a line of its color.
- `stickyValuesOn: anAxis`: Answer 0 on the axis of the heights: the curves start or end on it.

### computing

- `curveOf: aCollectionOfNumbers`: Answer the vertices of the step curve of aCollectionOfNumbers, as value @ height: at each distinct value, a vertical step from the height of the values below it to the height of the values at or below it (the other way when complementary), joined by horizontal lines.
- `heightOf: aCount among: aTotal`: Answer the height of the curve when aCount values of aTotal are at or below a value.

### options

- `asCounts`: Show the number of values at or below each value. As seaborn's stat='count'.
- `asPercents`: Show the percent of the values at or below each value, from 0 to 100. As seaborn's stat='percent'.
- `asProportions`: Show the fraction of the values at or below each value, from 0 to 1, the default. As seaborn's stat='proportion'.
- `beHorizontal`: Put the values on the y axis and the heights on the x axis.
- `beVertical`: Put the values on the x axis and the heights on the y axis, the default.
- `complementary`: Show the values above each value instead, a curve falling to 0. As seaborn's complementary=True.
- `cumulative`: Show the values at or below each value, a curve rising from 0, the default.

### testing

- `isComplementary`
- `isHorizontal`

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
