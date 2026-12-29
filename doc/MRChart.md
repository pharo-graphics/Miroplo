# MRChart

I am a plot area with its ticks, title, axis titles and legend. I hold plotters (`MRPlotter`), such as a `MRHistogramPlot`, a `MRScatterPlot`, a `MRLinePlot`, a `MRBoxPlot`, a `MRStemPlot`, a `MRDensityPlot`, a `MRErrorBarPlot`, a `MRStairsPlot`, a `MRFillBetweenPlot`, a `MRStackPlot`, a `MRViolinPlot`, a `MRHexbinPlot` or a `MRHeatmapPlot` added by `addPlotter:`, or a `MRBarPlot` added by `barXValues:heightValues:` or `barhYValues:widthValues:`, compute the limits and scales of the data from them, and show their patches in my `MRPlotArea` through a `MRDataTransform`.

## Examples

```
MRChart examplePlottersInOneChart.
MRChart instancePlottersInOneChart.
MRChart instanceHistogram.
MRChart instanceGroupedBars.
MRChart instanceStackedBars.
MRChart instanceLineFormats.
MRChart instanceLinePlotType
```

## Figure, chart, composite chart and plotter

Four roles share the drawing, from the window down to the data, as matplotlib's Figure, Axes and artists.

Figure (`MRFigure`): a layout of charts.
- It owns the grid of cells, a shared palette, export (PNG, PDF, SVG) and the window.
- Its children are charts, independent of each other.
- In matplotlib it is a Figure.

Chart (me, `MRChart`): one coordinate system.
- I own the transform, the x and y axes, ticks, limits, title, legend and color bars.
- My children are plotters, which all share my axes.
- In matplotlib I am an Axes.

Composite chart (`MRCompositeChart`): between a chart and a figure, such as `MRJointPlot` and `MRPairPlot`.
- It holds several charts whose axes are linked: shared limits (`shareXOf:`, `shareYOf:`) and plot areas lined up (`margins:`).
- It behaves as one unit: one title, one legend, one cell of a figure.
- In matplotlib it is axes made with sharex or sharey; in seaborn, a JointGrid or a PairGrid.
- It is not a subclass of me: I have exactly one transform and one pair of axes, and a composite has several.

Plotter (`MRPlotter`): one way of drawing data.
- It computes what the data show and builds patches in the data coordinates of its chart.
- It knows nothing of how the chart places them: the same plotter draws in any chart.
- In matplotlib it is an artist made by plot, scatter or hist; in seaborn, an axes-level function.

## Design Rationale

