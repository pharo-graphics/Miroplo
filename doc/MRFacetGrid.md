# MRFacetGrid

I am a facet grid: one chart per value of a variable splitting the data rows (or per pair of values of two variables, one along my rows and one along my columns), each chart drawing the same plot of its subset of the data, on the same scales (seaborn's FacetGrid, relplot and displot with col= and row=). I let the eye compare groups that would overlap in one chart.

## Examples

```
MRFacetGrid exampleTitanic
```

## Design Rationale

- Miroplo has no data frame: I receive the labels splitting the rows (one per data row, as `MRBarPlot class>>countsOf:hue:`) and a block answering, for the indexes of the data rows of a facet, a plotter, a collection of plotters or a chart (`columns:plot:`, `rows:plot:`, `rows:columns:plot:`). The block may use any plot, and hue inside a facet.
- I am an `MRCompositeChart`, as `MRPairPlot`: my charts share their limits (`MRChart>>shareLimitsAmong:`, `MRCommonLimits`, covering the data of all of them) unless `independentAxes`; fixed margins line their plot areas up, the inner tick labels are hidden, and the axis titles (`xLabel:`, `yLabel:`) are shown on the outer charts only.
- Each facet is titled name = value, as seaborn (`rowName:`, `columnName:`); `wrap:` lays the facets of one variable out on several lines; `legend` shows the legend once, at the top right.
- In the Studio, I am edited by my own settings only (`editsMainPlot`): editing one plot would change one facet.
- The plots of the facets compute their own statistics: histograms bin each facet on its own data, where seaborn uses the same bins for all.

## Usage

1. My class-side messages create me; every setting builds my charts again with the block.
2. `chartAt:` answers the chart of a facet, the facets counted by row then column.

## Base examples

### baseSeabornPenguinsWrapped

The bills of the penguins, one scatter plot per species, the colors telling the species, wrapped two by line: seaborn's relplot(penguins, x='bill_length_mm', y='bill_depth_mm', col='species', col_wrap=2).

![baseSeabornPenguinsWrapped](images/MRFacetGrid-baseSeabornPenguinsWrapped.png)

```smalltalk
| species lengths depths labels colors chart |
lengths := MRHexbinPlotSeabornExamples penguinBillLengths.
depths := MRHexbinPlotSeabornExamples penguinBillDepths.
labels := MRPairPlot penguinSpeciesLabels.
species := #( 'Adelie' 'Chinstrap' 'Gentoo' ).
colors := MRLinePlotSeabornExamples deepColors.
chart := (MRFacetGrid columns: labels plot: [ :indexes |
	   (MRScatterPlot xValues: (lengths atAll: indexes) yValues: (depths atAll: indexes))
		   color: (colors at: (species indexOf: (labels at: indexes first)));
		   label: (labels at: indexes first);
		   yourself ])
	  columnName: 'species';
	  wrap: 2;
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  yourself.
chart
```

### baseSeabornTitanicAges

The ages of the Titanic passengers, one histogram per class on the same axes: seaborn's displot(titanic, x='age', col='class').

![baseSeabornTitanicAges](images/MRFacetGrid-baseSeabornTitanicAges.png)

```smalltalk
| chart |
chart := MRFacetGrid instanceTitanicAges.
chart
```

### baseSeabornTitanicByClassAndSurvival

The ages of the Titanic passengers, one histogram per class and survival, the rows telling survival: seaborn's displot(titanic, x='age', col='class', row='alive').

![baseSeabornTitanicByClassAndSurvival](images/MRFacetGrid-baseSeabornTitanicByClassAndSurvival.png)

```smalltalk
| rows chart |
rows := MRViolinPlotSeabornExamples titanicRows.
chart := (MRFacetGrid rows: rows third columns: rows second plot: [ :indexes | MRHistogramPlot xValues: (rows first atAll: indexes) ])
	  rowName: 'alive';
	  columnName: 'class';
	  xLabel: 'age';
	  yourself.
chart
```

## Parameters of MRFacetGrid

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Axes | `independentAxes, shareAxes` | `#shared` | Give all the facets the same x and y limits, or let each scale on its own data. |
| Wrap | `wrap:` | `0` | When only columns split the data, lay the facets out this many by line (0 keeps one line). |
| Title | `title:` | `''` | Set the title shown above all the charts. |

### Axes

Give all the facets the same x and y limits, or let each scale on its own data. Shown on `baseSeabornPenguinsWrapped`.

| `shareAxes` | `independentAxes` |
| --- | --- |
| ![shared](images/MRFacetGrid-axes-shared.png) | ![independent](images/MRFacetGrid-axes-independent.png) |

### Wrap

When only columns split the data, lay the facets out this many by line (0 keeps one line). Shown on `baseSeabornTitanicAges`.

| `wrap: 2` |
| --- |
| ![2](images/MRFacetGrid-wrap-2.png) |

### Title

Set the title shown above all the charts. Shown on `baseSeabornPenguinsWrapped`.

| `title: 'Penguins'` |
| --- |
| ![Penguins](images/MRFacetGrid-title-Penguins.png) |

## API

### instance creation (class side)

- `columns: someLabels plot: aBlock`: Answer a grid of one column per distinct label of someLabels, one per data row, in the order of their first occurrence; aBlock answers, for the indexes of the data rows of a facet, a plotter, plotters or a chart (seaborn's col=).
- `rows: someRowLabels columns: someColumnLabels plot: aBlock`: Answer a grid of one facet per pair of a distinct label of someRowLabels and of someColumnLabels (seaborn's row= and col=); see columns:plot:.
- `rows: someLabels plot: aBlock`: Answer a grid of one row per distinct label of someLabels (seaborn's row=); see columns:plot:.

### studio (class side)

- `editsMainPlot`: Answer false: editing one plot would change one facet.

### accessing

- `chartAt: anIndex`: Answer the chart of the facet at anIndex, the facets counted by row then column.
- `columnCount`: Answer the number of columns of my grid.
- `facetAt: anIndex`: Answer the row value -> the column value of the facet at anIndex, in the order of the rows, then the columns; nil for a direction without split.
- `facetCount`: Answer the number of my facets, one per pair of a row value and a column value.
- `indexesOfFacetAt: anIndex`: Answer the indexes of the data rows of the facet at anIndex.
- `mainChart`: Answer my first chart, standing for me.
- `rowCount`: Answer the number of rows of my grid.
- `titleOfFacetAt: anIndex`: Answer the title of the facet at anIndex: name = value for each split, as seaborn.

### building

- `rebuild`: Build my charts again, one per facet, laid out in my grid, their limits shared unless independent.

### configuring

- `columnName: aString`: Name the variable splitting my columns, shown in the titles of the facets as name = value.
- `independentAxes`: Let each chart scale its axes on its own data (seaborn's sharex=False, sharey=False).
- `legend`: Show the legend of the plots once, in the chart at the top right.
- `rowName: aString`: Name the variable splitting my rows, shown in the titles of the facets as name = value.
- `shareAxes`: Give all my charts the same x and y limits, covering the data of all of them, the default; the inner tick labels are hidden.
- `wrap: aColumnCount`: Lay out my facets, when only columns split the data, aColumnCount by line (seaborn's col_wrap).
- `xLabel: aString`: Set the title of the x axes, shown under the charts of my bottom row.
- `yLabel: aString`: Set the title of the y axes, shown on the left of the charts of my left column.

### testing

- `sharesAxes`

## API inherited from MRCompositeChart

### composites (class side)

- `hostedPlotterClasses`: Answer the plotter classes that can stand in my main chart, asking each of them.
- `showsPairsOfValues`: Answer whether my main chart shows points (x, y), so that the plotters doing so can stand in it (see `MRPlotter class>>canBeDisplayedIn:`).

### studio (class side)

- `baseExamples`: Answer my class-side methods marked <baseExample>, sorted by selector: the Studio and the documentation start from them.
- `editsMainPlot`: Answer whether the Studio edits the plot of my main chart beside my own settings: true when my main chart stands for me, as in a joint plot.
- `readsTables`: Answer false: I am built around a chart, not from a table.
- `summary`: Answer the first paragraph of my comment, then the plotters that can stand in my main chart, asking each of them (see `hostedPlotterClasses`).

### accessing

- `charts`: Answer my charts.
- `mainChart`: Answer the chart standing for me: the one whose plotters the Studio edits.
- `palette`: Answer the palette of my main chart.
- `palette: anEnumeratedPalette`: Give anEnumeratedPalette to all my charts.
- `plotters`: Answer the plotters of my main chart: a figure and the Studio take me for a chart.
- `title`: Answer the title shown above all my charts.
- `title: aString`: Set the title shown above all my charts.
- `xLabel: aString`: Set the title of the x axis of my main chart.
- `yLabel: aString`: Set the title of the y axis of my main chart.

### configuring

- `legend`: Show the legend of my main chart.

### displaying

- `figure`: Answer a figure of one cell holding me.
- `saveAsPNG: aFileReference extent: aPoint`: Save me alone, aPoint pixels large, as a PNG in aFileReference. Answer the file.
- `show: aTitle`: Open a window showing me alone. Answer its space.

### testing

- `isChart`: Answer true: I stand where a chart does, in a figure cell or in the Studio.
