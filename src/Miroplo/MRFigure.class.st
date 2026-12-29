"
I am a figure: a grid of `MRChart`. I'm the page, and a `MRChart` is one plot on it. Both are BlElement
  subclasses, but neither inherits from the other: a figure contains charts.

```
  MRFigure            	grid, palette, window, export
   └─ MRChart (1..n)  	scales, limits, ticks, title, legend
       └─ MRPlotter    	histogram, bars, scatter, line…
           └─ patches 	the shapes drawn
```

Plots are added to the charts answered by `chartAtRow:column:`, `chartAtRow:column:put:` places a chart of yours, `show:` opens me, and `saveAsSVG:`, `saveAsPDF:` and `saveAsPNG:` save me.

## Examples

```
MRFigure exampleTwoByTwo.
MRFigure exampleHistTypes.
MRFigure exampleMultiHist.
MRFigure exampleOptions.
MRFigure exampleInteraction.
MRFigure exampleScatter.
MRFigure examplePlot.
MRFigure exampleBar.
MRFigure exampleStem.
MRFigure exampleFillBetween.
MRFigure exampleStackPlot.
MRFigure exampleStairs.
MRFigure exampleViolinPlot.
MRFigure exampleErrorBar.
MRFigure exampleBoxPlot.
MRFigure exampleHexbin.
MRFigure exampleHeatmap.
MRFigure exampleColorBar.
MRFigure exampleDensityPlot.
MRFigure examplePolarBar.
MRFigure exampleRadarChart
```

More figures of the gallery are shown by the examples of `MRHistogramPlot`, `MRScatterPlot`, `MRLinePlot`, `MRBoxPlot`, `MRBarPlot`, `MRStemPlot`, `MRFillBetweenPlot`, `MRStackPlot`, `MRStairsPlot`, `MRViolinPlot`, `MRErrorBarPlot`, `MRHexbinPlot`, `MRHeatmapPlot`, `MRColorBar`, `MRDensityPlot`, `MRPolarChart` and `MRKiviat`.

## Design Rationale

- Rows and columns are counted from 1, as Pharo collections: `chartAtRow: 1 column: 1` is the top left chart.
- By default (`chartPersonalPalette`) each of my charts has its own palette; after `uniquePalette:` all my charts take the same one, the ones I create or am given later too. `sharesPalette` tells which, and `palette` answers the shared palette, raising an error when each chart has its own. A flag is enough here: with two cases and one behaviour (giving the palette to a chart), a hierarchy of palette policies would cost more than it explains.
- My default extent is 640 by 480, so that the figures of the gallery keep their proportions. `figureExtent` answers the size asked with `extent:`: `show:` sizes its space with it, since `extent` is only known once I am laid out.

- Each format has its own message, so the format never depends on the name of the file. SVG and PDF are vector graphics; `saveAsPNG:dpi:` sets the resolution of a PNG, 100 dots per inch giving my extent in pixels.

## Usage

1. `rows:columns:` (also on the class side) creates my charts, row by row, in a `BlGridLayout`; `rows:columns:chartClass:` creates charts of another class, such as `MRPolarChart` or `MRKiviat`.
2. Plots are added to my charts (`chartAtRow:column:`, `charts`) with `MRChart>>addPlotter:`. A chart built apart replaces one of mine with `chartAtRow:column:put:`.
3. `show:` opens me in a space of my extent.

- I am mutable: plots can be added before or after I am shown, and `rows:columns:` replaces all my charts with what they show.

## Implementation Notes

- Bloc keeps the array given to `addChildren:`, so my charts are added as a copy of my collection.
- Saving uses the exporters of Bloc (`BAExporter`): they draw me on an Alexandrie canvas over a Cairo SVG, PDF or image surface, so what is saved is exactly what is shown. The SVG draws texts as glyph paths; the PDF keeps them as text.
"
Class {
	#name : 'MRFigure',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'rows',
		'columns',
		'charts',
		'palette',
		'sharesPalette'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'private - demo' }
