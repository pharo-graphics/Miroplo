# MRBivariateDensityPlot

I am the density of points in the plane, estimated by a kernel and drawn as the contours of `MRContourPlot`: seaborn's bivariate kdeplot. I show where points are dense when a scatter plot has too many of them to tell.

## Examples

```
MRBivariateDensityPlotSeabornExamples examplePenguins
```

## Design Rationale

- I compute the grid of my superclass from my points (`xValues:yValues:`): a `MRBivariateKernelDensity` on `points:` by `points:` values (60 by default), extending `cut:` kernel deviations (3) beyond the extreme points.
- My levels are seaborn's iso-proportions: each contour encloses a proportion of the density mass, the lowest one 1 - `threshold:` (0.95 by default), the others evenly spaced up from it; `levels:` sets how many (9, seaborn's levels=10 without its top level, which is a point). The proportions of mass are comparable from one dataset to another, where values of the density are not.
- As seaborn, I draw outlines in one color by default, and leave the region below the lowest level empty when filled: one color per dataset makes several densities on one chart readable (one per group, with `label:`).
- The kernel width follows the vocabulary of `MRDensityPlot`: `bandwidthByScott` (the default) and `bandwidthFactor:`.

## Usage

1. `MRBivariateDensityPlot class>>xValues:yValues:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting estimates the density again; `estimate` answers it.

## Base examples

### basePenguinBills

The density of the bills of the penguins, as contour lines.

![basePenguinBills](images/MRBivariateDensityPlot-basePenguinBills.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: MRBivariateDensityPlot instancePenguinBills;
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  yourself.
chart
```

### baseSeabornPenguinsBySpecies

One density per species: seaborn's kdeplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', hue='species').

![baseSeabornPenguinsBySpecies](images/MRBivariateDensityPlotSeabornExamples-baseSeabornPenguinsBySpecies.png)

```smalltalk
| chart |
chart := (MRBivariateDensityPlotSeabornExamples chartOf: (MRRegressionPlotSeabornExamples penguinSpecies collect: [ :each | MRBivariateDensityPlotSeabornExamples densityOf: each ]))
	  legend;
	  yourself.
chart
```

### baseSeabornPenguinsFilled

The density of the bills of the penguins, filled: seaborn's kdeplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', fill=True).

![baseSeabornPenguinsFilled](images/MRBivariateDensityPlotSeabornExamples-baseSeabornPenguinsFilled.png)

```smalltalk
| chart |
chart := MRBivariateDensityPlotSeabornExamples chartOf: { (MRBivariateDensityPlot instancePenguinBills
	   displayedAsAreas;
	   yourself) }.
chart
```

### baseSeabornPenguinsOverPoints

Few levels in black over the points, the lowest enclosing 80% of the mass: seaborn's scatterplot then kdeplot(levels=5, thresh=.2, color='k'). The density is the first plotter, the one the Studio sets.

![baseSeabornPenguinsOverPoints](images/MRBivariateDensityPlotSeabornExamples-baseSeabornPenguinsOverPoints.png)

```smalltalk
| chart |
chart := MRBivariateDensityPlotSeabornExamples chartOf: {
	  (MRBivariateDensityPlot instancePenguinBills
		   levels: 4;
		   threshold: 0.2;
		   color: Color black;
		   yourself).
	  ((MRScatterPlot xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths)
		   alpha: 0.5;
		   yourself) }.
chart
```

