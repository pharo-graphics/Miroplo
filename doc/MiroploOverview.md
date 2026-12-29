# Miroplo overview

Miroplo draws statistical plots in [Bloc](https://github.com/pharo-graphics/Bloc). Four roles share the work, from the window down to the data, as matplotlib's Figure, Axes and artists:

| Role | Class | Owns | matplotlib | seaborn |
| --- | --- | --- | --- | --- |
| Figure | `MRFigure` | a grid of cells, the shared palette, the window and the export | Figure | the figure of a grid |
| Chart | `MRChart` and its subclasses | one coordinate system: transform, axes, limits, ticks, title, legend, color bars | Axes | the axes |
| Composite chart | `MRCompositeChart` subclasses | several charts linked into one unit | axes made with `sharex` / `sharey` | JointGrid, PairGrid, FacetGrid, ClusterGrid |
| Plotter | `MRPlotter` subclasses | one way of drawing data: statistics and patches | the artists made by `plot`, `scatter`, `hist` | an axes-level function |

Every page of this documentation ([the list](README.md)) is about one chart, composite chart or plotter. [MiroploImplementationConcerns](MiroploImplementationConcerns.md) covers what they have in common.

## A first plot

A plotter is created from its data, added to a chart, and the chart is shown, alone or in a figure:

```smalltalk
| chart |
chart := MRChart new.
chart addPlotter: (MRLinePlot xValues: (1 to: 10) yValues: ((1 to: 10) collect: [ :each | each sqrt ])).
chart
	title: 'Square root';
	xLabel: 'x';
	yLabel: 'sqrt(x)'.
chart show: 'A first plot'
```

The same chart in a cell of a two-by-two figure, saved as a PNG:

```smalltalk
| figure |
figure := MRFigure rows: 2 columns: 2.
figure extent: 1000 @ 700.
figure chartAtRow: 1 column: 1 put: chart.
figure saveAsPNG: 'plots.png' asFileReference dpi: 150
```

## Figure: `MRFigure`

A figure lays charts out in a grid of cells and shows them or exports them.

- `rows:columns:` creates it, with a chart in each cell; `rows:columns:chartClass:` chooses the kind of chart (`MRPolarChart`, `MRKiviat`...).
- `chartAtRow:column:` answers a chart, and `chartAtRow:column:put:` puts another one, or a composite chart, in a cell.
- `extent:` sets its size in pixels.
- `show:` opens it in a window. `saveAsPNG:`, `saveAsPNG:dpi:`, `saveAsPDF:` and `saveAsSVG:` export it.
- `uniquePalette:` gives all its charts one palette, so the same series has the same color everywhere.

The charts of a figure are independent: each has its own axes. Charts that must line up are a composite chart, which stands in one cell.

![A figure of four charts](images/overview-MRHistogramPlot.png)

## Chart: `MRChart`

A chart is one coordinate system. It owns:

- the data transform that turns data into places, and the plot area where the patches stand;
- the axes: their scales (`xScale:`, linear or log), their limits (automatic, given by `xLimits:`, or shared with another chart), their ticks and tick labels, their titles (`xLabel:`, `yLabel:`);
- the title, the legend (`legend`, `legendLocation:`), the grid, the zero lines, the color bars (`addColorBarFor:`);
- the look of its texts (`fontFamily:`, `fontScale:`...) and of its plot area (`backgroundColor:`, `gridColor:`, `hideFrame`);
- the palette, which gives the next colors to each plotter added.

Its children are plotters (`addPlotter:`), which all share its axes: several plots of different kinds can stand in one chart. When a plotter changes, the chart rebuilds: limits, patches, ticks and legend.

A new kind of coordinates is a subclass of `MRChart`, and every plotter draws in it unchanged:

- `MRPolarChart` puts the plotters in polar coordinates;
- `MRKiviat` (radar charts) gives each axis its own scale;
- `MRPieChart` holds a pie;
- `MRTreeMapChart` gives its whole area to the boxes of a tree map, with no axes.

See [MRChart](MRChart.md).

## Composite chart: `MRCompositeChart`

A composite chart holds several charts whose axes are linked, and behaves as one unit. It has one title and one legend, and it stands in one cell of a figure, or alone.

| Composite | What it shows | Its charts |
| --- | --- | --- |
| [MRJointPlot](MRJointPlot.md) | points (x, y) with the distributions of x and y in the margins | a main chart and two margin charts sharing its x and y |
| [MRPairPlot](MRPairPlot.md) | every pair of several variables | a grid of scatter plots, distributions on the diagonal |
| [MRClusterMap](MRClusterMap.md) | a heatmap ordered by the clustering of its rows and columns | the heatmap and two dendrograms |
| [MRFacetGrid](MRFacetGrid.md) | the same plot of each subset of the data | one chart per value of one or two variables |

The charts are linked in two ways:

- shared limits: `MRChart>>shareXOf:`, `shareYOf:` copy the limits of another chart, and `shareLimitsAmong:` makes a group cover the data of all its charts;
- fixed margins: `margins:` gives charts the same room around their plot areas, so that the areas line up.

A composite chart is not a subclass of `MRChart`: a chart has exactly one transform and one pair of axes, and a composite has several. It answers `isChart` true and the messages a figure and the Studio send a chart (`title:`, `legend`, `plotters`), forwarding them to its main chart or to all its charts.

![A joint plot](images/overview-MRJointPlot.png)

## Plotter: `MRPlotter`

A plotter is one way of drawing data. It:

- holds the data, given to a class-side creation message (`MRScatterPlot xValues:yValues:`, `MRHistogramPlot xValues:`, `MRBoxPlot values:`, `MRHeatmapPlot matrix:`...);
- computes what the data show: the bins of a histogram, the quartiles of a box plot, the kernel density of a violin;
- builds patches (`patches`) in the data coordinates of its chart: rectangles, polygons, markers, wedges;
- tells its chart what it needs, without knowing how the chart works:
  - the values to cover (`requiredValuesOn:`);
  - the ticks it places (`managedTicksOn:`: one per category of a bar plot);
  - the axes on a log scale (`logAxes`) or turned around (`invertedAxes`);
  - an aspect ratio (`aspectRatio`);
  - its legend entries (`legendEntries`);
  - whether it fills the plot area (`fillsPlotArea`).

The same plotter draws in any chart: in a cartesian chart, in polar coordinates, in a cell of a facet grid.

A plotter with several datasets keeps each one as a part (`describedParts`): the series of a bar plot, the rows of a Kiviat plot. Messages configure the whole plotter (`beStacked`, `showValues`) or one part (`bars series first color: Color red`).

Plotters share one vocabulary for the same ideas: `xValues:` and `yValues:` for the data, `color:`, `alpha:`, `label:`, `beHorizontal` / `beVertical`, `displayedAsAreas` / `displayedAsOutlines`. A plotter is extended by new messages rather than by a new plotter class when it can draw the variant itself:

- the bubbles are `MRScatterPlot sizeValues:`;
- the count plot is `MRBarPlot countsOf:`;
- the boxen plot is `MRBoxPlot showLetterValues`;
- the Marimekko chart is `MRBarPlot proportionalWidths`;
- the 2D histogram is `MRHexbinPlot squareBins`.

## Who does what

| Task | Done by |
| --- | --- |
| Lay charts out, open a window, export | the figure |
| Choose limits, place ticks and labels, place the legend, give colors | the chart |
| Line several charts up, share their axes | the composite chart |
| Compute statistics, build patches, name the legend entries | the plotter |
| Draw a patch at its place | the patch, through the transform of its chart |

## The Studio

`MRStudioPresenter` opens every plot with its parameters, as the class describes them (`parametersOn:`). It edits three levels: the chart, the plot, and each part of the plot. A composite chart is edited by its own settings: for a pair plot or a facet grid, editing one plot would change one cell (`editsMainPlot`).

```smalltalk
MRStudioPresenter exampleStudio
```
