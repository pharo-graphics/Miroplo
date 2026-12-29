# MRRugPlot

I am a rug plot of a `MRChart`: one short tick per value along the side of the plot area, on the bottom for values of the x axis, on the left for values of the y axis (`beHorizontal`). I show where each observation is, which a density, a histogram or a scatter plot of the same chart summarizes or hides.

## Examples

```
MRRugPlot exampleVariations
```

## Design Rationale

- I am meant to be added to a chart showing other plots of the same values, as seaborn's rugplot: the length of my ticks is a fraction of the plot area (`height:`, 0.025 by default as in seaborn), not a data value, so my ticks stay on the side whatever the limits of the other axis, and I take no room on it. My patches (`MRRugPatch`) compute their pixel bounds from the plot area and give autoscaling only their value.
- I speak the vocabulary of the other plots of numbers: `values:` takes numbers or one collection per dataset, each with a color of the palette of my chart or of `color:`; `lineWidth:` is the thickness of the ticks; alpha makes dense rugs readable.

## Usage

1. `MRRugPlot class>>values:` creates me; `MRChart>>addPlotter:` shows me, usually beside a `MRDensityPlot`, a `MRHistogramPlot` or a `MRScatterPlot`.
2. Each setting refreshes my ticks; `whenPatch:do:` adds an interaction handler to them.

## Base examples

### baseOnBothAxesOfAScatter

The bills of the penguins, their lengths against their depths, with a rug on each axis: seaborn's rugplot added to a scatterplot.

![baseOnBothAxesOfAScatter](images/MRRugPlot-baseOnBothAxesOfAScatter.png)

```smalltalk
| lengths depths chart |
lengths := MRHexbinPlotSeabornExamples penguinBillLengths.
depths := MRHexbinPlotSeabornExamples penguinBillDepths.
chart := MRChart new.
chart
	addPlotter: ((MRRugPlot values: lengths)
		 alpha: 0.5;
		 yourself);
	addPlotter: ((MRScatterPlot xValues: lengths yValues: depths)
		 alpha: 0.6;
		 yourself);
	addPlotter: ((MRRugPlot values: depths)
		 beHorizontal;
		 alpha: 0.5;
		 yourself).
chart := chart
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  yourself.
chart
```

### baseTwoGroups

A rug alone: the two groups show as two dense bands of ticks.

![baseTwoGroups](images/MRRugPlot-baseTwoGroups.png)

```smalltalk
| plot chart |
plot := MRRugPlot instanceTwoGroups.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseUnderADensity

The bills of seaborn's tips: a rug under their density, the ticks telling where the curve comes from. The rug is the first plotter, the one the Studio sets.

![baseUnderADensity](images/MRRugPlot-baseUnderADensity.png)

```smalltalk
| bills chart |
bills := MRDensityPlotSeabornExamples tipsBills.
chart := MRChart new.
chart
	addPlotter: ((MRRugPlot values: bills)
		 color: Color black;
		 yourself);
	addPlotter: (MRDensityPlot values: bills).
chart := chart
	  xLabel: 'total_bill';
	  yLabel: 'Density';
	  yourself.
chart
```

## Parameters of MRRugPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Mark values of the x axis on the bottom of the plot area, or of the y axis along its left side. |
| Height | `height:` | `0.025` | Set the length of the ticks, as a fraction of the plot area. |
| Color | `color:` | `-` | Draw every tick in this color. |
| Line width | `lineWidth:` | `1` | Set the width of the ticks, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Orientation

Mark values of the x axis on the bottom of the plot area, or of the y axis along its left side. Shown on `baseOnBothAxesOfAScatter`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRRugPlot-orientation-vertical.png) | ![horizontal](images/MRRugPlot-orientation-horizontal.png) |

### Height

Set the length of the ticks, as a fraction of the plot area. Shown on `baseOnBothAxesOfAScatter`.

| `height: 0.1` |
| --- |
| ![0.1](images/MRRugPlot-height-0.1.png) |

### Color

Draw every tick in this color. Shown on `baseOnBothAxesOfAScatter`.

| `color: Color black` |
| --- |
| ![black](images/MRRugPlot-color-black.png) |

### Line width

Set the width of the ticks, in points. Shown on `baseOnBothAxesOfAScatter`.

| `lineWidth: 2` |
| --- |
| ![2](images/MRRugPlot-lineWidth-2.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseOnBothAxesOfAScatter`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRRugPlot-alpha-0.4.png) | ![1](images/MRRugPlot-alpha-1.png) |

## API

### instance creation (class side)

- `values: aCollection`: Answer a rug of aCollection: numbers, or one collection of numbers per dataset.

### accessing - data

- `values`
- `values: aCollection`: Set the numbers I mark: numbers, or one collection of numbers per dataset.

### accessing - style

- `color`
- `color: aColorOrCollection`: Set the color of the ticks: one for all or one per dataset.
- `colorAt: anIndex`: Answer the color of a dataset: my color, or the one my chart gave it.
- `height`
- `height: aFraction`: Set the length of the ticks as a fraction of the plot area (0.025 by default, as seaborn's height).
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the ticks in points (1 by default).

### axes

- `colorCount`: Answer one color of the palette per dataset.

### options

- `beHorizontal`: Mark values of the y axis, with ticks along the left side of the plot area.
- `beVertical`: Mark values of the x axis, with ticks standing on the bottom of the plot area, the default.

### testing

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