## Parameters of MRBivariateDensityPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Display | `displayedAsAreas, displayedAsOutlines` | `#outlines` | Draw the contour lines, or fill the region above each level. |
| Levels | `levels:` | `9` | Draw this many contours, enclosing evenly spaced proportions of the density mass. |
| Threshold | `threshold:` | `0.05` | Leave out the lowest region holding this fraction of the density mass. |
| Bandwidth factor | `bandwidthFactor:` | `0.38` | Give the kernel the covariance of the points times the square of this factor: smaller shows more details (Scott's rule gives about 0.38 for the penguins). |
| Cut | `cut:` | `3` | Extend the grid this many kernel deviations beyond the extreme points. |
| Color | `color:` | `-` | Draw the contours in this color: the lines in it, the areas from a light tint to it. |
| Line width | `lineWidth:` | `1` | Set the width of the contour lines, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Display

Draw the contour lines, or fill the region above each level. Shown on `basePenguinBills`.

| `displayedAsOutlines` | `displayedAsAreas` |
| --- | --- |
| ![outlines](images/MRBivariateDensityPlot-display-outlines.png) | ![areas](images/MRBivariateDensityPlot-display-areas.png) |

### Levels

Draw this many contours, enclosing evenly spaced proportions of the density mass. Shown on `basePenguinBills`.

| `levels: 4` |
| --- |
| ![4](images/MRBivariateDensityPlot-levels-4.png) |

### Threshold

Leave out the lowest region holding this fraction of the density mass. Shown on `basePenguinBills`.

| `threshold: 0.2` |
| --- |
| ![0.2](images/MRBivariateDensityPlot-threshold-0.2.png) |

### Bandwidth factor

Give the kernel the covariance of the points times the square of this factor: smaller shows more details (Scott's rule gives about 0.38 for the penguins). Shown on `basePenguinBills`.

| `bandwidthFactor: 0.2` | `bandwidthFactor: 0.8` |
| --- | --- |
| ![0.2](images/MRBivariateDensityPlot-bandwidthFactor-0.2.png) | ![0.8](images/MRBivariateDensityPlot-bandwidthFactor-0.8.png) |

### Cut

Extend the grid this many kernel deviations beyond the extreme points. Shown on `basePenguinBills`.

| `cut: 0` |
| --- |
| ![0](images/MRBivariateDensityPlot-cut-0.png) |

### Color

Draw the contours in this color: the lines in it, the areas from a light tint to it. Shown on `basePenguinBills`.

| `color: Color black` |
| --- |
| ![black](images/MRBivariateDensityPlot-color-black.png) |

### Line width

Set the width of the contour lines, in points. Shown on `basePenguinBills`.

| `lineWidth: 2.5` |
| --- |
| ![2.5](images/MRBivariateDensityPlot-lineWidth-2.5.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `basePenguinBills`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRBivariateDensityPlot-alpha-0.4.png) | ![1](images/MRBivariateDensityPlot-alpha-1.png) |

## API

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y).

### instance creation (class side)

- `xValues: someXs yValues: someYs`: Answer the density of the points (x, y), one y value per x value.

### accessing

- `estimate`: Answer my density estimate, a MRBivariateKernelDensity.

### accessing - data

- `pointXs`: Answer the x values of the points whose density I estimate.
- `pointYs`: Answer the y values of the points whose density I estimate.
- `xValues: someXs yValues: someYs`: Set the points whose density I estimate, one y value per x value.

### composites

- `colorOfPoints`: Answer my color.
- `pairsOfValues`: Answer the x values and the y values of my points, for the marginal plots of a composite chart.

### computing

- `automaticLevelValues`: Answer the densities above which lie the proportions 1 - p of the mass, for my level count of p evenly spaced from my threshold to 1, 1 excluded: seaborn's iso-proportion levels.

### options

- `bandwidth`
- `bandwidthByScott`: Give the kernel the covariance of the points times the square of Scott's factor, n^(-1/6), the default.
- `bandwidthFactor: aNumber`: Give the kernel the covariance of the points times the square of aNumber: a smaller one shows more details, a larger one smoother contours.
- `cut`
- `cut: aNumber`: Extend the grid aNumber kernel deviations beyond the extreme points (3 by default, as seaborn).
- `levels: anInteger`: Draw anInteger contours enclosing evenly spaced proportions of the density mass, from 1 - threshold (9 by default, seaborn's levels=10 without its top level, a point).
- `points`
- `points: anInteger`: Estimate the density on a grid of anInteger by anInteger points (60 by default).
- `threshold`
- `threshold: aFraction`: Leave out the lowest region holding aFraction of the density mass: the lowest contour encloses the rest (0.05 by default, as seaborn's thresh).

### testing

- `fillsBelowLowestLevel`: Answer false: below the lowest level lies the threshold of the mass left out, left empty as seaborn does.

## API inherited from MRContourPlot

### instance creation (class side)

- `xValues: someXs yValues: someYs function: aBlock`: Answer the contours of aBlock, from x and y to z, on the grid of someXs and someYs.
- `xValues: someXs yValues: someYs zValues: someRows`: Answer the contours of the grid: one row of z values per y value, one z value per x value in each row.

### accessing

- `levels`: Answer the values of z whose contours I draw, increasing.

### accessing - data

- `xValues`
- `xValues: someXs yValues: someYs zValues: someRows`: Set the grid: one row of z values per y value, one z value per x value in each row, as matplotlib's contour(X, Y, Z).
- `yValues`
- `zValues`

### accessing - style

- `color`: Answer my color, or the one my chart gave me.
- `color: aColor`: Draw every level in aColor when outlined, and the filled levels from white to aColor, instead of my color map.
- `colorMap: aPaletteOrBlock`: Color the levels by a color map: a `MRInterpolatedPalette` (viridis by default) or a block from a fraction between 0 and 1 to a color.
- `colorScale`: Answer what maps the levels to colors.
- `levelColorAt: anIndex`: Answer the color of a level, 0 being the grid under the lowest one: from my color map, or, with one color, that color for the lines and a ramp from a light tint to it for the areas, the higher levels the darker.
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the contour lines, in points (1 by default).

### axes

- `legendEntries`: Answer my label and a swatch of my color, when I have a label.
- `showsNumbersByColors`: Answer whether my colors tell the levels, by my color map: I can then have a color bar.

### computing

- `automaticLevelValues`: Answer my level count of values evenly spread between the smallest and the largest z, ends excluded.

### options

- `automaticLevels`: Choose the levels from their count again (see levels:), the default.
- `displayedAsAreas`: Fill the region above each level, the higher levels over the lower ones, as matplotlib's contourf; the default. As MRDensityPlot>>displayedAsAreas.
- `displayedAsOutlines`: Draw the contour lines only, as matplotlib's contour.
- `levelValues: someNumbers`: Draw the contours of these values of z.
- `levels: anInteger`: Draw anInteger levels, evenly spread between the smallest and the largest z, ends excluded (8 by default).

### testing

- `fillsBelowLowestLevel`: Answer whether, filled, I paint the grid under the lowest level too, as matplotlib's contourf.
- `isFilled`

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
