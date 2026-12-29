# MRHexbinPlot

I am a hexbin of a `MRChart`: I cover the points with a grid of hexagons (`MRHexagonGrid`) and color each `MRHexagonPatch` by the number of points it holds. It shows the density of points too many to be seen apart in a scatter plot. Given a third number per point (`cValues:`), a hexagon shows these numbers reduced to one, their average by default.

## Examples

```
MRHexbinPlot examplePlotType.
MRHexbinPlot exampleHexbinDemo.
MRHexbinPlot exampleOptions.
MRHexbinPlot exampleInteraction.
MRHexbinPlotSeabornExamples examplePenguinBills
```

## Design Rationale

- A 2D histogram is not a plot of its own: `squareBins` bins the points in rectangles of an `MRSquareGrid` instead of the hexagons of an `MRHexagonGrid` (`hexagonalBins`, the default); both grids answer the same messages, so counting, `minCount:`, reductions, color scales and color bars are the same. Several plots of one chart, one per group, share their bins with `region:` and are told apart in the legend by the color of their densest bins (see `MRHexbinPlotSeabornExamples class>>baseSeabornPenguinHistogramBySpecies`).
- `gridSize:`, `gridColumns:rows:`, `region:`, `minCount:`, `reduction:`, `logXScale` / `linearXScale` and `logYScale` / `linearYScale` change the hexagons; `linearScale` / `logScale`, `binCount:`, `binEdges:`, `continuousColors`, `colorMap:`, `vMin:`, `vMax:`, `edgeColor:`, `lineWidth:` and `alpha:` only their colors and edges, and do not count the points again.
- My settings are Booleans, numbers and collections, never Symbols: the scales of x and y are `isXLogarithmic` and `isYLogarithmic`, the color scale is a Boolean of my `MRColorScale`, and the steps are `binCount` or `binEdges`.
- The hexagons without points are shown, with the first color of the color map. `minCount: 1` hides them. They are always hidden with `cValues:`, having no number to show, and transparent with `logScale`, 0 having no logarithm.
- `binCount:` or `binEdges:` colors by steps: the amounts between the same two edges have the same color.
- The limits of the chart follow my region, without margins; the hexagons on its sides are cut by the plot area.
- On a log scale the hexagons are regular in the logarithms of the data.

## Usage

1. `MRHexbinPlot class>>xValues:yValues:` or `MRHexbinPlot class>>points:` creates me with my points, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells my counts with a `MRColorBar`.
3. My patches answer their `center`, `count` and `amount`, which interaction handlers given to `whenPatch:do:` use. `counts` and `amounts` hold the ones of the whole grid.

## Implementation Notes

- My amounts are set to nil when they must be computed again (`rebin`).
- Not supported yet: the marginal densities along the axes (seaborn's joint plots), and color scales other than linear and logarithmic.

## Invariants and Assumptions

- x, y and cValues have the same size, and a log scale needs positive numbers: an error is raised otherwise.
- The points out of `region:` are ignored.

## Base examples

### baseAverageOfSine

Hexagons colored by the average of sin(x) over their points.

![baseAverageOfSine](images/MRHexbinPlot-baseAverageOfSine.png)

```smalltalk
| plot chart |
plot := MRHexbinPlot instanceAverageOfSine.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseCorrelatedPoints

Five hundred points around a line, 15 hexagons across.

![baseCorrelatedPoints](images/MRHexbinPlot-baseCorrelatedPoints.png)

```smalltalk
| plot chart |
plot := MRHexbinPlot instanceCorrelatedPoints.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseFiveThousandPoints

Five thousand points around a line, 20 hexagons across.

![baseFiveThousandPoints](images/MRHexbinPlot-baseFiveThousandPoints.png)

```smalltalk
| plot chart |
plot := MRHexbinPlot instanceFiveThousandPoints.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornGammaHexbin

The gallery hexbin: a thousand points of a gamma against a noisy line, in green hexagons, the empty ones hidden: seaborn's jointplot(x=x, y=y, kind='hex', color='#4CB391').

![baseSeabornGammaHexbin](images/MRHexbinPlotSeabornExamples-baseSeabornGammaHexbin.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRHexbinPlot points: MRHexbinPlotSeabornExamples gammaPoints)
		   gridSize: 25;
		   minCount: 1;
		   colorMap: (MRHexbinPlotSeabornExamples lightMapTo: (Color
			     r: 76
			     g: 179
			     b: 145
			     range: 255));
		   yourself);
	  yourself.
chart
```

### baseSeabornPenguinBills

The bill depth against the bill length of the penguins in blue hexagons: seaborn's jointplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', kind='hex').