- All my texts share one font family (`fontFamily:`, Source Sans Pro by default); their sizes are set one by one (`titleFontSize:`, `axisLabelFontSize:`, `tickLabelFontSize:`, `legendFontSize:`) or together from their defaults (`fontScale:`, seaborn's font_scale). My ticks and legend take them when they are rebuilt; my title and axis titles are written again (`MRChart exampleFonts`).
- Tick labels that would overlap are left out, keeping every second one, else every third one..., when the ticks are chosen by the chart or placed by a plotter (`thinTickLabels`, `MRAxisTicks>>mayDropLabels`); ticks given by `xTicks:`, `xTicks:labels:` and their y twins keep all their labels. Turning the labels (`xTickLabelAngle:`) is the other way to make room.
- The legend location is an object (`MRLegendLocation`): #automatic (the default, upper right or beside a plot area filled by its plotter), a corner, the middle of a side, #best, or #outsideRight (`legendLocation:`, `MRChart exampleLegendLocations`).
- Drawing is split in two, as in matplotlib (Axes and artists) and in the grammar of graphics (coordinates and geoms). I own the coordinate system: the data transform that turns data into places, the axes with their limits and scales, the ticks, the grid, the frame and background of my plot area (`backgroundColor:`, `gridColor:`, `hideFrame`), the title and the legend. A plotter owns the data: it computes what they show and builds patches in data coordinates, and tells me which values it needs covered and which colors it takes. Neither knows how the other works: I place the patches through my transform, so the same plotter draws in any chart.
- So a new kind of coordinates is a subclass of me, not of `MRPlotter`: the polar charts (`MRAbstractPolarChart`: `MRPolarChart`, `MRKiviat`, `MRPieChart`) replace my transform, ticks and grid lines, and every plotter draws in them unchanged. `MRTreeMapChart` is one too: it shows no axes and gives its whole plot area to the boxes of a tree map. A new way of drawing data is a plotter, and it works in all the charts.
- The plotters with several datasets keep each one as a part (`MRPlotter>>describedParts`): the series of a `MRBarPlot`, the rows of a `MRKiviatPlot`. The Studio and the documentation show three levels: me, the plot, and each of its parts.

- Autoscaling adds a margin of 5% on each side, stopped by the sticky values of the plotters: the bars of a histogram start exactly at 0. Plotters can also require values to be covered (`MRPlotter>>requiredValuesOn:`): a box plot keeps half a unit around its positions.
- My scales follow my plotters (`MRPlotter>>logAxes`): a histogram with `log: true` puts its value axis on a log scale. A plotter can also turn an axis around (`MRPlotter>>invertedAxes`), as the rows of a heatmap; limits given from the largest to the smallest value do it too.
- Ticks are placed at fixed locations when given (`xTicks:`, `yTicks:`), else where a plotter manages them (`MRPlotter>>managedTicksOn:`: a box plot puts one at each box, a bar plot one at each category), otherwise their number is a setting (`xTickCount`, 6 by default, and `yTickCount`, 8) instead of depending on the axis length: computing it from my size would change my children during the layout pass and trigger another layout.
- My title is a `MRText`, so a line break gives a title on several lines. The axis titles set by `xLabel:` and `yLabel:` are `MRText`s too; the y one is turned a quarter left. `xTickLabelAngle:` turns the x tick labels so that long ones do not overlap. `legendLocation:` puts my legend in another corner of my plot area. `tickLabelFontSize:` and `tickLabelColor:` style the labels of all my ticks.
- The transform, the ticks, the grid lines and the place of the legend are created or chosen by methods of their own (`newTransform`, `newTickOn:location:text:`, `newGridLineFor:`, `showLegend:`), which `MRAbstractPolarChart` and its subclasses redefine, as well as the default settings (`initializeSettings`).
- I have one slot per setting, hence many slots.
- I hold both `MRHistogramPlot` and `MRStairsPlot`. The two can look the same on screen; the difference is what you give them.
  - `MRHistogramPlot` computes the counts from raw data. You give it observations, such as 1,000 measurements. It sorts them into bins (`binNumber:`, `binEdges:` or `binStrategy:`) and computes the height of each bin. It can normalize the heights, stack them, or make them cumulative. It also handles several datasets at once: grouped, stacked or overlaid, drawn as bars, areas or outlines.
  - `MRStairsPlot` draws values you already have. You give it the heights and, optionally, the edges between them (one more edge than values). It draws one horizontal step per value, joined by vertical risers, as an open outline or filled with `fill: true`. It computes nothing.
  - Stairs are also useful for things that aren't counts, for any value that holds over an interval: a price per period, a rate per time slot. `baseline:` controls where the outline starts and ends: 0 by default, one value per step for a varying bottom, or nil for no end risers. `beHorizontal` puts the steps along y.

| | `MRHistogramPlot` | `MRStairsPlot` |
| --- | --- | --- |
| Input | raw observations | values per interval (and edges) |
| Computes | bins, counts, normalization, stacking, cumulative sums | nothing |
| Datasets | one or several | one per plotter |
| Shapes | bars (default), areas, outlines | outline, or filled polygon |
| Patches | one rectangle per bin, or one polygon per dataset | one polygon |

## Usage

1. `MRFigure>>rows:columns:chartClass:` creates me, or I am built apart and placed with `MRFigure>>chartAtRow:column:put:`; I can also be shown alone.
2. `addPlotter:` adds a plotter created by its class (`MRHistogramPlot class>>xValues:`, `MRScatterPlot class>>xValues:yValues:`, `MRLinePlot class>>xValues:yValues:`, `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`, `MRHeatmapPlot class>>matrix:`…), gives it the next colors of my palette (`nextColors:`) and answers it; several plotters of different kinds can share me (`MRChart class>>instancePlottersInOneChart`). `barXValues:heightValues:` and `barhYValues:widthValues:` create a bar plot and add it the same way. `palette:` changes the palette and recolors the plotters already added.
3. When a plotter changes, it sends me `plotterChanged:` and I `rebuild`: scales, limits (`autoScale:`), patches, legend, ticks (`MRTick`), color bars (`MRColorBar`, added by `addColorBarFor:`) after `grid: true`, grid lines (`MRGridLine`) and, after `showXZeroLine` or `showYZeroLine`, zero lines (`MRZeroLine`).
4. `MRChartLayout` computes my plot bounds from the size of my tick labels, title, axis titles and color bars, which gives its extent to my data transform.

- Nil limits mean autoscaling, and a tick formatter is a block answering the label of a value.
- I am mutable and keep my plotters, but each rebuild replaces the ticks, legend and patches I show.

## Implementation Notes

- Not supported yet: axis labels, shared axes, a layout fitting the charts to their labels, the style of the plot types page (small figure).

## Base examples

### basePenguinMasses

A chart of the penguins of each species below and above their average body mass.

![basePenguinMasses](images/MRChart-basePenguinMasses.png)

```smalltalk
| chart |
chart := MRChart new.
chart addPlotter: MRBarPlot basePenguinMasses.
chart
```

## Parameters of MRChart

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Title | `title:` | `-` | Set the title shown above my plot area; a line break gives a title on several lines. |
| X label | `xLabel:` | `''` | Write a title under the x axis. |
| Y label | `yLabel:` | `''` | Write a title along the y axis, turned to read upwards. |
| Legend | `legend` | `false` | Show a legend with the label of each dataset that has one. |
| Legend location | `legendLocation:` | `#automatic` | Put the legend in the upper right corner, or beside the plot area when bars fill it (automatic); in a corner or at the middle of a side of the plot area, where it covers the fewest patches (best), or beside the plot area (outsideRight). |
| Grid | `grid:` | `false` | Show or hide lines across the plot area at each tick. |
| X scale | `xScale:` | `#linear` | Set #linear or #log. |
| Y scale | `yScale:` | `#linear` | Set #linear or #log. |
| X ticks | `hideXTicks, showXTicks` | `true` | Show or hide the ticks of the x axis, mark and label. |
| Y ticks | `hideYTicks, showYTicks` | `true` | Show or hide the ticks of the y axis, mark and label. |
| X tick label angle | `xTickLabelAngle:` | `0` | Turn the labels of the x ticks counterclockwise, in degrees, so that long ones do not overlap. |
| Font family | `fontFamily:` | `'Source Sans Pro'` | Write all the texts of the chart in this font family. |
| Font scale | `fontScale:` | `1` | Write all the texts this many times as large as their default sizes. |
| Title font size | `titleFontSize:` | `14` | Write my title in aNumber points (14 by default). |
| Axis label font size | `axisLabelFontSize:` | `12` | Write the titles of my axes in aNumber points (12 by default). |
| Tick label font size | `tickLabelFontSize:` | `11` | Write the labels of my ticks in aNumber points (11 by default). |
| Legend font size | `legendFontSize:` | `11` | Write the labels of my legend in aNumber points (11 by default). |
| Tick label color | `tickLabelColor:` | `Color black` | Write the labels of my ticks in aColor. |
| Y zero line | `hideYZeroLine, showYZeroLine` | `false` | Draw a line at the value 0 of the y axis, above the plots: the base of bars going up and down. |
| Background color | `backgroundColor:` | `Color white` | Fill the plot area with this color. |
| Grid color | `gridColor:` | `-` | Draw the grid lines in this color instead of their grey. |
| Frame | `hideFrame, showFrame` | `#shown` | Draw a black edge around the plot area, or none. |

### Title

Set the title shown above my plot area; a line break gives a title on several lines. Shown on `basePenguinMasses`.

| `title: 'Penguins'` |
| --- |
| ![Penguins](images/MRChart-title-Penguins.png) |

### X label

Write a title under the x axis. Shown on `basePenguinMasses`.

| `xLabel: 'Species'` |
| --- |
| ![Species](images/MRChart-xLabel-Species.png) |

### Y label

Write a title along the y axis, turned to read upwards. Shown on `basePenguinMasses`.

| `yLabel: 'Body mass (g)'` |
| --- |
| ![Bodymassg](images/MRChart-yLabel-Bodymassg.png) |

### Legend

Show a legend with the label of each dataset that has one. Shown on `basePenguinMasses`.

| (default) | `legend` |
| --- | --- |
| ![false](images/MRChart-legend-false.png) | ![true](images/MRChart-legend-true.png) |

### Legend location

Put the legend in the upper right corner, or beside the plot area when bars fill it (automatic); in a corner or at the middle of a side of the plot area, where it covers the fewest patches (best), or beside the plot area (outsideRight). Shown on `basePenguinMasses`.

| `legendLocation: #automatic` | `legendLocation: #upperRight` | `legendLocation: #upperLeft` | `legendLocation: #lowerLeft` | `legendLocation: #lowerRight` | `legendLocation: #centerRight` | `legendLocation: #centerLeft` | `legendLocation: #lowerCenter` | `legendLocation: #upperCenter` | `legendLocation: #center` | `legendLocation: #best` | `legendLocation: #outsideRight` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ![automatic](images/MRChart-legendLocation-automatic.png) | ![upperRight](images/MRChart-legendLocation-upperRight.png) | ![upperLeft](images/MRChart-legendLocation-upperLeft.png) | ![lowerLeft](images/MRChart-legendLocation-lowerLeft.png) | ![lowerRight](images/MRChart-legendLocation-lowerRight.png) | ![centerRight](images/MRChart-legendLocation-centerRight.png) | ![centerLeft](images/MRChart-legendLocation-centerLeft.png) | ![lowerCenter](images/MRChart-legendLocation-lowerCenter.png) | ![upperCenter](images/MRChart-legendLocation-upperCenter.png) | ![center](images/MRChart-legendLocation-center.png) | ![best](images/MRChart-legendLocation-best.png) | ![outsideRight](images/MRChart-legendLocation-outsideRight.png) |

### Grid

Show or hide lines across the plot area at each tick. Shown on `basePenguinMasses`.

| `grid: false` | `grid: true` |
| --- | --- |
| ![false](images/MRChart-grid-false.png) | ![true](images/MRChart-grid-true.png) |

### X scale

Set #linear or #log. Shown on `basePenguinMasses`.

| `xScale: #linear` | `xScale: #log` |
| --- | --- |
| ![linear](images/MRChart-xScale-linear.png) | ![log](images/MRChart-xScale-log.png) |

### Y scale

Set #linear or #log. Shown on `basePenguinMasses`.

| `yScale: #linear` | `yScale: #log` |
| --- | --- |
| ![linear](images/MRChart-yScale-linear.png) | ![log](images/MRChart-yScale-log.png) |

### X ticks

Show or hide the ticks of the x axis, mark and label. Shown on `basePenguinMasses`.

| `hideXTicks` | `showXTicks` |
| --- | --- |
| ![false](images/MRChart-xTicksShown-false.png) | ![true](images/MRChart-xTicksShown-true.png) |

### Y ticks

Show or hide the ticks of the y axis, mark and label. Shown on `basePenguinMasses`.

| `hideYTicks` | `showYTicks` |
| --- | --- |
| ![false](images/MRChart-yTicksShown-false.png) | ![true](images/MRChart-yTicksShown-true.png) |

### X tick label angle

Turn the labels of the x ticks counterclockwise, in degrees, so that long ones do not overlap. Shown on `basePenguinMasses`.

| `xTickLabelAngle: 0` | `xTickLabelAngle: 45` | `xTickLabelAngle: 90` |
| --- | --- | --- |
| ![0](images/MRChart-xTickLabelAngle-0.png) | ![45](images/MRChart-xTickLabelAngle-45.png) | ![90](images/MRChart-xTickLabelAngle-90.png) |

### Font family

Write all the texts of the chart in this font family. Shown on `basePenguinMasses`.

| `fontFamily: 'Source Sans Pro'` | `fontFamily: 'Inria Serif'` | `fontFamily: 'Source Code Pro'` |
| --- | --- | --- |
| ![SourceSansPro](images/MRChart-fontFamily-SourceSansPro.png) | ![InriaSerif](images/MRChart-fontFamily-InriaSerif.png) | ![SourceCodePro](images/MRChart-fontFamily-SourceCodePro.png) |

### Font scale

Write all the texts this many times as large as their default sizes. Shown on `basePenguinMasses`.

| `fontScale: 1.5` |
| --- |
| ![1.5](images/MRChart-fontScale-1.5.png) |

### Title font size

Write my title in aNumber points (14 by default). Shown on `basePenguinMasses`.

| `titleFontSize: 20` |
| --- |
| ![20](images/MRChart-titleFontSize-20.png) |

### Axis label font size

Write the titles of my axes in aNumber points (12 by default). Shown on `basePenguinMasses`.

| `axisLabelFontSize: 16` |
| --- |
| ![16](images/MRChart-axisLabelFontSize-16.png) |

### Tick label font size

Write the labels of my ticks in aNumber points (11 by default). Shown on `basePenguinMasses`.

| `tickLabelFontSize: 8` | `tickLabelFontSize: 14` |
| --- | --- |
| ![8](images/MRChart-tickLabelFontSize-8.png) | ![14](images/MRChart-tickLabelFontSize-14.png) |

### Legend font size

Write the labels of my legend in aNumber points (11 by default). Shown on `basePenguinMasses`.

| `legendFontSize: 14` |
| --- |
| ![14](images/MRChart-legendFontSize-14.png) |

### Tick label color

Write the labels of my ticks in aColor. Shown on `basePenguinMasses`.

| `tickLabelColor: Color gray` |
| --- |
| ![gray](images/MRChart-tickLabelColor-gray.png) |

### Y zero line

Draw a line at the value 0 of the y axis, above the plots: the base of bars going up and down. Shown on `basePenguinMasses`.

| `hideYZeroLine` | `showYZeroLine` |
| --- | --- |
| ![false](images/MRChart-yZeroLineShown-false.png) | ![true](images/MRChart-yZeroLineShown-true.png) |

### Background color

Fill the plot area with this color. Shown on `basePenguinMasses`.

| `backgroundColor: (Color r: 0.9198435972629521 g: 0.9198435972629521 b: 0.9501466275659824 alpha: 1.0)` |
| --- |
| ![unnamed](images/MRChart-backgroundColor-unnamed.png) |

### Grid color

Draw the grid lines in this color instead of their grey. Shown on `basePenguinMasses`.

| `gridColor: Color white` |
| --- |
| ![white](images/MRChart-gridColor-white.png) |

### Frame

Draw a black edge around the plot area, or none. Shown on `basePenguinMasses`.

| `showFrame` | `hideFrame` |
| --- | --- |
| ![shown](images/MRChart-frame-shown.png) | ![hidden](images/MRChart-frame-hidden.png) |

## API

### defaults (class side)

- `defaultFontFamily`: Answer the family of the texts of a new chart, the default of Bloc.

### studio (class side)

- `editsMainPlot`: Answer true: the Studio edits my first plotter beside my own settings.

### accessing

- `axisLabelFontSize`
- `backgroundColor`
- `colorBars`
- `computedLimitsOn: anAxis`: Answer the limits of anAxis (#x or #y) as I compute them when I rebuild: given, automatic, or shared with another chart.
- `dataTransform`: Answer the transform from data coordinates to the pixels of my plot area.
- `fontFamily`
- `gridColor`: Answer the color of my grid lines, or nil while they keep their own grey.
- `legendElement`: Answer the element showing my legend, in my plot area or beside it.
- `legendFontSize`
- `legendLocation`: Answer the Symbol naming where my legend is shown (see legendLocation:).
- `palette`
- `palette: anEnumeratedPalette`: Take the colors of my plotters from anEnumeratedPalette: the plotters I already show are recolored, in the order they were added.
- `patches`: Answer the patches drawn by all my plotters.
- `plotArea`
- `plotBounds`: Answer the bounds of my plot area, as computed by my layout.
- `plotBounds: aRectangle`: Set the data rectangle that my plot area shows, and size my transform to it.
- `plotters`
- `removeAllPlotters`: Remove all my plotters, and give the next ones the first colors of my palette again.
- `sharingCharts`: Answer the charts taking limits from mine, rebuilt after me.
- `showsFrame`
- `tickLabelColor`
- `tickLabelFontSize`
- `ticks`
- `title`: Answer the text of my title.
- `titleElement`
- `titleFontSize`
- `xLabel`: Answer the title of my x axis.
- `xLabelElement`
- `xLimits`: Answer the data values shown at the left and right of my plot area.
- `xLimits: aCollectionOfNumbers`: Set the left and right data values, instead of computing them from the data.
- `xScale`
- `xScale: aSymbol`: Set #linear or #log.
- `xTickCount`
- `xTickCount: anInteger`: Set the largest number of intervals between x ticks.
- `xTickFormatter: aBlock`: Set a block answering the label of an x tick from its value.
- `xTickLabelAngle`
- `xTickLabels: aCollectionOfStrings`: Label the x axis with aCollectionOfStrings spread from its left limit to its right one.
- `xTicks: aCollectionOfNumbers`: Put the ticks of the x axis at aCollectionOfNumbers instead of choosing them.
- `xTicks: aCollectionOfNumbers labels: aCollectionOfStrings`: Put the ticks of the x axis at aCollectionOfNumbers, each labeled by the string at the same index.
- `yLabel`: Answer the title of my y axis.
- `yLabelElement`
- `yLimits`: Answer the interval of y values that my plot area shows.
- `yLimits: aCollectionOfNumbers`: Set the bottom and top data values, instead of computing them from the data.
- `yScale`
- `yScale: aSymbol`: Set #linear or #log.
- `yTickCount`
- `yTickCount: anInteger`: Set the largest number of intervals between y ticks.
- `yTickFormatter: aBlock`: Set a block answering the label of a y tick from its value.
- `yTickLabels: aCollectionOfStrings`: Label the y axis with aCollectionOfStrings spread from its bottom limit to its top one.
- `yTicks: aCollectionOfNumbers`: Put the ticks of the y axis at aCollectionOfNumbers instead of choosing them.
- `yTicks: aCollectionOfNumbers labels: aCollectionOfStrings`: Put the ticks of the y axis at aCollectionOfNumbers, each labeled by the string at the same index.

### accessing - layout

- `hasFixedMargins`: Answer whether my margins are given (see margins:) rather than computed.

### building

- `rebuild`: Recompute my scales and limits from my plotters, then show their patches and annotations, my legend, my ticks, my grid, my zero lines and my color bars; then rebuild the charts sharing my limits.

### configuring

- `automaticMargins`: Leave around my plot area the room my tick labels, titles and color bars take, the default.
- `axisLabelFontSize: aNumber`: Write the titles of my axes in aNumber points (12 by default).
- `fontFamily: aString`: Write all my texts (title, axis titles, tick labels, legend) in the font family named aString, as 'Inria Serif'.
- `fontScale: aNumber`: Write all my texts aNumber times as large as their default sizes (seaborn's font_scale): 1.5 for a slide.
- `legendFontSize: aNumber`: Write the labels of my legend in aNumber points (11 by default).
- `legendLocation: aSymbol`: Show my legend: in the upper right corner of my plot area, or beside it when a plotter fills it, #automatic (the default); in a corner of my plot area, #upperRight, #upperLeft, #lowerLeft or #lowerRight; in the middle of a side, #centerRight, #centerLeft, #upperCenter or #lowerCenter; at its #center; where it covers the fewest patches, #best (matplotlib's); or out of my plot area on its right, #outsideRight, my plot area making room for it.
- `margins: anInsets`: Keep my plot area anInsets (in pixels) away from my sides, whatever room my tick labels and titles take: charts placed side by side then line their plot areas up, as the marginal charts of `MRJointPlot`.
- `shareLimitsAmong: someCharts`: Give my x and y axes limits covering the data of all of someCharts (me among them), and rebuild: the facets of a grid show the same ranges. Each of someCharts is sent this message once all are built.
- `shareX: anAxis of: aChart`: Take my x limits from the axis anAxis (#x or #y) of aChart, and rebuild when it does.
- `shareXOf: aChart`: Take my x limits from the x axis of aChart, and rebuild when it does: the two charts show the same x values at the same places when their plot areas are as wide.
- `shareY: anAxis of: aChart`: Take my y limits from the axis anAxis (#x or #y) of aChart, and rebuild when it does.
- `shareYOf: aChart`: Take my y limits from the y axis of aChart, and rebuild when it does.
- `tickLabelFontSize: aNumber`: Write the labels of my ticks in aNumber points (11 by default).
- `title: aString`: Set the title shown above my plot area; a line break gives a title on several lines.
- `titleFontSize: aNumber`: Write my title in aNumber points (14 by default).
- `xLabel: aString`: Set the title of my x axis, shown centered below my tick labels.
- `yLabel: aString`: Set the title of my y axis, shown turned a quarter left of my tick labels.

### layout

- `axisLabelMargin`: Answer the space between an axis title and the edge of my bounds.
- `colorBarsWidth`: Answer the width my color bars take on my right side, with the space before each one. They must be measured.
- `computePlotBoundsIn: anExtent`: Compute the bounds of my plot area in anExtent: my fixed margins, or room for the tick labels and the axis titles on the left and at the bottom, for my title at the top and for my color bars on the right; and room for my legend on the right when it stands outside. My tick labels, titles, color bars and legend must be measured. A plotter asking for an aspect ratio narrows the bounds to it.
- `layoutAxisLabelsContext: aBlElementBoundsUpdater`: Place my x title centered below my plot area at my bottom edge, and my turned y title centered beside it at my left edge.
- `layoutColorBarsContext: aBlElementBoundsUpdater`: Place my color bars along my right side, or just right of my plot area when a plotter narrows it to an aspect ratio.
- `measureColorBars`: Give my color bars the height of my plot area.
- `roomForAxisLabel: aText`: Answer the room an axis title takes beside my tick labels: its height (the y title is turned) and a margin, or nothing when it is empty.
- `titleBottom`: Answer the y below my title, above my plot area.

### options

- `backgroundColor: aColor`: Fill my plot area, behind the grid and the patches, with aColor (white by default).
- `defaultGridColor`: Draw my grid lines in their own grey, the default.
- `gridColor: aColor`: Draw my grid lines in aColor instead of their grey. White grid lines on a light background color give the look of seaborn's darkgrid style.
- `hideFrame`: Draw no edge around my plot area: its background color alone shows where it is.
- `hideTicks`: Hide the ticks and tick labels of both axes.
- `hideXTicks`: Hide the ticks and tick labels of the x axis.
- `hideXZeroLine`: Do not draw the vertical line at x = 0.
- `hideYTicks`: Hide the ticks and tick labels of the y axis.
- `hideYZeroLine`: Do not draw the horizontal line at y = 0.
- `showFrame`: Draw a black edge around my plot area, the default.
- `showTicks`: Show the ticks and tick labels of both axes, as by default.
- `showXTicks`: Show the ticks and tick labels of the x axis, as by default.
- `showXZeroLine`: Draw a vertical line at the value 0 of the x axis, above the patches, when 0 is within my x limits.
- `showYTicks`: Show the ticks and tick labels of the y axis, as by default.
- `showYZeroLine`: Draw a horizontal line at the value 0 of the y axis, above the patches, when 0 is within my y limits: the base of bars going up and down.
- `tickLabelColor: aColor`: Write the labels of my ticks in aColor.
- `xTickLabelAngle: aNumber`: Turn the labels of my x ticks aNumber degrees counterclockwise, from 0 to 90, each ending at its tick: long labels then do not overlap.

### plotting

- `addColorBarFor: aPlotter`: Add beside my plot area a color bar telling which numbers aPlotter (a heatmap, a hexbin or a scatter plot of numbers) shows by which colors, and answer it, to be configured with label:, tickCount:, ... (see `MRColorBar`).
- `addPlotter: aPlotter`: Show aPlotter, giving it the next colors of my palette. Answer aPlotter.
- `barXValues: aCollectionOrValue heightValues: aCollectionOrNumber`: Add vertical bars at the positions aCollectionOrValue (numbers or category names), aCollectionOrNumber high, and answer them, to be configured with width:, bottom:, align:, color:, tickLabel:, ... (see `MRBarPlot`).
- `barhYValues: aCollectionOrValue widthValues: aCollectionOrNumber`: Add horizontal bars at the positions aCollectionOrValue on the y axis, aCollectionOrNumber long, and answer them, the horizontal counterpart of `barXValues:heightValues:`. They keep the vocabulary of `barXValues:heightValues:`: their thickness is width:, their start is bottom:.
- `grid: aBoolean`: Show or hide lines across the plot area at each tick.
- `legend`: Show a legend with the label of each dataset that has one.
- `nextColors: anInteger`: Answer the next anInteger colors of my palette.
- `plotterChanged: aPlotter`: Redraw myself: aPlotter, one of mine, has changed its data or options.

### showing

- `show: aString`: Show me alone in a figure, in a window titled aString. Answer the space.

### testing

- `isChart`: Answer true: I am a chart, unlike the plotters I hold.
- `showsXTicks`: Answer whether I show the ticks of my x axis (see showXTicks and hideXTicks).
- `showsYTicks`: Answer whether I show the ticks of my y axis (see showYTicks and hideYTicks).
