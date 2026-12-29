# MRHeatmapPlot

I am a heatmap of a `MRChart`: I show the numbers of a matrix by the colors of cells (`MRHeatmapCell`). `rowNames:` and `columnNames:` name the rows and columns, and `showAmounts` / `hideAmounts` write the numbers in the cells or not. `linearScale` / `logScale` choose how numbers become colors, `center:` puts a number in the middle of a diverging color map, and `squareCells` makes the cells square.

## Examples

```
MRHeatmapPlot exampleAnnotated.
MRHeatmapPlot exampleOptions.
MRHeatmapPlot exampleInteraction.
MRHeatmapPlotSeabornExamples exampleFlightsSquare
```

## Design Rationale

- A clustered heatmap is not a plot of its own: `clusterRows` and `clusterColumns` order the rows and columns by their hierarchical clustering (`MRHierarchicalClustering`, average linkage, Euclidean distance, as seaborn), `keepRowOrder` and `keepColumnOrder` come back to the order given; the matrix keeps the order given (`matrix`, `rowOrder`, `columnOrder`). `MRClusterMap` adds the dendrograms.
- The cell of a row and a column is centered on its numbers, counted from 1: other plotters can be added over it with these coordinates.
- My first row is at the top, as a matrix is written: I ask my chart to turn its y axis around (`MRPlotter>>invertedAxes`).
- Without names, only some rows and columns are numbered, about ten, so that the numbers of a large matrix do not overlap.
- A nil in the matrix is a missing number: it has no cell.
- My settings are Booleans and numbers, never Symbols: the scale is a Boolean of my `MRColorScale`, set by `linearScale` and `logScale`.
- Square cells are an `aspectRatio` (columns / rows) that my chart gives its plot area (`MRChart>>computePlotBoundsIn:`); its color bars then follow the plot area.
- The edge of a cell has its color, unless `edgeColor:` is given, so that no seam shows between two cells. With an `alpha:`, the edges of neighbors overlap and show.

## Usage

1. `MRHeatmapPlot class>>matrix:` creates me with the rows of my matrix, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells my numbers with a `MRColorBar`.
3. My patches answer their `row`, `column` and `amount`, which interaction handlers given to `whenPatch:do:` use, with `rowNameAt:` and `columnNameAt:`.

## Implementation Notes

- Not supported yet: rotated names (long column names overlap).

## Invariants and Assumptions

- The matrix has at least one cell, its rows have the same size, and there are as many names as rows or columns: an error is raised otherwise.

## Base examples

### baseCorrelations

A correlation matrix colored from red to blue between -1 and 1, with its numbers.

![baseCorrelations](images/MRHeatmapPlot-baseCorrelations.png)

```smalltalk
| plot chart |
plot := MRHeatmapPlot instanceCorrelations.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseHarvest

The harvest of seven vegetables by seven farmers, in tons.

![baseHarvest](images/MRHeatmapPlot-baseHarvest.png)

```smalltalk
| plot chart |
plot := MRHeatmapPlot instanceHarvest.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornFlights

The passengers of each month and year: seaborn's heatmap(flights).

![baseSeabornFlights](images/MRHeatmapPlotSeabornExamples-baseSeabornFlights.png)

```smalltalk
| chart |
chart := MRHeatmapPlotSeabornExamples chartOf: MRHeatmapPlotSeabornExamples flights.
chart
```

### baseSeabornFlightsAnnotated

The same heatmap with the numbers in the cells and thin white edges between them: seaborn's annot=True, fmt='d', linewidths=.5.

![baseSeabornFlightsAnnotated](images/MRHeatmapPlotSeabornExamples-baseSeabornFlightsAnnotated.png)

```smalltalk
| chart |
chart := MRHeatmapPlotSeabornExamples chartOf: (MRHeatmapPlotSeabornExamples flights
	   showAmounts;
	   edgeColor: Color white;
	   lineWidth: 0.5;
	   yourself).
chart
```

### baseSeabornFlightsCentered