![baseSeabornPenguinBills](images/MRHexbinPlotSeabornExamples-baseSeabornPenguinBills.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRHexbinPlot xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths)
		   gridSize: 15;
		   minCount: 1;
		   colorMap: (MRHexbinPlotSeabornExamples lightMapTo: MRLinePlotSeabornExamples deepColors first);
		   yourself);
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  yourself.
chart
```

### baseSeabornPenguinBillsWithColorBar

The same bills colored with rocket, the hexagons outlined in white, with a color bar of the counts.

![baseSeabornPenguinBillsWithColorBar](images/MRHexbinPlotSeabornExamples-baseSeabornPenguinBillsWithColorBar.png)

```smalltalk
| chart |
chart := MRChart new.
chart addColorBarFor: (chart addPlotter: ((MRHexbinPlot xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths)
	  gridSize: 15;
	  minCount: 1;
	  colorMap: MRInterpolatedPalette rocket;
	  edgeColor: Color white;
	  yourself)).
chart := chart
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  yourself.
chart
```

### baseSeabornPenguinHistogram

The body mass against the bill depth of the penguins counted in rectangular bins, a 2D histogram: seaborn's histplot(penguins, x='bill_depth_mm', y='body_mass_g').

![baseSeabornPenguinHistogram](images/MRHexbinPlotSeabornExamples-baseSeabornPenguinHistogram.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRHexbinPlot xValues: MRHexbinPlotSeabornExamples penguinBillDepths yValues: MRHexbinPlotSeabornExamples penguinBodyMasses)
		   squareBins;
		   gridSize: 20;
		   minCount: 1;
		   colorMap: (MRHexbinPlotSeabornExamples lightMapTo: MRLinePlotSeabornExamples deepColors first);
		   noEdges;
		   yourself);
	  xLabel: 'bill_depth_mm';
	  yLabel: 'body_mass_g';
	  yourself.
chart
```

### baseSeabornPenguinHistogramBySpecies

The 2D histograms of the three species, each in a ramp of its color, on the same bins: seaborn's histplot(penguins, x='bill_depth_mm', y='body_mass_g', hue='species').

![baseSeabornPenguinHistogramBySpecies](images/MRHexbinPlotSeabornExamples-baseSeabornPenguinHistogramBySpecies.png)

```smalltalk
| chart depths masses region |
depths := MRHexbinPlotSeabornExamples penguinBillDepths.
masses := MRHexbinPlotSeabornExamples penguinBodyMasses.
region := depths min @ masses min corner: depths max @ masses max.
chart := MRChart new.
MRRegressionPlotSeabornExamples penguinSpecies doWithIndex: [ :species :index |
	chart addPlotter: ((MRHexbinPlot
		  xValues: (species value collect: [ :each | depths at: each ])
		  yValues: (species value collect: [ :each | masses at: each ]))
			 squareBins;
			 gridSize: 20;
			 region: region;
			 minCount: 1;
			 colorMap: (MRHexbinPlotSeabornExamples lightMapTo: (MRLinePlotSeabornExamples deepColors at: index));
			 noEdges;
			 label: species key;
			 yourself) ].
chart := chart
	  xLabel: 'bill_depth_mm';
	  yLabel: 'body_mass_g';
	  legend;
	  yourself.
chart
```

## Parameters of MRHexbinPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Bins | `hexagonalBins, squareBins` | `#hexagonal` | Count the points in hexagons, or in rectangles as a 2D histogram. |
| Grid size | `gridSize:` | `100` | Set the number of bins in a row. |
| Min count | `minCount:` | `0` | Show only the bins of at least this many points. |
| Scale | `linearScale, logScale` | `#linear` | Map the amounts to colors along a linear scale, or by their orders of magnitude. |
| Bin count | `binCount:` | `4` | Color the amounts in this many steps of equal width. |
| Edge color | `edgeColor:` | `-` | Draw the edges of the bins in this color (by default the color of each bin, so that no seam shows). |
| Line width | `lineWidth:` | `1` | Set the width of the edges of the bins, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Bins

Count the points in hexagons, or in rectangles as a 2D histogram. Shown on `baseAverageOfSine`.

| `hexagonalBins` | `squareBins` |
| --- | --- |
| ![hexagonal](images/MRHexbinPlot-bins-hexagonal.png) | ![square](images/MRHexbinPlot-bins-square.png) |

### Grid size

Set the number of bins in a row. Shown on `baseAverageOfSine`.

| `gridSize: 8` | `gridSize: 30` |
| --- | --- |
| ![8](images/MRHexbinPlot-gridSize-8.png) | ![30](images/MRHexbinPlot-gridSize-30.png) |

### Min count

Show only the bins of at least this many points. Shown on `baseAverageOfSine`.

| `minCount: 1` | `minCount: 5` |
| --- | --- |
| ![1](images/MRHexbinPlot-minCount-1.png) | ![5](images/MRHexbinPlot-minCount-5.png) |

### Scale

Map the amounts to colors along a linear scale, or by their orders of magnitude. Shown on `baseAverageOfSine`.

| `linearScale` | `logScale` |
| --- | --- |
| ![linear](images/MRHexbinPlot-scale-linear.png) | ![log](images/MRHexbinPlot-scale-log.png) |

### Bin count

Color the amounts in this many steps of equal width. Shown on `baseAverageOfSine`.

| `binCount: 4` |
| --- |
| ![4](images/MRHexbinPlot-binCount-4.png) |

### Edge color

