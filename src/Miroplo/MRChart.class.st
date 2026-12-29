"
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
"
Class {
	#name : 'MRChart',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection + TMRDescribed',
	#classTraits : 'TMRLiveInspection classTrait + TMRDescribed classTrait',
	#instVars : [
		'transform',
		'plotArea',
		'titleElement',
		'ticks',
		'showLegend',
		'xLimits',
		'yLimits',
		'xScale',
		'yScale',
		'xTickCount',
		'yTickCount',
		'colorIndex',
		'plotBounds',
		'xTickFormatter',
		'yTickFormatter',
		'showGrid',
		'xTicks',
		'yTicks',
		'palette',
		'colorBars',
		'plotters',
		'xTicksVisible',
		'yTicksVisible',
		'xZeroLineVisible',
		'yZeroLineVisible',
		'xLabelElement',
		'yLabelElement',
		'xTickLabelAngle',
		'legendLocation',
		'tickLabelFontSize',
		'tickLabelColor',
		'backgroundColor',
		'gridColor',
		'showsFrame',
		'fixedMargins',
		'hasFixedMargins',
		'sharingCharts',
		'outsideLegend',
		'fontFamily',
		'titleFontSize',
		'axisLabelFontSize',
		'legendFontSize'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'base examples' }
MRChart class >> basePenguinMasses [
	"A chart of the penguins of each species below and above their average body mass."

	<baseExample>
	| chart |
	chart := MRChart new.
	chart addPlotter: MRBarPlot basePenguinMasses.
	^ chart
]