MRFigure class >> addColorBarsFirstRowTo: aFigure [
	"Add to the first row of aFigure a hexbin on a log scale and a transparent scatter plot, with their color bars."

	| hexbin scatter |
	hexbin := aFigure charts first addPlotter: ((MRHexbinPlot points: MRHexbinPlot optionPoints)
		           gridSize: 20;
		           logScale;
		           yourself).
	(aFigure charts first addColorBarFor: hexbin) label: 'points'.
	aFigure charts first title: 'log scale, label:'.
	scatter := aFigure charts second addPlotter: (MRScatterPlot xValues: (1 to: 60) yValues: ((1 to: 60) collect: [ :each | each * 17 \\ 61 ])).
	scatter
		colorValues: (1 to: 60);
		markerSize: 9;
		alpha: 0.5.
	(aFigure charts second addColorBarFor: scatter) tickLocations: #( 1 20 40 60 ).
	aFigure charts second title: 'alpha: 0.5, tickLocations:'
]

{ #category : 'private - demo' }
MRFigure class >> addColorBarsSecondRowTo: aFigure [
	"Add to the second row of aFigure a hexbin colored in steps and a heatmap under points, with their color bars."

	| hexbin heatmap scatter |
	hexbin := aFigure charts third addPlotter: ((MRHexbinPlot points: MRHexbinPlot optionPoints)
		           gridSize: 20;
		           binCount: 4;
		           yourself).
	(aFigure charts third addColorBarFor: hexbin)
		tickCount: 3;
		tickFormatter: [ :step | 'step ' , step printString ].
	aFigure charts third title: 'binCount: 4, tickFormatter:'.
	heatmap := aFigure charts fourth addPlotter: ((MRHeatmapPlot matrix: #( #( 1 2 3 ) #( 4 5 6 ) #( 7 8 9 ) ))
		            colorMap: (MRInterpolatedPalette name: 'Greys' anchors: (MRSequentialPalette greys: 9) colors);
		            yourself).
	scatter := aFigure charts fourth addPlotter: (MRScatterPlot xValues: #( 1 2 3 ) yValues: #( 1 2 3 )).
	scatter
		colorValues: #( 10 50 100 );
		markerSize: 14;
		colorMap: MRInterpolatedPalette inferno.
	(aFigure charts fourth addColorBarFor: heatmap) label: 'cells'.
	(aFigure charts fourth addColorBarFor: scatter) label: 'points'.
	aFigure charts fourth title: 'two color bars'
]

{ #category : 'examples' }
MRFigure class >> exampleBar [
	"Show the figure of the gallery bar color demo: one bar per category, with its own color and legend label (see `MRBarPlot`)."

	<example>
	^ MRBarPlot exampleBarColors
]

{ #category : 'examples' }
MRFigure class >> exampleBoxPlot [
	"Show the six box plot variants of the gallery (see `MRBoxPlot`)."

	<example>
	^ MRBoxPlot exampleBoxPlotDemo
]

{ #category : 'examples' }
MRFigure class >> exampleColorBar [
	"Show the color bars of hexbins, scatter plots and a heatmap (see `MRColorBar`)."

	<example>
	^ self instanceColorBars show: 'color bar'
]

{ #category : 'examples' }
MRFigure class >> exampleDensityPlot [
	"Show the densities of three samples (see `MRDensityPlot`)."

	<example>
	^ MRDensityPlot exampleThreeSamples
]

{ #category : 'examples' }
MRFigure class >> exampleErrorBar [
	"Show the figure of the gallery error bar limits: upper and lower limits on all or some points (see `MRErrorBarPlot`)."

	<example>
	^ MRErrorBarPlot exampleLimits
]

{ #category : 'examples' }
MRFigure class >> exampleFillBetween [
	"Show the figure of the gallery fill_between demo: the area between a curve and 0, a curve and 1, and two curves (see `MRFillBetweenPlot`)."

	<example>
	^ MRFillBetweenPlot exampleFillBetweenDemo
]

{ #category : 'examples' }
MRFigure class >> exampleHeatmap [
	"Show the figure of the gallery annotated heatmap (see `MRHeatmapPlot`)."

	<example>
	^ MRHeatmapPlot exampleAnnotated
]

{ #category : 'examples' }
MRFigure class >> exampleHexbin [
	"Show the figure of the gallery hexagonal binned plot: 100000 points counted in hexagons (see `MRHexbinPlot`)."

	<example>
	^ MRHexbinPlot exampleHexbinDemo
]

{ #category : 'examples' }
MRFigure class >> exampleHistTypes [
	"Show a figure of four charts, each with a different kind of histogram (the gallery histogram_histtypes)."

	<example>
	^ self instanceHistTypes show: 'histogram_histtypes'
]

{ #category : 'examples' }
MRFigure class >> exampleInteraction [
	"Show a figure of one chart whose histogram reacts to the mouse: hover a bar to highlight it, click it to see its bin and count (see `MRHistogramPlot`)."

	<example>
	^ MRHistogramPlot exampleInteraction
]

{ #category : 'examples' }
MRFigure class >> exampleMultiHist [
	"Show a figure of four charts with several datasets per histogram (see `MRHistogramPlot`)."

	<example>
	^ MRHistogramPlot exampleMultiHist
]

{ #category : 'examples' }
MRFigure class >> exampleOptions [
	"Show a figure of two rows of three charts, larger than the default one, each with a histogram option (see `MRHistogramPlot`)."

	<example>
	^ MRHistogramPlot exampleOptions
]

{ #category : 'examples' }
MRFigure class >> examplePlot [
	"Show the figure of the plot type page: lines and markers (see `MRLinePlot`)."

	<example>
	^ MRLinePlot examplePlotType
]

{ #category : 'examples' }
MRFigure class >> examplePolarBar [
	"Show the figure of the gallery bar chart on polar axis: bars of random radii and widths around a center (see `MRPolarChart`)."

	<example>
	^ self instancePolarBar show: 'polar_bar'
]

{ #category : 'examples' }
MRFigure class >> exampleRadarChart [
	"Show the figure of the gallery radar chart: the profiles of five factors in four scenarios (see `MRKiviat`)."

	<example>
	^ self instanceRadarChart show: 'radar_chart'
]

{ #category : 'examples' }
MRFigure class >> exampleScatter [
	"Show a figure of one chart with a scatter of random points of random sizes and colors (see `MRScatterPlot`)."

	<example>
	^ MRScatterPlot exampleScatter
]

{ #category : 'examples' }
MRFigure class >> exampleStackPlot [
	"Show the figure of the gallery stackplot demo: the world population stacked by continent (see `MRStackPlot`)."

	<example>
	^ MRStackPlot exampleWorldPopulation
]

{ #category : 'examples' }
MRFigure class >> exampleStairs [
	"Show the figure of the gallery stairs demo: step histograms, filled and horizontal steps (see `MRStairsPlot`)."

	<example>
	^ MRStairsPlot exampleStairsDemo
]

{ #category : 'examples' }
MRFigure class >> exampleStem [
	"Show the figures of the gallery stem plot: exp(sin(x)) drawn as stems, plain and styled (see `MRStemPlot`)."

	<example>
	^ MRStemPlot exampleStemPlot
]

{ #category : 'examples' }
MRFigure class >> exampleTwoByTwo [
	"Show an empty figure of two rows of two charts."

	<example>
	^ self instanceTwoByTwo show: 'Figure 2 x 2'
]

{ #category : 'examples' }
MRFigure class >> exampleViolinPlot [
	"Show the figure of the gallery violin plot basics: points, widths, means, medians, bandwidths and quantiles (see `MRViolinPlot`)."

	<example>
	^ MRViolinPlot exampleViolinPlotBasics
]

{ #category : 'instances - plotters' }
MRFigure class >> instanceAllMarkers [
	"Every named marker and two tuples, one per column."

	<sampleInstance>
	| markers figure chart |
	markers := MRMarker markerNames collect: [ :each | MRMarker perform: each ] as: OrderedCollection.
	markers
		add: (MRMarker tuple: #( 6 1 0 ));
		add: (MRMarker tuple: #( 6 2 0 )).
	figure := self new.
	figure extent: 1000 @ 220.
	chart := figure charts first.
	markers withIndexDo: [ :each :index |
		(chart addPlotter: (MRScatterPlot xValues: { index } yValues: #( 0 )))
			markerSize: 14;
			color: ((MRSequentialPalette greys: 9) colorAt: 9);
			marker: each ].
	chart
		title: 'Every named marker of MRMarker, then the tuples (6, 1) and (6, 2)';
		yTickCount: 1.
	^ figure
]

{ #category : 'instances - color bar' }
MRFigure class >> instanceColorBars [
	"Color bars of a hexbin on a log scale, a transparent scatter plot, a hexbin in steps, and two plotters of the same chart."

	<sampleInstance>
	| figure |
	figure := self rows: 2 columns: 2.
	figure extent: 900 @ 800.
	self addColorBarsFirstRowTo: figure.
	self addColorBarsSecondRowTo: figure.
	^ figure
]

{ #category : 'instances - histogram' }
MRFigure class >> instanceHistTypes [
	"Gallery: Demo of the histogram function's different histtype settings (histogram_histtypes), built from the instances of `MRHistogramPlot`."

	<sampleInstance>
	| figure barstacked |
	figure := self rows: 2 columns: 2.
	barstacked := MRChart new.
	barstacked
		addPlotter: MRHistogramPlot instanceBarStacked;
		addPlotter: MRHistogramPlot instanceBarStackedNarrow;
		title: 'barstacked'.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: MRHistogramPlot instanceStepFilled;
			 title: 'stepfilled';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: MRHistogramPlot instanceStep;
			 title: 'step';
			 yourself);
		chartAtRow: 2 column: 1 put: barstacked;
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: MRHistogramPlot instanceUnequalBins;
			 title: 'bar, unequal bins';
			 yourself).
	^ figure
]

{ #category : 'instances - polar' }
MRFigure class >> instancePolarBar [
	"Gallery: Bar chart on polar axis (polar_bar): twenty bars of random radii and widths, colored by their radius through viridis."

	<sampleInstance>
	| random count radii figure bars |
	random := Random seed: 19680801.
	count := 20.
	radii := (1 to: count) collect: [ :each | 10 * random next ].
	figure := self rows: 1 columns: 1 chartClass: MRPolarChart.
	bars := figure charts first barXValues: ((0 to: count - 1) collect: [ :each | Float twoPi * each / count ]) heightValues: radii.
	bars
		width: ((1 to: count) collect: [ :each | Float pi / 4 * random next ]);
		alpha: 0.5.
	bars series first colors: (radii collect: [ :each | MRInterpolatedPalette viridis colorAt: each / 10 ]).
	^ figure
]

{ #category : 'instances - polar' }
MRFigure class >> instancePolarPlotters [
	"A line, a scatter plot, a histogram and a filled curve in polar charts: the angles are the x of the plotters, the radii their y."

	<sampleInstance>
	| random figure angles |
	random := Random seed: 19680801.
	figure := self rows: 2 columns: 2 chartClass: MRPolarChart.
	figure extent: 800 @ 800.
	angles := (0 to: 360) collect: [ :each | each degreesToRadians ].
	(figure chartAtRow: 1 column: 1)
		addPlotter: (MRLinePlot xValues: angles yValues: (angles collect: [ :each | 1 + (4 * each) cos ]));
		title: 'MRLinePlot'.
	MRPolarChart showPointsIn: (figure chartAtRow: 1 column: 2) random: random.
	MRPolarChart showHistogramIn: (figure chartAtRow: 2 column: 1) random: random.
	((figure chartAtRow: 2 column: 2) addPlotter: (MRFillBetweenPlot xValues: angles y1Values: (angles collect: [ :each | 2 + (3 * each) sin ])))
		alpha: 0.5.
	(figure chartAtRow: 2 column: 2) title: 'MRFillBetweenPlot'.
	^ figure
]

{ #category : 'instances - polar' }
MRFigure class >> instanceRadarChart [
	"Gallery: Radar chart (aka spider or star chart) (radar_chart): the profiles of five factors in four scenarios."

	<sampleInstance>
	| figure |
	figure := self rows: 2 columns: 2 chartClass: MRKiviat.
	figure extent: 1100 @ 900.
	figure charts with: MRKiviat factorProfiles do: [ :chart :profile |
		MRKiviat showFactors: profile value in: chart.
		chart title: profile key ].
	figure charts first legend.
	^ figure
]

{ #category : 'instances' }
MRFigure class >> instanceTwoByTwo [
	"Answer a figure of two rows of two charts, each with a title, ready to receive plots."

	<sampleInstance>
	| figure |
	figure := self rows: 2 columns: 2.
	figure charts withIndexDo: [ :chart :index | chart title: 'chart ' , index printString ].
	^ figure
]

{ #category : 'instance creation' }
MRFigure class >> rows: aRowCount columns: aColumnCount [
	"Answer a figure with a grid of charts."

	^ self new
		  rows: aRowCount columns: aColumnCount;
		  yourself
]

{ #category : 'instance creation' }
MRFigure class >> rows: aRowCount columns: aColumnCount chartClass: aChartClass [
	"Answer a figure with a grid of charts that are instances of aChartClass, `MRChart` or one of its subclasses."

	^ self new
		  rows: aRowCount columns: aColumnCount chartClass: aChartClass;
		  yourself
]

{ #category : 'scripts' }
MRFigure class >> scriptSave [
	"Save the histtypes figure of the gallery as SVG and PDF (vector graphics) and as PNG at 200 dots per inch, in the image directory, and inspect the files."

	<script>
	| figure directory |
	figure := self instanceHistTypes.
	directory := FileLocator imageDirectory asFileReference.
	^ {
		  (figure saveAsSVG: directory / 'histogram_histtypes.svg').
		  (figure saveAsPDF: directory / 'histogram_histtypes.pdf').
		  (figure saveAsPNG: directory / 'histogram_histtypes.png' dpi: 200) } inspect
]

{ #category : 'accessing' }
MRFigure >> chartAtRow: aRowIndex column: aColumnIndex [
	"Answer the chart in a row and a column, both counted from 1."

	^ charts at: columns * (aRowIndex - 1) + aColumnIndex
]

{ #category : 'accessing' }
MRFigure >> chartAtRow: aRowIndex column: aColumnIndex put: aChart [
	"Replace the chart in a row and a column, both counted from 1, by aChart, and give it my palette when I share one."

	| index |
	index := columns * (aRowIndex - 1) + aColumnIndex.
	self replaceChild: (charts at: index) with: aChart.
	charts at: index put: aChart.
	self givePaletteTo: aChart
]

{ #category : 'configuring' }
MRFigure >> chartPersonalPalette [
	"Let each of my charts have its own palette, from now on: the charts keep the one they have, and the charts I create or am given later keep theirs."

	sharesPalette := false
]

{ #category : 'accessing' }
MRFigure >> charts [
	"Answer my charts, row by row."

	^ charts
]

{ #category : 'accessing' }
MRFigure >> columns [

	^ columns
]

{ #category : 'accessing' }
MRFigure >> figureExtent [
	"Answer the size asked for me with extent:. Unlike extent, it is known before I am laid out. Once I fill my parent (in a window or a Live pane), answer my current extent."

	| horizontal vertical |
	horizontal := self constraints horizontal resizer.
	vertical := self constraints vertical resizer.
	^ (horizontal isExact and: [ vertical isExact ])
		  ifTrue: [ horizontal size @ vertical size ]
		  ifFalse: [ self extent ]
]

{ #category : 'private' }
MRFigure >> givePaletteTo: aChart [
	"Give my shared palette to aChart, and leave it its own when I share none. A chart that already has an equal palette is left as it is, since giving a palette recomputes its plotters."

	sharesPalette ifFalse: [ ^ self ].
	aChart palette = palette ifFalse: [ aChart palette: palette ]
]

{ #category : 'initialization' }
MRFigure >> initialize [

	super initialize.
	sharesPalette := false.
	self
		background: Color white;
		padding: (BlInsets all: 6);
		extent: 640 @ 480.
	self rows: 1 columns: 1
]

{ #category : 'accessing' }
MRFigure >> palette [
	"Answer the palette shared by all my charts. Raise an error when each chart has its own, since there is then no palette of mine to answer."

	sharesPalette ifFalse: [ ^ self error: 'There is no common palette: each chart has its own' ].
	^ palette
]

{ #category : 'inspector extensions' }
MRFigure >> prepareForLiveView [
	"Fill the Live pane, as I fill the space opened by show:."

	self constraintsDo: [ :c |
		c horizontal matchParent.
		c vertical matchParent ]
]

{ #category : 'accessing' }
MRFigure >> rows [

	^ rows
]

{ #category : 'accessing' }
MRFigure >> rows: aRowCount columns: aColumnCount [
	"Replace my charts by a grid of aRowCount by aColumnCount new charts."

	self rows: aRowCount columns: aColumnCount chartClass: MRChart
]

{ #category : 'accessing' }
MRFigure >> rows: aRowCount columns: aColumnCount chartClass: aChartClass [
	"Replace my charts by a grid of aRowCount by aColumnCount new instances of aChartClass, `MRChart` or one of its subclasses."

	rows := aRowCount.
	columns := aColumnCount.
	self removeChildren.
	self layout: (BlGridLayout horizontal
		 columnCount: aColumnCount;
		 cellSpacing: 4;
		 yourself).
	charts := (1 to: aRowCount * aColumnCount) collect: [ :each | aChartClass new ].
	charts do: [ :each | self givePaletteTo: each ].
	self addChildren: charts copy
]

{ #category : 'private - saving' }
MRFigure >> save: anExporter in: aFileReference [
	"Let anExporter draw me on an Alexandrie canvas of its format and write aFileReference. Answer the file."

	^ anExporter
		  element: self;
		  target: aFileReference asFileReference;
		  export
]

{ #category : 'saving' }
MRFigure >> saveAsPDF: aFileReference [
	"Save me in aFileReference as a PDF of vector graphics. Answer the file."

	^ self save: BAExporter pdf in: aFileReference
]

{ #category : 'saving' }
MRFigure >> saveAsPNG: aFileReference [
	"Save me in aFileReference as a PNG of my extent in pixels (100 dots per inch). Answer the file."

	^ self saveAsPNG: aFileReference dpi: 100
]

{ #category : 'saving' }
MRFigure >> saveAsPNG: aFileReference dpi: aNumber [
	"Save me in aFileReference as a PNG of aNumber dots per inch: 100 gives my extent in pixels. Answer the file."

	^ self
		  save: (MRPngExporter new
			   scale: aNumber / 100;
			   yourself)
		  in: aFileReference
]

{ #category : 'saving' }
MRFigure >> saveAsSVG: aFileReference [
	"Save me in aFileReference as SVG vector graphics. Answer the file."

	^ self save: BAExporter svg in: aFileReference
]

{ #category : 'accessing' }
MRFigure >> sharesPalette [
	"Answer whether all my charts take the same palette (after uniquePalette:), rather than each keeping its own (the default, and after chartPersonalPalette)."

	^ sharesPalette
]

{ #category : 'opening' }
MRFigure >> show: aTitle [
	"Open a space of my figure extent showing me. Answer the space."

	| space |
	space := BlSpace new.
	space
		title: aTitle;
		extent: self figureExtent.
	self constraintsDo: [ :c |
		c horizontal matchParent.
		c vertical matchParent ].
	space root addChild: self.
	space
		show;
		settle.
	^ space
]

{ #category : 'configuring' }
MRFigure >> uniquePalette: anEnumeratedPalette [
	"Share anEnumeratedPalette between all my charts: give it to each of them now, and to every chart I create or am given later, until chartPersonalPalette."

	palette := anEnumeratedPalette.
	sharesPalette := true.
	charts do: [ :each | self givePaletteTo: each ]
]