Draw the edges of the bins in this color (by default the color of each bin, so that no seam shows). Shown on `baseAverageOfSine`.

| `edgeColor: Color white` |
| --- |
| ![white](images/MRHexbinPlot-edgeColor-white.png) |

### Line width

Set the width of the edges of the bins, in points. Shown on `baseAverageOfSine`.

| `lineWidth: 3` |
| --- |
| ![3](images/MRHexbinPlot-lineWidth-3.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseAverageOfSine`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRHexbinPlot-alpha-0.4.png) | ![1](images/MRHexbinPlot-alpha-1.png) |

## API

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y).

### instance creation (class side)

- `points: aCollectionOfPoints`: Answer a hexagonal binning of aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }.
- `xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers`: Answer a hexagonal binning of the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size.

### accessing

- `binCount`
- `binEdges`
- `cValues`
- `cValues: aCollectionOfNumbers`: Set a number per point: each hexagon shows its numbers reduced to one (see reduction:) instead of its number of points.
- `edgeColor`
- `edgeColor: aColor`: Outline the hexagons in aColor; `Color transparent` leaves gaps of lineWidth between them.
- `gridColumns`
- `gridColumns: aColumnCount rows: aRowCount`: Set the number of hexagons in a row and in a column.
- `gridRows`: Answer the number of rows of hexagons, nil when they follow from the columns.
- `gridSize: anInteger`: Set the number of hexagons in a row, their rows making them regular in a square region (100 by default).
- `isLogarithmic`: Answer whether my amounts are mapped to colors by their orders of magnitude.
- `isXLogarithmic`
- `isYLogarithmic`
- `lineWidth`
- `lineWidth: aNumber`: Set the width of the edges in points (1 by default).
- `minCount`
- `reduction`
- `region`
- `xValues`
- `yValues`

### accessing - options

- `colorMap: aPaletteOrBlock`: Set what maps the amounts to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color.
- `minCount: anInteger`: Show only the hexagons of at least anInteger points.
- `reduction: aBlock`: Set the block answering the amount of a hexagon from the numbers of c: of its points (their average by default).
- `region: aRectangleOrNil`: Set the region covered by the hexagons, in data coordinates; the points out of it are ignored. Nil takes the one of the data.
- `vMax: aNumberOrNil`: Set the amount mapped to the end of the color map (the largest one by default).
- `vMin: aNumberOrNil`: Set the amount mapped to the start of the color map (the smallest one by default).

### accessing - results

- `amounts`: Answer the number shown by each hexagon of my grid, nil for the hidden ones.
- `counts`: Answer the number of points in each hexagon of my grid.
- `grid`: Answer my grid, in the logarithms of the data on a log scale.

### axes

- `colorCount`: My colors come from my color map.
- `colorScale`: Answer what maps my amounts, or their steps, to colors.
- `legendEntries`: Answer, when I have a label, my label with a square in the color of my densest bins, so that several plots of one chart, one per group, are told apart.
- `logAxes`: Answer the axes my chart shows on a log scale: those of my logarithmic coordinates.
- `requiredValuesOn: anAxis`: Answer the ends of the region of my grid, the centers of its corner hexagons or the outer sides of its corner rectangles.
- `showsNumbersByColors`: Answer true: my colors tell numbers, which a color bar can show.
- `stickyValuesOn: anAxis`: Answer the ends of my region: autoscaling adds no margin beyond them.

### composites

- `pairsOfValues`: Answer my x values and my y values, for the marginal plots of a composite chart.

### configuring

- `hexagonalBins`: Bin the points in hexagons, the default.
- `squareBins`: Bin the points in rectangles, gridSize: across and as many up (unless gridColumns:rows: says otherwise), making me a 2D histogram (seaborn's histplot with x and y).

### options

- `binCount: anInteger`: Color the amounts in anInteger steps of equal width between the smallest and the largest one: the amounts of a step have the same color.
- `binEdges: aCollectionOfNumbers`: Color the amounts in the steps between aCollectionOfNumbers: the amounts between the same two edges have the same color.
- `continuousColors`: Color each amount along the color map, without steps, the default.
- `countPoints`: Show the number of points of each hexagon, the default.
- `linearScale`: Map the amounts to colors along a linear scale, the default.
- `linearXScale`: Lay my hexagons on a linear scale of x, the default.
- `linearYScale`: Lay my hexagons on a linear scale of y, the default.
- `logScale`: Map the amounts to colors by their orders of magnitude; the hexagons of amounts that are not positive, such as the empty ones, are transparent.
- `logXScale`: Lay my hexagons, and my chart, on a log scale of x: they are regular in the logarithms of x. x must be positive.
- `logYScale`: Lay my hexagons, and my chart, on a log scale of y: they are regular in the logarithms of y. y must be positive.
- `noEdges`: Outline each hexagon in its own color, so that no edge shows, the default.
- `noMinCount`: Show every hexagon of the grid, the empty ones too unless cValues: was given, the default.

### testing

- `hasSquareBins`: Answer whether my bins are rectangles (a 2D histogram) rather than hexagons.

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