{ #category : 'defaults' }
MRChart class >> defaultFontFamily [
	"Answer the family of the texts of a new chart, the default of Bloc."

	^ 'Source Sans Pro'
]

{ #category : 'studio' }
MRChart class >> editsMainPlot [
	"Answer true: the Studio edits my first plotter beside my own settings."

	^ true
]

{ #category : 'examples' }
MRChart class >> exampleFonts [
	"Show a chart in the default fonts, and the same one in a serif family, larger, with a larger title."

	<example>
	^ self figureOfFonts show: 'Fonts'
]

{ #category : 'examples' }
MRChart class >> exampleLegendLocations [
	"Show the legend of Marimekko bars, which fill their plot area, beside it (automatic) and over them in the middle of the right side; and the legend of a scatter plot where it covers the fewest points (best)."

	<example>
	^ self figureOfLegendLocations show: 'Legend locations'
]

{ #category : 'examples' }
MRChart class >> examplePlottersInOneChart [
	"Show two kinds of plotters in the same chart: a histogram and a scatter plot of its counts (see `MRChart class>>instancePlottersInOneChart`)."

	<example>
	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: self instancePlottersInOneChart.
	^ figure show: 'Plotters'
]

{ #category : 'private' }
MRChart class >> figureOfFonts [

	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 1200 @ 450.
	figure chartAtRow: 1 column: 1 put: (self new
		 addPlotter: MRBarPlot baseNormalizedPenguinMasses;
		 title: 'Penguins by body mass';
		 yLabel: 'share';
		 legend;
		 yourself).
	figure chartAtRow: 1 column: 2 put: (self instanceSerifSlide
		 titleFontSize: 26;
		 yourself).
	^ figure
]

{ #category : 'private' }
MRChart class >> figureOfLegendLocations [

	| figure |
	figure := MRFigure rows: 1 columns: 3.
	figure extent: 1500 @ 450.
	#( #automatic #centerRight ) doWithIndex: [ :each :index |
		figure chartAtRow: 1 column: index put: (self new
			 addPlotter: MRBarPlot baseMarimekkoMarkets;
			 legend;
			 legendLocation: each;
			 title: each;
			 yourself) ].
	figure chartAtRow: 1 column: 3 put: self instanceBestLegend.
	^ figure
]

{ #category : 'instances' }
MRChart class >> instanceBestLegend [
	"Answer a chart showing points along a curve and a line, its legend where it covers the fewest of them."

	<sampleInstance>
	^ self new
		  addPlotter: ((MRScatterPlot xValues: (1 to: 50) asArray yValues: ((1 to: 50) collect: [ :each | each sqrt ]))
			   label: 'square root';
			   yourself);
		  addPlotter: ((MRLinePlot xValues: #( 1 50 ) yValues: #( 1 7 ))
			   label: 'line';
			   yourself);
		  legend;
		  legendLocation: #best;
		  title: #best;
		  yourself
]

{ #category : 'instances' }
MRChart class >> instanceGroupedBars [
	"Answer a chart of three series of bars side by side (see `MRBarPlot`), the ticks labeled with the penguin species."

	<sampleInstance>
	| chart |
	chart := self new.
	chart
		addPlotter: MRBarPlot instancePenguinAttributes;
		title: 'Penguin attributes by species';
		yLimits: #( 0 250 );
		legend.
	^ chart
]

{ #category : 'instances' }
MRChart class >> instanceHistogram [
	"Answer a chart showing a histogram, with a title."

	<sampleInstance>
	^ (self new
		   extent: 400 @ 300;
		   yourself)
		  addPlotter: MRHistogramPlot instanceNormalSamples;
		  title: 'normal samples';
		  yourself
]

{ #category : 'instances' }
MRChart class >> instanceLinePlotType [
	"Answer the chart of the plot type of `MRLinePlot`: markers only, a line, and a line with markers, with fixed limits and ticks."

	<sampleInstance>
	| chart |
	chart := self new.
	chart
		addPlotter: MRLinePlot instancePlotTypeMarkers;
		addPlotter: MRLinePlot instancePlotTypeLine;
		addPlotter: MRLinePlot instancePlotTypeLineMarkers.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	^ chart
]

{ #category : 'instances' }
MRChart class >> instanceLineStyles [
	"Answer a chart of three curves told apart by their line style and markers (see `MRLinePlot`) in the colors of the palette set1, with a legend."

	<sampleInstance>
	| chart |
	chart := self new.
	chart palette: MRQualitativePalette set1.
	chart
		addPlotter: MRLinePlot instanceLinearDashed;
		addPlotter: MRLinePlot instanceQuadraticSquares;
		addPlotter: MRLinePlot instanceCubicTriangles.
	chart
		title: 'Line styles and markers';
		legend.
	^ chart
]

{ #category : 'instances' }
MRChart class >> instancePlottersInOneChart [
	"Answer a chart holding two kinds of plotters: a histogram of normal samples and, above it, a scatter plot of its counts. Each takes the next color of the palette and the chart scales to cover both."

	<sampleInstance>
	| random chart histogram edges |
	random := Random seed: 19680801.
	chart := self new.
	histogram := chart addPlotter: ((MRHistogramPlot xValues: ((1 to: 500) collect: [ :each | random nextNormal ]))
		              binNumber: 15;
		              yourself).
	edges := histogram binEdges.
	chart addPlotter:
		((MRScatterPlot xValues: ((1 to: 15) collect: [ :index | (edges at: index) + (edges at: index + 1) / 2 ]) yValues: histogram counts)
			 marker: MRMarker diamond;
			 markerSize: 7;
			 label: 'counts';
			 yourself).
	^ chart
		  title: 'MRHistogramPlot and MRScatterPlot';
		  legend;
		  grid: true;
		  yourself
]

{ #category : 'instances' }
MRChart class >> instanceSerifSlide [
	"Answer the penguin bars written in Inria Serif, every text half as large again as by default, for a slide."

	<sampleInstance>
	^ self new
		  addPlotter: MRBarPlot baseNormalizedPenguinMasses;
		  title: 'Penguins by body mass';
		  yLabel: 'share';
		  legend;
		  fontFamily: 'Inria Serif';
		  fontScale: 1.5;
		  yourself
]

{ #category : 'instances' }
MRChart class >> instanceStackedBars [
	"Answer a chart of two series of bars, the second standing on the first (see `MRBarPlot`)."

	<sampleInstance>
	| chart |
	chart := self new.
	chart
		addPlotter: MRBarPlot instancePenguinMasses;
		title: 'Number of penguins with above average body mass';
		legend.
	^ chart
]

{ #category : 'description' }
MRChart class >> parametersOn: aBuilder [

	(aBuilder string: #title:) showing: #( 'Penguins' ).
	(aBuilder string: #xLabel:)
		default: '';
		showing: #( 'Species' );
		help: 'Write a title under the x axis.'.
	(aBuilder string: #yLabel:)
		default: '';
		showing: #( 'Body mass (g)' );
		help: 'Write a title along the y axis, turned to read upwards.'.
	(aBuilder boolean: #legend)
		option: true send: #legend;
		default: false;
		help: 'Show a legend with the label of each dataset that has one.'.
	(aBuilder choice: #legendLocation:)
		choices: MRLegendLocation names;
		default: #automatic;
		help: 'Put the legend in the upper right corner, or beside the plot area when bars fill it (automatic); in a corner or at the middle of a side of the plot area, where it covers the fewest patches (best), or beside the plot area (outsideRight).'.
	(aBuilder boolean: #grid:) default: false.
	(aBuilder choice: #xScale:)
		choices: #( #linear #log );
		default: #linear.
	(aBuilder choice: #yScale:)
		choices: #( #linear #log );
		default: #linear.
	(aBuilder boolean: #xTicksShown)
		label: 'X ticks';
		option: true send: #showXTicks;
		option: false send: #hideXTicks;
		default: true;
		help: 'Show or hide the ticks of the x axis, mark and label.'.
	(aBuilder boolean: #yTicksShown)
		label: 'Y ticks';
		option: true send: #showYTicks;
		option: false send: #hideYTicks;
		default: true;
		help: 'Show or hide the ticks of the y axis, mark and label.'.
	(aBuilder number: #xTickLabelAngle:)
		default: 0;
		minimum: 0;
		maximum: 90;
		step: 15;
		showing: #( 0 45 90 );
		help: 'Turn the labels of the x ticks counterclockwise, in degrees, so that long ones do not overlap.'.
	(aBuilder choice: #fontFamily:)
		choices: #( 'Source Sans Pro' 'Inria Serif' 'Source Code Pro' );
		default: 'Source Sans Pro';
		help: 'Write all the texts of the chart in this font family.'.
	(aBuilder number: #fontScale:)
		default: 1;
		minimum: 0.5;
		maximum: 3;
		step: 0.25;
		showing: #( 1.5 );
		help: 'Write all the texts this many times as large as their default sizes.'.
	(aBuilder number: #titleFontSize:)
		default: 14;
		minimum: 1;
		step: 1;
		showing: #( 20 ).
	(aBuilder number: #axisLabelFontSize:)
		default: 12;
		minimum: 1;
		step: 1;
		showing: #( 16 ).
	(aBuilder number: #tickLabelFontSize:)
		default: 11;
		minimum: 1;
		step: 1;
		showing: #( 8 14 ).
	(aBuilder number: #legendFontSize:)
		default: 11;
		minimum: 1;
		step: 1;
		showing: #( 14 ).
	(aBuilder color: #tickLabelColor:)
		default: Color black;
		showing: { Color gray }.
	(aBuilder boolean: #yZeroLineShown)
		label: 'Y zero line';
		option: true send: #showYZeroLine;
		option: false send: #hideYZeroLine;
		default: false;
		help: 'Draw a line at the value 0 of the y axis, above the plots: the base of bars going up and down.'.
	(aBuilder color: #backgroundColor:)
		default: Color white;
		showing: { (Color r: 0.92 g: 0.92 b: 0.95) };
		help: 'Fill the plot area with this color.'.
	(aBuilder color: #gridColor:)
		showing: { Color white };
		help: 'Draw the grid lines in this color instead of their grey.'.
	(aBuilder choice: #frame)
		option: #shown send: #showFrame;
		option: #hidden send: #hideFrame;
		default: #shown;
		help: 'Draw a black edge around the plot area, or none.'.
]

{ #category : 'plotting' }
MRChart >> addColorBarFor: aPlotter [
	"Add beside my plot area a color bar telling which numbers aPlotter (a heatmap, a hexbin or a scatter plot of numbers) shows by which colors, and answer it, to be configured with label:, tickCount:, ... (see `MRColorBar`)."

	| bar |
	bar := MRColorBar on: aPlotter.
	colorBars add: bar.
	self addChild: bar.
	^ bar
]

{ #category : 'plotting' }
MRChart >> addPlotter: aPlotter [
	"Show aPlotter, giving it the next colors of my palette. Answer aPlotter."

	plotters add: aPlotter.
	aPlotter chart: self.
	self giveColorsTo: aPlotter.
	^ aPlotter
]

{ #category : 'private' }
MRChart >> addSharingChart: aChart [

	(sharingCharts includes: aChart) ifFalse: [ sharingCharts add: aChart ]
]

{ #category : 'private - building' }
MRChart >> autoScale: anAxis [
	"Answer the limits of anAxis (#x or #y) covering all patches, with a margin on each side."

	| values |
	values := self dataValuesOn: anAxis.
	(self scaleOf: anAxis) = #log ifTrue: [ ^ self logLimitsOf: (values select: [ :each | each > 0 ]) ].
	values ifEmpty: [ ^ #( 0 1 ) ].
	values min = values max ifTrue: [
		^ {
			  (values min - 0.5).
			  (values max + 0.5) } ].
	^ self limitsFrom: values min to: values max on: anAxis
]

{ #category : 'private - building' }
MRChart >> automaticLimitsOn: anAxis [
	"Answer the limits covering my plotters, turned around when one of them asks for it."

	| limits |
	limits := self autoScale: anAxis.
	^ (plotters anySatisfy: [ :each | each invertedAxes includes: anAxis ])
		  ifTrue: [ limits reversed ]
		  ifFalse: [ limits ]
]

{ #category : 'configuring' }
MRChart >> automaticMargins [
	"Leave around my plot area the room my tick labels, titles and color bars take, the default."

	hasFixedMargins := false.
	self requestLayout
]

{ #category : 'private - ticks' }
MRChart >> automaticTickLocationsOn: anAxis [
	"Answer tick locations chosen for my current limits and scale on anAxis."

	| limits |
	limits := self limitsOn: anAxis.
	^ (self scaleOf: anAxis) = #log
		  ifTrue: [ MRTickLocator logTicksFrom: limits min to: limits max ]
		  ifFalse: [ MRTickLocator linearTicksFrom: limits min to: limits max count: (self tickCountOn: anAxis) ]
]

{ #category : 'accessing' }
MRChart >> axisLabelFontSize [

	^ axisLabelFontSize
]

{ #category : 'configuring' }
MRChart >> axisLabelFontSize: aNumber [
	"Write the titles of my axes in aNumber points (12 by default)."

	axisLabelFontSize := self checkFontSize: aNumber.
	self updateFonts
]

{ #category : 'layout' }
MRChart >> axisLabelMargin [
	"Answer the space between an axis title and the edge of my bounds."

	^ 4
]

{ #category : 'accessing' }
MRChart >> backgroundColor [

	^ backgroundColor
]

{ #category : 'options' }
MRChart >> backgroundColor: aColor [
	"Fill my plot area, behind the grid and the patches, with aColor (white by default)."

	backgroundColor := aColor.
	self rebuild
]

{ #category : 'plotting' }
MRChart >> barXValues: aCollectionOrValue heightValues: aCollectionOrNumber [
	"Add vertical bars at the positions aCollectionOrValue (numbers or category names), aCollectionOrNumber high, and answer them, to be configured with width:, bottom:, align:, color:, tickLabel:, ... (see `MRBarPlot`)."

	^ self addPlotter: (MRBarPlot barXValues: aCollectionOrValue heightValues: aCollectionOrNumber)
]

{ #category : 'plotting' }
MRChart >> barhYValues: aCollectionOrValue widthValues: aCollectionOrNumber [
	"Add horizontal bars at the positions aCollectionOrValue on the y axis, aCollectionOrNumber long, and answer them, the horizontal counterpart of `barXValues:heightValues:`. They keep the vocabulary of `barXValues:heightValues:`: their thickness is width:, their start is bottom:."

	^ self addPlotter: (MRBarPlot barhYValues: aCollectionOrValue widthValues: aCollectionOrNumber)
]

{ #category : 'private' }
MRChart >> checkFontSize: aNumber [
	"Answer aNumber when it is a font size, a positive number."

	aNumber > 0 ifFalse: [ self error: 'A font size is a positive number' ].
	^ aNumber
]

{ #category : 'accessing' }
MRChart >> colorBars [

	^ colorBars
]

{ #category : 'layout' }
MRChart >> colorBarsWidth [
	"Answer the width my color bars take on my right side, with the space before each one. They must be measured."

	colorBars ifEmpty: [ ^ 0 ].
	^ colorBars inject: 4 into: [ :sum :each | sum + 12 + each measuredExtent x ]
]

{ #category : 'layout' }
MRChart >> computePlotBoundsIn: anExtent [
	"Compute the bounds of my plot area in anExtent: my fixed margins, or room for the tick labels and the axis titles on the left and at the bottom, for my title at the top and for my color bars on the right; and room for my legend on the right when it stands outside. My tick labels, titles, color bars and legend must be measured. A plotter asking for an aspect ratio narrows the bounds to it."

	| leftTicks bottomTicks left bottom top right |
	hasFixedMargins
		ifTrue: [
			left := fixedMargins left.
			bottom := fixedMargins bottom.
			top := fixedMargins top.
			right := fixedMargins right ]
		ifFalse: [
			leftTicks := ticks select: [ :each | each axis = #y ].
			bottomTicks := ticks select: [ :each | each axis = #x ].
			left := (leftTicks inject: 0 into: [ :max :each | max max: each labelExtent x ]) + 10 + (self roomForAxisLabel: yLabelElement).
			bottom := (bottomTicks inject: 0 into: [ :max :each | max max: each labelExtent y ]) + 10
			          + (self roomForAxisLabel: xLabelElement).
			top := self title isEmpty
				       ifTrue: [ 10 ]
				       ifFalse: [ titleElement measuredExtent y + 10 ].
			right := bottomTicks ifEmpty: [ 12 ] ifNotEmpty: [ bottomTicks last labelExtent x / 2 + 4 max: 12 ].
			right := right max: self colorBarsWidth ].
	right := right + self legendWidthOutside.
	self plotBounds: (self
		 constrained: (left @ top corner: (anExtent x - right max: left + 1) @ (anExtent y - bottom max: top + 1))
		 toAspectRatio: (plotters detect: [ :each | each aspectRatio isNotNil ] ifFound: [ :each | each aspectRatio ] ifNone: [ nil ]))
]

{ #category : 'accessing' }
MRChart >> computedLimitsOn: anAxis [
	"Answer the limits of anAxis (#x or #y) as I compute them when I rebuild: given, automatic, or shared with another chart."

	^ anAxis = #x
		ifTrue: [ xLimits limitsOn: #x of: self ]
		ifFalse: [ yLimits limitsOn: #y of: self ]
]

{ #category : 'private - layout' }
MRChart >> constrained: aRectangle toAspectRatio: aRatioOrNil [
	"Answer aRectangle narrowed in width or in height to aRatioOrNil (width / height), keeping its top left corner; aRectangle when there is no ratio."

	| width height |
	aRatioOrNil ifNil: [ ^ aRectangle ].
	width := aRectangle width min: aRectangle height * aRatioOrNil.
	height := width / aRatioOrNil.
	^ aRectangle origin extent: width @ height
]

{ #category : 'accessing' }
MRChart >> dataTransform [
	"Answer the transform from data coordinates to the pixels of my plot area."

	^ transform
]

{ #category : 'private - building' }
MRChart >> dataValuesOn: anAxis [
	"Answer the lowest and highest coordinates on anAxis of every patch, and the values my plotters require."

	^ (self patches flatCollect: [ :each | each dataValuesOn: anAxis ])
	  , (plotters flatCollect: [ :each | each requiredValuesOn: anAxis ])
]

{ #category : 'options' }
MRChart >> defaultGridColor [
	"Draw my grid lines in their own grey, the default."

	gridColor := nil.
	self rebuild
]

{ #category : 'private - building' }
MRChart >> defaultLabelsFor: aCollectionOfLocations on: anAxis [

	^ (self scaleOf: anAxis) = #log
		  ifTrue: [ MRTickLocator logLabelsFor: aCollectionOfLocations ]
		  ifFalse: [ MRTickLocator labelsFor: aCollectionOfLocations ]
]

{ #category : 'private - ticks' }
MRChart >> defaultTickFormatter [
	"Answer a block keeping the labels the ticks have without a formatter."

	^ [ :locations :labels | labels ]
]

{ #category : 'accessing' }
MRChart >> fontFamily [

	^ fontFamily
]

{ #category : 'configuring' }
MRChart >> fontFamily: aString [
	"Write all my texts (title, axis titles, tick labels, legend) in the font family named aString, as 'Inria Serif'."

	fontFamily := aString.
	self updateFonts.
	self rebuild
]

{ #category : 'configuring' }
MRChart >> fontScale: aNumber [
	"Write all my texts aNumber times as large as their default sizes (seaborn's font_scale): 1.5 for a slide."

	aNumber > 0 ifFalse: [ self error: 'A font scale is a positive number' ].
	titleFontSize := 14 * aNumber.
	axisLabelFontSize := 12 * aNumber.
	tickLabelFontSize := 11 * aNumber.
	legendFontSize := 11 * aNumber.
	self updateFonts.
	self rebuild
]

{ #category : 'private - building' }
MRChart >> giveColorsTo: aPlotter [

	aPlotter defaultColors: (self nextColors: aPlotter colorCount)
]

{ #category : 'plotting' }
MRChart >> grid: aBoolean [
	"Show or hide lines across the plot area at each tick."

	showGrid := aBoolean.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> gridColor [
	"Answer the color of my grid lines, or nil while they keep their own grey."

	^ gridColor
]

{ #category : 'options' }
MRChart >> gridColor: aColor [
	"Draw my grid lines in aColor instead of their grey. White grid lines on a light background color give the look of seaborn's darkgrid style."

	gridColor := aColor.
	self rebuild
]

{ #category : 'accessing - layout' }
MRChart >> hasFixedMargins [
	"Answer whether my margins are given (see margins:) rather than computed."

	^ hasFixedMargins
]

{ #category : 'options' }
MRChart >> hideFrame [
	"Draw no edge around my plot area: its background color alone shows where it is."

	showsFrame := false.
	self rebuild
]

{ #category : 'options' }
MRChart >> hideTicks [
	"Hide the ticks and tick labels of both axes."

	xTicksVisible := false.
	yTicksVisible := false.
	self rebuild
]

{ #category : 'options' }
MRChart >> hideXTicks [
	"Hide the ticks and tick labels of the x axis."

	xTicksVisible := false.
	self rebuild
]

{ #category : 'options' }
MRChart >> hideXZeroLine [
	"Do not draw the vertical line at x = 0."

	xZeroLineVisible := false.
	self rebuild
]

{ #category : 'options' }
MRChart >> hideYTicks [
	"Hide the ticks and tick labels of the y axis."

	yTicksVisible := false.
	self rebuild
]

{ #category : 'options' }
MRChart >> hideYZeroLine [
	"Do not draw the horizontal line at y = 0."

	yZeroLineVisible := false.
	self rebuild
]

{ #category : 'initialization' }
MRChart >> initialize [

	super initialize.
	self initializeSettings.
	transform := self newTransform.
	plotArea := MRPlotArea new
		            dataTransform: transform;
		            yourself.
	titleElement := MRText new.
	xLabelElement := MRText new.
	yLabelElement := MRText new.
	yLabelElement transformDo: [ :t | t rotateBy: -90 ].
	self
		layout: MRChartLayout new;
		background: Color white;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ];
		addChildren: {
			plotArea.
			titleElement.
			xLabelElement.
			yLabelElement }.
	self rebuild
]

{ #category : 'initialization' }
MRChart >> initializeAxisSettings [
	"Make both axes linear, with limits computed from the data and visible ticks chosen for them, horizontal black tick labels of 11 points, and no zero line; write my texts in Source Sans Pro, 14 points for my title, 12 for my axis titles, 11 for my legend."

	xScale := #linear.
	yScale := #linear.
	xTickCount := 6.
	yTickCount := 8.
	xLimits := MRAutomaticLimits new.
	yLimits := MRAutomaticLimits new.
	xTicks := MRAutomaticTicks new.
	yTicks := MRAutomaticTicks new.
	xTicksVisible := true.
	yTicksVisible := true.
	xTickLabelAngle := 0.
	tickLabelFontSize := 11.
	tickLabelColor := Color black.
	xZeroLineVisible := false.
	yZeroLineVisible := false.
	xTickFormatter := self defaultTickFormatter.
	yTickFormatter := self defaultTickFormatter.
	fontFamily := self class defaultFontFamily.
	titleFontSize := 14.
	axisLabelFontSize := 12.
	legendFontSize := 11
]

{ #category : 'initialization' }
MRChart >> initializeSettings [
	"Give my settings their default values, before my parts are created."

	plotters := OrderedCollection new.
	colorBars := OrderedCollection new.
	ticks := #(  ).
	showLegend := false.
	legendLocation := MRLegendLocation named: #automatic.
	showGrid := false.
	backgroundColor := Color white.
	showsFrame := true.
	self initializeAxisSettings.
	palette := MRPalette default.
	colorIndex := 0.
	plotBounds := 0 @ 0 corner: 1 @ 1.
	fixedMargins := BlInsets empty.
	hasFixedMargins := false.
	sharingCharts := OrderedCollection new
]

{ #category : 'testing' }
MRChart >> isChart [
	"Answer true: I am a chart, unlike the plotters I hold."

	^ true
]

{ #category : 'layout' }
MRChart >> layoutAxisLabelsContext: aBlElementBoundsUpdater [
	"Place my x title centered below my plot area at my bottom edge, and my turned y title centered beside it at my left edge."

	| extent center |
	extent := xLabelElement measuredExtent.
	xLabelElement
		applyLayoutIn: (plotBounds center x - (extent x / 2) @ (self measuredExtent y - self axisLabelMargin - extent y) extent: extent)
		context: aBlElementBoundsUpdater.
	extent := yLabelElement measuredExtent.
	center := self axisLabelMargin + (extent y / 2) @ plotBounds center y.
	yLabelElement applyLayoutIn: (center - (extent / 2) extent: extent) context: aBlElementBoundsUpdater
]

{ #category : 'layout' }
MRChart >> layoutColorBarsContext: aBlElementBoundsUpdater [
	"Place my color bars along my right side, or just right of my plot area when a plotter narrows it to an aspect ratio."

	| left |
	left := (plotters anySatisfy: [ :each | each aspectRatio isNotNil ])
		        ifTrue: [ plotBounds right ]
		        ifFalse: [ self measuredExtent x - self colorBarsWidth ].
	colorBars do: [ :each |
		left := left + 12.
		each applyLayoutIn: (left @ plotBounds top extent: each measuredExtent) context: aBlElementBoundsUpdater.
		left := left + each measuredExtent x ]
]

{ #category : 'private' }
MRChart >> layoutLegendContext: aBlElementBoundsUpdater [
	"Place my legend when it stands out of my plot area: just right of it, at its top. My plot area places it otherwise."

	outsideLegend ifNil: [ ^ self ].
	outsideLegend
		applyLayoutIn: (plotBounds right + 12 @ plotBounds top extent: outsideLegend measuredExtent)
		context: aBlElementBoundsUpdater
]

{ #category : 'plotting' }
MRChart >> legend [
	"Show a legend with the label of each dataset that has one."

	showLegend := true.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> legendElement [
	"Answer the element showing my legend, in my plot area or beside it."

	^ outsideLegend ifNil: [ plotArea legend ]
]

{ #category : 'accessing' }
MRChart >> legendFontSize [

	^ legendFontSize
]

{ #category : 'configuring' }
MRChart >> legendFontSize: aNumber [
	"Write the labels of my legend in aNumber points (11 by default)."

	legendFontSize := self checkFontSize: aNumber.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> legendLocation [
	"Answer the Symbol naming where my legend is shown (see legendLocation:)."

	^ legendLocation name
]

{ #category : 'configuring' }
MRChart >> legendLocation: aSymbol [
	"Show my legend: in the upper right corner of my plot area, or beside it when a plotter fills it, #automatic (the default); in a corner of my plot area, #upperRight, #upperLeft, #lowerLeft or #lowerRight; in the middle of a side, #centerRight, #centerLeft, #upperCenter or #lowerCenter; at its #center; where it covers the fewest patches, #best (matplotlib's); or out of my plot area on its right, #outsideRight, my plot area making room for it."

	legendLocation := MRLegendLocation named: aSymbol.
	self rebuild
]

{ #category : 'private' }
MRChart >> legendWidthOutside [
	"Answer the width my legend takes out of my plot area on my right, with the space before it: none unless it is shown there. It must be measured."

	outsideLegend ifNil: [ ^ 0 ].
	^ outsideLegend measuredExtent x + 18
]

{ #category : 'private - building' }
MRChart >> limits: aPairOfLimits include: aNumber [

	^ aNumber between: aPairOfLimits min and: aPairOfLimits max
]

{ #category : 'private - building' }
MRChart >> limitsFrom: aLow to: aHigh on: anAxis [
	"Answer aLow and aHigh widened by 5% of their distance, the margins stopping at the sticky values of the plotters (0 for the bars of a histogram)."

	| margin stickies |
	margin := aHigh - aLow * 0.05.
	stickies := plotters flatCollect: [ :each | each stickyValuesOn: anAxis ].
	^ {
		  ((stickies select: [ :each | each between: aLow - margin and: aLow ])
			   ifEmpty: [ aLow - margin ]
			   ifNotEmpty: [ :found | found max ]).
		  ((stickies select: [ :each | each between: aHigh and: aHigh + margin ])
			   ifEmpty: [ aHigh + margin ]
			   ifNotEmpty: [ :found | found min ]) }
]

{ #category : 'private - building' }
MRChart >> limitsOn: anAxis [

	^ anAxis = #x
		  ifTrue: [ transform xLimits ]
		  ifFalse: [ transform yLimits ]
]

{ #category : 'private - building' }
MRChart >> logLimitsOf: aCollectionOfPositiveValues [
	"Answer limits covering the values with a margin of 5% on each side, measured in decades."

	| low high margin |
	aCollectionOfPositiveValues ifEmpty: [ ^ #( 1 10 ) ].
	low := aCollectionOfPositiveValues min log: 10.
	high := aCollectionOfPositiveValues max log: 10.
	margin := high = low
		          ifTrue: [ 1 ]
		          ifFalse: [ high - low * 0.05 ].
	^ {
		  (10 raisedTo: low - margin).
		  (10 raisedTo: high + margin) }
]

{ #category : 'private - ticks' }
MRChart >> managedTicksOn: anAxis ifNone: aBlock [
	"Answer the ticks a plotter places on anAxis, as location -> label associations, or the value of aBlock when none does."

	plotters do: [ :each | (each managedTicksOn: anAxis) ifNotNil: [ :managed | ^ managed asArray ] ].
	^ aBlock value
]

{ #category : 'configuring' }
MRChart >> margins: anInsets [
	"Keep my plot area anInsets (in pixels) away from my sides, whatever room my tick labels and titles take: charts placed side by side then line their plot areas up, as the marginal charts of `MRJointPlot`."

	fixedMargins := anInsets.
	hasFixedMargins := true.
	self requestLayout
]

{ #category : 'layout' }
MRChart >> measureColorBars [
	"Give my color bars the height of my plot area."

	colorBars do: [ :each | each measure: (BlExtentMeasurementSpec exact: each measuredExtent x @ plotBounds height) ]
]

{ #category : 'private - building' }
MRChart >> newGridLineFor: aTick [

	^ MRGridLine axis: aTick axis location: aTick location
]

{ #category : 'private - building' }
MRChart >> newGridLines [
	"Answer a line for each of my ticks when my grid is shown."

	^ showGrid
		  ifTrue: [ ticks collect: [ :each | self newGridLineFor: each ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'private' }
MRChart >> newLegend [

	| entries |
	showLegend ifFalse: [ ^ nil ].
	entries := plotters flatCollect: [ :each | each legendEntries ].
	entries ifEmpty: [ ^ nil ].
	^ MRLegend new
		  font: fontFamily size: legendFontSize;
		  entries: entries;
		  location: legendLocation;
		  yourself
]

{ #category : 'private - building' }
MRChart >> newStyledGridLines [
	"Answer my grid lines, in my grid color when I have one."

	| lines |
	lines := self newGridLines.
	gridColor ifNotNil: [ lines do: [ :each | each color: gridColor ] ].
	^ lines
]

{ #category : 'private' }
MRChart >> newTickOn: anAxis location: aNumber text: aString [

	| tick |
	tick := MRTick axis: anAxis location: aNumber text: aString.
	tick labelFont: fontFamily size: tickLabelFontSize color: tickLabelColor.
	anAxis = #x ifTrue: [ tick labelAngle: xTickLabelAngle ].
	^ tick
]

{ #category : 'private - ticks' }
MRChart >> newTicksOn: anAxis [
	"Answer the visible ticks of anAxis, placed by its tick setting and labeled by its formatter."

	| isX pairs labels |
	isX := anAxis = #x.
	(isX ifTrue: [ xTicksVisible ] ifFalse: [ yTicksVisible ]) ifFalse: [ ^ #(  ) ].
	pairs := ((isX ifTrue: [ xTicks ] ifFalse: [ yTicks ]) ticksOn: anAxis of: self) asArray.
	labels := (isX ifTrue: [ xTickFormatter ] ifFalse: [ yTickFormatter ])
		          value: (pairs collect: [ :each | each key ])
		          value: (pairs collect: [ :each | each value ]).
	^ pairs with: labels asArray collect: [ :pair :text | self newTickOn: anAxis location: pair key text: text ]
]

{ #category : 'private - building' }
MRChart >> newTransform [

	^ MRDataTransform new
]

{ #category : 'private - building' }
MRChart >> newZeroLines [
	"Answer a line at 0 for each axis whose zero line is shown and whose limits include 0."

	| lines |
	lines := OrderedCollection new.
	(xZeroLineVisible and: [ self limits: transform xLimits include: 0 ]) ifTrue: [ lines add: (MRZeroLine axis: #x location: 0) ].
	(yZeroLineVisible and: [ self limits: transform yLimits include: 0 ]) ifTrue: [ lines add: (MRZeroLine axis: #y location: 0) ].
	^ lines
]

{ #category : 'plotting' }
MRChart >> nextColors: anInteger [
	"Answer the next anInteger colors of my palette."

	| colors |
	colors := (1 to: anInteger) collect: [ :index | palette colorAt: colorIndex + index ].
	colorIndex := colorIndex + anInteger.
	^ colors
]

{ #category : 'accessing' }
MRChart >> palette [

	^ palette
]

{ #category : 'accessing' }
MRChart >> palette: anEnumeratedPalette [
	"Take the colors of my plotters from anEnumeratedPalette: the plotters I already show are recolored, in the order they were added."

	palette := anEnumeratedPalette.
	colorIndex := 0.
	plotters do: [ :each | self giveColorsTo: each ]
]

{ #category : 'accessing' }
MRChart >> patches [
	"Answer the patches drawn by all my plotters."

	^ plotters flatCollect: [ :each | each allPatches ]
]

{ #category : 'accessing' }
MRChart >> plotArea [

	^ plotArea
]

{ #category : 'accessing' }
MRChart >> plotBounds [
	"Answer the bounds of my plot area, as computed by my layout."

	^ plotBounds
]

{ #category : 'accessing' }
MRChart >> plotBounds: aRectangle [
	"Set the data rectangle that my plot area shows, and size my transform to it."

	plotBounds := aRectangle.
	transform extent: (aRectangle extent max: 1 @ 1)
]

{ #category : 'plotting' }
MRChart >> plotterChanged: aPlotter [
	"Redraw myself: aPlotter, one of mine, has changed its data or options."

	self rebuild
]

{ #category : 'accessing' }
MRChart >> plotters [

	^ plotters
]

{ #category : 'building' }
MRChart >> rebuild [
	"Recompute my scales and limits from my plotters, then show their patches and annotations, my legend, my ticks, my grid, my zero lines and my color bars; then rebuild the charts sharing my limits."

	| patches |
	self updateScales.
	transform
		xScale: xScale;
		yScale: yScale;
		xLimits: (xLimits limitsOn: #x of: self);
		yLimits: (yLimits limitsOn: #y of: self).
	patches := self patches.
	patches do: [ :each | transform preparePatch: each ].
	plotArea patches: patches.
	self updatePlotAreaStyle.
	self showLegend: self newLegend.
	self rebuildTicks.
	plotArea gridLines: self newStyledGridLines.
	plotArea zeroLines: self newZeroLines.
	plotArea annotations: (plotters flatCollect: [ :each | each annotations ]).
	colorBars do: [ :each | each refresh ].
	sharingCharts do: [ :each | each rebuild ]
]

{ #category : 'private - building' }
MRChart >> rebuildTicks [
	"Replace my ticks by the ones of my current limits and scales."

	ticks do: [ :each | self removeChildren: each elements ].
	ticks := (self newTicksOn: #x) , (self newTicksOn: #y).
	ticks do: [ :each | self addChildren: each elements ]
]

{ #category : 'accessing' }
MRChart >> removeAllPlotters [
	"Remove all my plotters, and give the next ones the first colors of my palette again."

	plotters removeAll.
	colorIndex := 0.
	self rebuild
]

{ #category : 'layout' }
MRChart >> roomForAxisLabel: aText [
	"Answer the room an axis title takes beside my tick labels: its height (the y title is turned) and a margin, or nothing when it is empty."

	^ aText text isEmpty
		  ifTrue: [ 0 ]
		  ifFalse: [ aText measuredExtent y + self axisLabelMargin ]
]

{ #category : 'private - building' }
MRChart >> scaleOf: anAxis [

	^ anAxis = #x
		  ifTrue: [ xScale ]
		  ifFalse: [ yScale ]
]

{ #category : 'configuring' }
MRChart >> shareLimitsAmong: someCharts [
	"Give my x and y axes limits covering the data of all of someCharts (me among them), and rebuild: the facets of a grid show the same ranges. Each of someCharts is sent this message once all are built."

	xLimits := MRCommonLimits among: someCharts.
	yLimits := MRCommonLimits among: someCharts.
	self rebuild
]

{ #category : 'configuring' }
MRChart >> shareX: anAxis of: aChart [
	"Take my x limits from the axis anAxis (#x or #y) of aChart, and rebuild when it does."

	xLimits := MRSharedLimits of: aChart axis: anAxis.
	aChart addSharingChart: self.
	self rebuild
]

{ #category : 'configuring' }
MRChart >> shareXOf: aChart [
	"Take my x limits from the x axis of aChart, and rebuild when it does: the two charts show the same x values at the same places when their plot areas are as wide."

	self shareX: #x of: aChart
]

{ #category : 'configuring' }
MRChart >> shareY: anAxis of: aChart [
	"Take my y limits from the axis anAxis (#x or #y) of aChart, and rebuild when it does."

	yLimits := MRSharedLimits of: aChart axis: anAxis.
	aChart addSharingChart: self.
	self rebuild
]

{ #category : 'configuring' }
MRChart >> shareYOf: aChart [
	"Take my y limits from the y axis of aChart, and rebuild when it does."

	self shareY: #y of: aChart
]

{ #category : 'accessing' }
MRChart >> sharingCharts [
	"Answer the charts taking limits from mine, rebuilt after me."

	^ sharingCharts
]

{ #category : 'showing' }
MRChart >> show: aString [
	"Show me alone in a figure, in a window titled aString. Answer the space."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: self.
	^ figure show: aString
]

{ #category : 'options' }
MRChart >> showFrame [
	"Draw a black edge around my plot area, the default."

	showsFrame := true.
	self rebuild
]

{ #category : 'private' }
MRChart >> showLegend: aLegendOrNil [
	"Show aLegendOrNil instead of my current legend: in my plot area, or beside it, as my own child, when its location is outside."

	outsideLegend ifNotNil: [ :legend | legend removeFromParent ].
	outsideLegend := nil.
	(aLegendOrNil isNotNil and: [ (legendLocation isOutsideIn: self) ]) ifFalse: [ ^ plotArea legend: aLegendOrNil ].
	plotArea legend: nil.
	outsideLegend := aLegendOrNil.
	self addChild: outsideLegend
]

{ #category : 'options' }
MRChart >> showTicks [
	"Show the ticks and tick labels of both axes, as by default."

	xTicksVisible := true.
	yTicksVisible := true.
	self rebuild
]

{ #category : 'options' }
MRChart >> showXTicks [
	"Show the ticks and tick labels of the x axis, as by default."

	xTicksVisible := true.
	self rebuild
]

{ #category : 'options' }
MRChart >> showXZeroLine [
	"Draw a vertical line at the value 0 of the x axis, above the patches, when 0 is within my x limits."

	xZeroLineVisible := true.
	self rebuild
]

{ #category : 'options' }
MRChart >> showYTicks [
	"Show the ticks and tick labels of the y axis, as by default."

	yTicksVisible := true.
	self rebuild
]

{ #category : 'options' }
MRChart >> showYZeroLine [
	"Draw a horizontal line at the value 0 of the y axis, above the patches, when 0 is within my y limits: the base of bars going up and down."

	yZeroLineVisible := true.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> showsFrame [

	^ showsFrame
]

{ #category : 'testing' }
MRChart >> showsXTicks [
	"Answer whether I show the ticks of my x axis (see showXTicks and hideXTicks)."

	^ xTicksVisible
]

{ #category : 'testing' }
MRChart >> showsYTicks [
	"Answer whether I show the ticks of my y axis (see showYTicks and hideYTicks)."

	^ yTicksVisible
]

{ #category : 'private' }
MRChart >> text: aString ofSize: aNumber [
	"Answer aString as a text in my font family, of aNumber points."

	^ aString asRopedText
		  fontName: fontFamily;
		  fontSize: aNumber;
		  yourself
]

{ #category : 'private' }
MRChart >> thinTickLabels [
	"Leave out labels of my ticks that would overlap, keeping every second one, else every third one..., on each axis whose ticks are not given explicitly. My ticks must be measured and my plot bounds computed."

	self thinTickLabelsOn: #x when: xTicks mayDropLabels.
	self thinTickLabelsOn: #y when: yTicks mayDropLabels
]

{ #category : 'private' }
MRChart >> thinTickLabelsOn: anAxis when: aBoolean [

	| axisTicks step |
	axisTicks := (ticks select: [ :each | each axis = anAxis ]) sorted: [ :a :b |
		             (a pixelPositionIn: self) <= (b pixelPositionIn: self) ].
	step := aBoolean
		        ifTrue: [ (1 to: (axisTicks size max: 1)) detect: [ :each | self ticks: axisTicks fitEvery: each ] ]
		        ifFalse: [ 1 ].
	axisTicks doWithIndex: [ :each :index | each showLabel: index - 1 \\ step = 0 ]
]

{ #category : 'private - building' }
MRChart >> tickCountOn: anAxis [

	^ anAxis = #x
		  ifTrue: [ xTickCount ]
		  ifFalse: [ yTickCount ]
]

{ #category : 'private - ticks' }
MRChart >> tickFormatterFor: aBlock [
	"Answer a block labeling each tick location with aBlock."

	^ [ :locations :labels | locations collect: [ :each | (aBlock value: each) asString ] ]
]

{ #category : 'accessing' }
MRChart >> tickLabelColor [

	^ tickLabelColor
]

{ #category : 'options' }
MRChart >> tickLabelColor: aColor [
	"Write the labels of my ticks in aColor."

	tickLabelColor := aColor.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> tickLabelFontSize [

	^ tickLabelFontSize
]

{ #category : 'configuring' }
MRChart >> tickLabelFontSize: aNumber [
	"Write the labels of my ticks in aNumber points (11 by default)."

	tickLabelFontSize := self checkFontSize: aNumber.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> ticks [

	^ ticks
]

{ #category : 'private' }
MRChart >> ticks: someTicks fitEvery: aStep [
	"Answer whether the labels of someTicks, sorted along their axis, keeping one every aStep, stand apart from each other."

	| kept |
	kept := (1 to: someTicks size by: aStep) collect: [ :each | someTicks at: each ].
	kept overlappingPairsDo: [ :a :b |
		(b pixelPositionIn: self) - (a pixelPositionIn: self) < (a labelLength + b labelLength / 2 + 4) ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
MRChart >> title [
	"Answer the text of my title."

	^ titleElement text asString
]

{ #category : 'configuring' }
MRChart >> title: aString [
	"Set the title shown above my plot area; a line break gives a title on several lines."

	titleElement text: (self text: aString ofSize: titleFontSize)
]

{ #category : 'layout' }
MRChart >> titleBottom [
	"Answer the y below my title, above my plot area."

	^ plotBounds top - 6
]

{ #category : 'accessing' }
MRChart >> titleElement [

	^ titleElement
]

{ #category : 'accessing' }
MRChart >> titleFontSize [

	^ titleFontSize
]

{ #category : 'configuring' }
MRChart >> titleFontSize: aNumber [
	"Write my title in aNumber points (14 by default)."

	titleFontSize := self checkFontSize: aNumber.
	self updateFonts
]

{ #category : 'private' }
MRChart >> updateFonts [
	"Write my title and axis titles again in my current font family and sizes; my ticks and legend take them when they are rebuilt."

	self
		title: self title;
		xLabel: self xLabel;
		yLabel: self yLabel
]

{ #category : 'private - building' }
MRChart >> updatePlotAreaStyle [
	"Give my plot area my background color and, when shown, my frame."

	plotArea
		background: backgroundColor;
		border: (showsFrame
			 ifTrue: [ BlBorder paint: Color black width: 1 ]
			 ifFalse: [ BlBorder empty ])
]

{ #category : 'private - building' }
MRChart >> updateScales [
	"Put on a log scale the axes my plotters ask for, such as the value axis of a histogram with log: true."

	plotters do: [ :each |
		each logAxes do: [ :axis |
			axis = #x
				ifTrue: [ xScale := #log ]
				ifFalse: [ yScale := #log ] ] ]
]

{ #category : 'accessing' }
MRChart >> xLabel [
	"Answer the title of my x axis."

	^ xLabelElement text asString
]

{ #category : 'configuring' }
MRChart >> xLabel: aString [
	"Set the title of my x axis, shown centered below my tick labels."

	xLabelElement text: (self text: aString ofSize: axisLabelFontSize)
]

{ #category : 'accessing' }
MRChart >> xLabelElement [

	^ xLabelElement
]

{ #category : 'accessing' }
MRChart >> xLimits [
	"Answer the data values shown at the left and right of my plot area."

	^ transform xLimits
]

{ #category : 'accessing' }
MRChart >> xLimits: aCollectionOfNumbers [
	"Set the left and right data values, instead of computing them from the data."

	xLimits := MRFixedLimits limits: aCollectionOfNumbers.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xScale [

	^ xScale
]

{ #category : 'accessing' }
MRChart >> xScale: aSymbol [
	"Set #linear or #log."

	xScale := aSymbol.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xTickCount [

	^ xTickCount
]

{ #category : 'accessing' }
MRChart >> xTickCount: anInteger [
	"Set the largest number of intervals between x ticks."

	xTickCount := anInteger.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xTickFormatter: aBlock [
	"Set a block answering the label of an x tick from its value."

	xTickFormatter := self tickFormatterFor: aBlock.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xTickLabelAngle [

	^ xTickLabelAngle
]

{ #category : 'options' }
MRChart >> xTickLabelAngle: aNumber [
	"Turn the labels of my x ticks aNumber degrees counterclockwise, from 0 to 90, each ending at its tick: long labels then do not overlap."

	(aNumber between: 0 and: 90) ifFalse: [ self error: 'A tick label angle is in degrees, from 0 to 90' ].
	xTickLabelAngle := aNumber.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xTickLabels: aCollectionOfStrings [
	"Label the x axis with aCollectionOfStrings spread from its left limit to its right one."

	xTicks := MRSpreadTickLabels labels: aCollectionOfStrings.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xTicks: aCollectionOfNumbers [
	"Put the ticks of the x axis at aCollectionOfNumbers instead of choosing them."

	xTicks := MRFixedTicks locations: aCollectionOfNumbers.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> xTicks: aCollectionOfNumbers labels: aCollectionOfStrings [
	"Put the ticks of the x axis at aCollectionOfNumbers, each labeled by the string at the same index."

	xTicks := MRLabeledTicks locations: aCollectionOfNumbers labels: aCollectionOfStrings.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yLabel [
	"Answer the title of my y axis."

	^ yLabelElement text asString
]

{ #category : 'configuring' }
MRChart >> yLabel: aString [
	"Set the title of my y axis, shown turned a quarter left of my tick labels."

	yLabelElement text: (self text: aString ofSize: axisLabelFontSize)
]

{ #category : 'accessing' }
MRChart >> yLabelElement [

	^ yLabelElement
]

{ #category : 'accessing' }
MRChart >> yLimits [
	"Answer the interval of y values that my plot area shows."

	^ transform yLimits
]

{ #category : 'accessing' }
MRChart >> yLimits: aCollectionOfNumbers [
	"Set the bottom and top data values, instead of computing them from the data."

	yLimits := MRFixedLimits limits: aCollectionOfNumbers.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yScale [

	^ yScale
]

{ #category : 'accessing' }
MRChart >> yScale: aSymbol [
	"Set #linear or #log."

	yScale := aSymbol.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yTickCount [

	^ yTickCount
]

{ #category : 'accessing' }
MRChart >> yTickCount: anInteger [
	"Set the largest number of intervals between y ticks."

	yTickCount := anInteger.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yTickFormatter: aBlock [
	"Set a block answering the label of a y tick from its value."

	yTickFormatter := self tickFormatterFor: aBlock.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yTickLabels: aCollectionOfStrings [
	"Label the y axis with aCollectionOfStrings spread from its bottom limit to its top one."

	yTicks := MRSpreadTickLabels labels: aCollectionOfStrings.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yTicks: aCollectionOfNumbers [
	"Put the ticks of the y axis at aCollectionOfNumbers instead of choosing them."

	yTicks := MRFixedTicks locations: aCollectionOfNumbers.
	self rebuild
]

{ #category : 'accessing' }
MRChart >> yTicks: aCollectionOfNumbers labels: aCollectionOfStrings [
	"Put the ticks of the y axis at aCollectionOfNumbers, each labeled by the string at the same index."

	yTicks := MRLabeledTicks locations: aCollectionOfNumbers labels: aCollectionOfStrings.
	self rebuild
]
