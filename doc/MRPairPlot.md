# MRPairPlot

I am a pair plot: a grid of charts, one per pair of variables, the scatter plot of the variable of the row against the one of the column, and the distribution of each variable on the diagonal, as seaborn's pairplot. I show at once how several measures relate.

## Examples

```
MRPairPlot exampleVariations
```

## Design Rationale

- I am a `MRCompositeChart` built from data, not around a chart: the variables (`variables:`, name -> values) and, as seaborn's hue, groups of rows (`hue:`), each in a color of the palette. Each cell is an ordinary `MRChart` with a `MRScatterPlot` per group, or on the diagonal a `MRHistogramPlot` or a `MRDensityPlot` per group (`diagonalHistograms`, `diagonalDensities`, the default with groups).
- The charts of a column share the x limits of its diagonal chart, those of a row the y limits of its first chart off the diagonal (`MRChart>>shareXOf:`, `shareYOf:`); their margins are fixed so that the plot areas line up, room for tick labels and titles being left only in the left column and the bottom row.
- `corner` leaves out the charts above the diagonal, which repeat those below it turned around.
- In the Studio, I am edited by my own settings only (`editsMainPlot`): editing the plot of one chart would change one cell of the grid. Every setting rebuilds the grid.
- The diagonal charts hide their count axis; seaborn instead shows on the first one the ticks of its row variable.

## Usage

1. `MRPairPlot class>>variables:` creates me; I am shown as a chart (see `MRCompositeChart`).
2. `chartAtRow:column:` answers a cell, an empty element above the diagonal of a corner grid.

## Base examples

### basePenguins

The four measures of the penguins paired: seaborn's pairplot(penguins).

![basePenguins](images/MRPairPlot-basePenguins.png)

```smalltalk
| chart |
chart := MRPairPlot instancePenguins.
chart
```

### basePenguinsBySpecies

One color per species, densities on the diagonal: seaborn's pairplot(penguins, hue='species').

![basePenguinsBySpecies](images/MRPairPlot-basePenguinsBySpecies.png)

```smalltalk
| chart |
chart := MRPairPlot instancePenguins
	  hue: MRPairPlot penguinSpeciesLabels;
	  yourself.
chart
```

### basePenguinsCorner

The lower triangle only, histograms on the diagonal: seaborn's pairplot(penguins, hue='species', diag_kind='hist', corner=True).

![basePenguinsCorner](images/MRPairPlot-basePenguinsCorner.png)

```smalltalk
| chart |
chart := MRPairPlot instancePenguins
	  hue: MRPairPlot penguinSpeciesLabels;
	  diagonalHistograms;
	  corner;
	  yourself.
chart
```

## Parameters of MRPairPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Diagonal | `diagonalDensities, diagonalHistograms` | `#histograms` | Show each variable on the diagonal as a histogram or as a density. |
| Grid | `corner, fullGrid` | `#full` | Show all the pairs, or the lower triangle only. |
| Marker size | `markerSize:` | `3` | Set the size of the points, in points. |
| Point alpha | `pointAlpha:` | `0.7` | Set the opacity of the points. |
| Title | `title:` | `''` | Set the title shown above all the charts. |

### Diagonal

Show each variable on the diagonal as a histogram or as a density. Shown on `basePenguins`.

| `diagonalHistograms` | `diagonalDensities` |
| --- | --- |
| ![histograms](images/MRPairPlot-diagonal-histograms.png) | ![densities](images/MRPairPlot-diagonal-densities.png) |

### Grid

Show all the pairs, or the lower triangle only. Shown on `basePenguins`.

| `fullGrid` | `corner` |
| --- | --- |
| ![full](images/MRPairPlot-grid-full.png) | ![corner](images/MRPairPlot-grid-corner.png) |

### Marker size

Set the size of the points, in points. Shown on `basePenguins`.

| `markerSize: 6` |
| --- |
| ![6](images/MRPairPlot-markerSize-6.png) |

### Point alpha

Set the opacity of the points. Shown on `basePenguins`.

| `pointAlpha: 0.3` |
| --- |
| ![0.3](images/MRPairPlot-pointAlpha-0.3.png) |

### Title

Set the title shown above all the charts. Shown on `basePenguins`.

| `title: 'Penguins'` |
| --- |
| ![Penguins](images/MRPairPlot-title-Penguins.png) |

## API

### instance creation (class side)

- `variables: someAssociations`: Answer a pair plot of the variables, given as name -> values, all of the same size.

### studio (class side)

- `editsMainPlot`: Answer false: the Studio edits my own settings only, since editing one plot would change one cell of my grid.

### accessing

- `chartAtRow: aRow column: aColumn`: Answer the chart of the row and the column, counted from 1: the variable of the row on its y axis and of the column on its x axis; an empty element above the diagonal in a corner grid.
- `mainChart`: Answer the first chart below the diagonal, standing for me.

### accessing - data

- `groups`: Answer my groups of rows, as label -> indexes; none without hue.
- `hue: someLabels`: Split the rows in groups by someLabels, one per row, each group in a color of the palette, in the order of their first row, as seaborn's hue. The diagonal then shows densities.
- `variables`
- `variables: someAssociations`: Set the variables I pair, as name -> values, all of the same size.

### building

- `rebuild`: Build my grid of charts again: one per pair of variables, linked by column on x and by row on y.

### options

- `corner`: Leave the charts above the diagonal out: they repeat those below it, turned around (seaborn's corner=True).
- `diagonalDensities`: Show a density of each variable on the diagonal, the default with groups.
- `diagonalHistograms`: Show a histogram of each variable on the diagonal, the default without groups.
- `fullGrid`: Show the charts above the diagonal too, the default.
- `markerSize: aNumberOfPoints`: Set the size of the points of the scatter plots, in points (3 by default).
- `pointAlpha: aFraction`: Set the opacity of the points of the scatter plots (0.7 by default).

### testing

- `isCorner`
- `showsDensities`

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
