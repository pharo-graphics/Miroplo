# MRJointPlot

I am a joint plot: a chart of points (x, y) with the distribution of the x values above it and of the y values on its right, as seaborn's jointplot.

## Examples

```
MRJointPlot exampleVariations
```

## Design Rationale

- I am built around a main chart (`around:`), given or made for a plotter, rather than from data: any plotter showing points (scatter, hexbin, regression, bivariate density, as they answer `canBeDisplayedIn:`) can stand in the middle, with its own settings; its data come back for the margins through `pairsOfValues`, in its color (`colorOfPoints`).
- The marginal charts share the limits of the main chart and their plot areas line up with its own (fixed margins). They show one histogram per plotter (`marginalHistograms`), or a density when the main chart has several groups (`marginalDensities`, seaborn's hue), clipped to the shared limits.
- The layout is three linear rows and columns weighted by `ratio:` (5, as seaborn's ratio), not a figure grid, whose cells are all the same size.

## Usage

1. `MRJointPlot class>>around:` creates me; I am shown as a chart (see `MRCompositeChart`).
2. When the plotters of the main chart change data, `refreshMarginals` shows their distributions again.

## Base examples

### basePenguinBills

The bills of the penguins as points, with the histograms of their lengths and depths.

![basePenguinBills](images/MRJointPlot-basePenguinBills.png)

```smalltalk
| chart |
chart := MRJointPlot instancePenguinBills.
chart
```

### basePenguinsBySpecies

One color per species, the margins showing their densities: seaborn's jointplot(..., hue='species').

![basePenguinsBySpecies](images/MRJointPlot-basePenguinsBySpecies.png)

```smalltalk
| chart |
chart := MRChart new.
MRRegressionPlotSeabornExamples penguinSpecies do: [ :species |
	chart addPlotter: ((MRScatterPlot
		  xValues: (species value collect: [ :each | MRHexbinPlotSeabornExamples penguinBillLengths at: each ])
		  yValues: (species value collect: [ :each | MRHexbinPlotSeabornExamples penguinBillDepths at: each ]))
			 label: species key;
			 yourself) ].
chart := (MRJointPlot around: chart)
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  legend;
	  yourself.
chart
```

### basePenguinsDensities

Bivariate densities per species in the middle, densities in the margins: seaborn's jointplot(..., hue='species', kind='kde').

![basePenguinsDensities](images/MRJointPlot-basePenguinsDensities.png)

```smalltalk
| chart |
chart := MRChart new.
MRRegressionPlotSeabornExamples penguinSpecies do: [ :each |
	chart addPlotter: (MRBivariateDensityPlotSeabornExamples densityOf: each) ].
chart := (MRJointPlot around: chart)
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  legend;
	  yourself.
chart
```

### basePenguinsHexbin

Hexagons in the middle, the chart of `MRHexbinPlotSeabornExamples class>>baseSeabornPenguinBills`: seaborn's jointplot(..., kind='hex').

![basePenguinsHexbin](images/MRJointPlot-basePenguinsHexbin.png)

```smalltalk
| chart |
chart := MRJointPlot around: MRHexbinPlotSeabornExamples baseSeabornPenguinBills.
chart
```

### basePenguinsRegression

A regression in the middle and densities in the margins: seaborn's jointplot(..., kind='reg').

![basePenguinsRegression](images/MRJointPlot-basePenguinsRegression.png)

```smalltalk
| chart |
chart := (MRJointPlot around:
	   (MRRegressionPlot
		    xValues: MRHexbinPlotSeabornExamples penguinBillLengths
		    yValues: MRHexbinPlotSeabornExamples penguinBillDepths))
	  marginalDensities;
	  xLabel: 'bill_length_mm';
	  yLabel: 'bill_depth_mm';
	  yourself.
chart
```

## Parameters of MRJointPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Marginals | `marginalDensities, marginalHistograms` | `#histograms` | Show the distributions in the margins as histograms or as densities. |
| Ratio | `ratio:` | `5` | Make the main chart this many times as wide and as high as the marginal ones. |
| Title | `title:` | `''` | Set the title shown above all the charts. |

### Marginals

Show the distributions in the margins as histograms or as densities. Shown on `basePenguinBills`.

| `marginalHistograms` | `marginalDensities` |
| --- | --- |
| ![histograms](images/MRJointPlot-marginals-histograms.png) | ![densities](images/MRJointPlot-marginals-densities.png) |

### Ratio

Make the main chart this many times as wide and as high as the marginal ones. Shown on `basePenguinBills`.

| `ratio: 2` |
| --- |
| ![2](images/MRJointPlot-ratio-2.png) |

### Title

Set the title shown above all the charts. Shown on `basePenguinBills`.

| `title: 'Penguins'` |
| --- |
| ![Penguins](images/MRJointPlot-title-Penguins.png) |

## API

### composites (class side)

- `showsPairsOfValues`: Answer true: my main chart shows points (x, y).

### instance creation (class side)

- `around: aChartOrPlotter`: Answer a joint plot whose main chart is aChartOrPlotter, or a chart holding the plotter aChartOrPlotter, with the distributions of its x values above it and of its y values on its right.

### accessing

- `mainChart`: Answer the chart in my middle.
- `rightChart`: Answer the marginal chart on the right of my main chart, showing the y values.
- `topChart`: Answer the marginal chart above my main chart, showing the x values.

### options

- `marginalDensities`: Show the distributions in the margins as densities, the default for several groups of points (seaborn's hue).
- `marginalHistograms`: Show the distributions in the margins as histograms, the default for one group of points.
- `ratio`
- `ratio: aNumber`: Make my main chart aNumber times as wide and as high as my marginal charts (5 by default, as seaborn's ratio).
- `refreshMarginals`: Show again the distributions of the plotters of my main chart, after they changed.

### testing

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