The months above and below January 1955 in diverging colors: seaborn's center=flights.loc['Jan', 1955].

![baseSeabornFlightsCentered](images/MRHeatmapPlotSeabornExamples-baseSeabornFlightsCentered.png)

```smalltalk
| chart |
chart := MRHeatmapPlotSeabornExamples chartOf: (MRHeatmapPlotSeabornExamples flights
	   colorMap: MRHeatmapPlot divergingMap;
	   center: (MRLinePlotSeabornExamples flightsPassengersByMonth first at: 7);
	   yourself).
chart
```

### baseSeabornFlightsSquare

The same heatmap in square cells, framed by thin lines: seaborn's square=True, linewidths=1, linecolor='white'.

![baseSeabornFlightsSquare](images/MRHeatmapPlotSeabornExamples-baseSeabornFlightsSquare.png)

```smalltalk
| chart |
chart := MRHeatmapPlotSeabornExamples chartOf: (MRHeatmapPlotSeabornExamples flights
	   squareCells;
	   edgeColor: Color white;
	   lineWidth: 1;
	   yourself).
chart
```

## Parameters of MRHeatmapPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Amounts | `hideAmounts, showAmounts` | `#hidden` | Write the number of each cell in it, or not. |
| Scale | `linearScale, logScale` | `#linear` | Map the numbers to colors along a linear scale, or by their orders of magnitude. |
| Cells | `freeCells, squareCells` | `#free` | Let the cells take the shape of the plot area, or make them square. |
| Center | `center:` | `0` | Map this number to the middle of the color map, the ends as far from it on both sides. |
| Edge color | `edgeColor:` | `-` | Draw the edges of the cells in this color (by default the color of each cell, so that no seam shows). |
| Line width | `lineWidth:` | `1` | Set the width of the edges of the cells, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Amounts

Write the number of each cell in it, or not. Shown on `baseCorrelations`.

| `hideAmounts` | `showAmounts` |
| --- | --- |
| ![hidden](images/MRHeatmapPlot-amounts-hidden.png) | ![shown](images/MRHeatmapPlot-amounts-shown.png) |

### Scale

Map the numbers to colors along a linear scale, or by their orders of magnitude. Shown on `baseCorrelations`.

| `linearScale` | `logScale` |
| --- | --- |
| ![linear](images/MRHeatmapPlot-scale-linear.png) | ![log](images/MRHeatmapPlot-scale-log.png) |

### Cells

Let the cells take the shape of the plot area, or make them square. Shown on `baseCorrelations`.

| `freeCells` | `squareCells` |
| --- | --- |
| ![free](images/MRHeatmapPlot-cells-free.png) | ![square](images/MRHeatmapPlot-cells-square.png) |

### Center

Map this number to the middle of the color map, the ends as far from it on both sides. Shown on `baseCorrelations`.

| `center: 0` |
| --- |
| ![0](images/MRHeatmapPlot-center-0.png) |

### Edge color

Draw the edges of the cells in this color (by default the color of each cell, so that no seam shows). Shown on `baseCorrelations`.

| `edgeColor: Color white` |
| --- |
| ![white](images/MRHeatmapPlot-edgeColor-white.png) |

### Line width

Set the width of the edges of the cells, in points. Shown on `baseCorrelations`.

| `lineWidth: 3` |
| --- |
| ![3](images/MRHeatmapPlot-lineWidth-3.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseCorrelations`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRHeatmapPlot-alpha-0.4.png) | ![1](images/MRHeatmapPlot-alpha-1.png) |

## API

### instance creation (class side)

- `matrix: aCollectionOfRows`: Answer a heatmap of aCollectionOfRows, the rows of a matrix: collections of numbers of the same size, nil for a missing one.

### accessing

- `amountAtRow: aRow column: aColumn`: Answer the number of the cell shown at aRow and aColumn, nil when it is missing.
- `amountFormatter`
- `center: aNumber`: Map aNumber to the middle of the color map, the ends being as far from it on both sides, for diverging color maps.
- `columnCount`: Answer the number of columns of my matrix.
- `columnNameAt: anInteger`: Answer the name of the column shown at anInteger, or its number as given without names.
- `columnNames`
- `columnOrder`: Answer the indexes of my columns as given, in the order they are shown.
- `columns`: Answer my columns of numbers, as given.
- `edgeColor`
- `edgeColor: aColor`: Outline the cells in aColor; `Color transparent` leaves gaps of lineWidth between them.
- `hasSquareCells`
- `isLogarithmic`: Answer whether my numbers are mapped to colors by their orders of magnitude.
- `lineWidth`
- `lineWidth: aNumber`: Set the width of the edges in points (1 by default).
- `matrix`: Answer my rows of numbers.
- `rowCount`: Answer the number of rows of my matrix.
- `rowNameAt: anInteger`: Answer the name of the row shown at anInteger, or its number as given without names.
- `rowNames`
- `rowOrder`: Answer the indexes of my rows as given, in the order they are shown.
- `showsAmounts`

### accessing - options

- `amountFormatter: aBlock`: Set a block answering the string written in a cell from its number.
- `colorMap: aPaletteOrBlock`: Set what maps the numbers to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color.
- `columnNames: aCollectionOfStrings`: Set the names of the columns, shown along the x axis.
- `rowNames: aCollectionOfStrings`: Set the names of the rows, shown along the y axis.
- `vMax: aNumberOrNil`: Set the number mapped to the end of the color map (the largest one by default).
- `vMin: aNumberOrNil`: Set the number mapped to the start of the color map (the smallest one by default).

### axes

- `aspectRatio`: Answer the ratio of my columns to my rows when my cells are square.
- `colorCount`: My colors come from my color map.
- `colorScale`: Answer what maps my numbers to colors.
- `countOn: anAxis`: Answer the number of my columns along #x, of my rows along #y.
- `invertedAxes`: My first row is at the top, as a matrix is written.
- `managedTicksOn: anAxis`: Answer the ticks of my columns or rows: their names, or the numbers of some of them.
- `namesOn: anAxis`: Answer the names of my columns along #x, of my rows along #y, in the order they are shown, or nil.
- `showsNumbersByColors`: Answer true: my colors tell numbers, which a color bar can show.
- `stickyValuesOn: anAxis`: Answer the sides of my first and last cells: I fill the plot area.
- `tickIndexesOn: anAxis`: Answer at most about ten columns or rows, far enough from each other to be labeled.

### clustering

- `clusterColumns`: Order my columns so that similar ones are side by side, as clusterRows does for rows.
- `clusterRows`: Order my rows so that similar ones are side by side: by the leaves of their hierarchical clustering (average linkage, Euclidean distance, as seaborn's clustermap).
- `columnClustering`: Answer the hierarchical clustering of my columns (see clusterColumns).
- `keepColumnOrder`: Show my columns in the order given, the default.
- `keepRowOrder`: Show my rows in the order given, the default.
- `rowClustering`: Answer the hierarchical clustering of my rows (see clusterRows).

### options

- `defaultAmountFormatter`: Print the numbers of the cells with the decimals they all need, two at most, the default.
- `freeCells`: Let my cells take the shape of the plot area, the default.
- `hideAmounts`: Write no number in the cells, the default.
- `linearScale`: Map the numbers to colors along a linear scale, the default.
- `logScale`: Map the numbers to colors by their orders of magnitude; the cells of numbers that are not positive have no color.
- `noCenter`: Map the ends of the color map to the limits of my numbers, whatever is in the middle, the default.
- `noEdges`: Outline each cell in its own color, so that no edge shows, the default.
- `numberedColumns`: Show the numbers of the columns along the x axis, the default.
- `numberedRows`: Show the numbers of the rows along the y axis, the default.
- `showAmounts`: Write the number of each cell in it. A cell too small for its number does not show it.
- `squareCells`: Make my cells square: my chart narrows its plot area to my columns and rows.

### testing

- `clustersColumns`
- `clustersRows`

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
