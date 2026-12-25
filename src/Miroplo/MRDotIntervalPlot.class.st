"
I am a dot and interval plot, also called a forest plot: for each category, one dot per series (`MRDotIntervalSeries`) at its value, on a line from the low to the high end of its interval, such as a mean and its confidence interval. The dots of a category are spread across it so that the series can be compared side by side. Each dot is an `MRMarkerPatch` (a circle outlined in white) and each interval an `MRPolygonPatch`.

## Examples

```
MRDotIntervalPlot exampleBenchmarks.
MRDotIntervalPlot exampleVertical
```

## Design Rationale

- I follow `MRBarPlot`: my class creates me with my categories (`MRDotIntervalPlot class>>categories:`), `addSeries:values:lows:highs:` adds each series and answers it, and what describes a measure (label, color, alpha) belongs to the series, what describes the layout (`width:`, `markerSize:`, `lineWidth:`, `beHorizontal` / `beVertical`) to me.
- Horizontal is my default, unlike `MRBarPlot`: the categories are often long names (benchmarks, studies), easier to read on the y axis.
- The series spread evenly over `width:` of their category, the first one lowest (leftmost when vertical), as the series of a grouped bar plot.
- A nil value leaves its category empty for that series, so that missing measures need no other data.
- I draw no line at 0: my chart does (`MRChart>>showXZeroLine`, `MRChart>>showYZeroLine`).

## Usage

1. My class creates me, `addSeries:values:lows:highs:` adds the series, and `MRChart>>addPlotter:` gives me one color of its palette per series (`colorCount`).
2. My chart reads my `managedTicksOn:` (the categories at 0, 1, 2… on my position axis), my `requiredValuesOn:` (half a category of room around them) and my `legendEntries` (one per series with a label not starting with an underscore).

- I am mutable: each setter, mine or of a series, rebuilds my patches.
- Each dot knows its series (`dataset`), its category (`index`) and its value (`amount`), so that a handler given to `whenPatch:do:` can tell them apart.

## Implementation Notes

- `showBands` shades every other category with an `MRBandPatch`, which spans the value axis whatever its limits and does not widen it.
- Not supported yet: text annotations next to a category.

## Invariants and Assumptions

- Each series has one value, low and high per category; `addSeries:values:lows:highs:` checks it.
"
Class {
	#name : 'MRDotIntervalPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'categories',
		'series',
		'width',
		'orientation',
		'markerSize',
		'lineWidth',
		'bandsShown',
		'bandColor'
	],
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'base examples' }
MRDotIntervalPlot class >> baseBenchmarks [
	"Three series of means and intervals over four benchmarks."

	<baseExample>
	| plot |
	plot := MRDotIntervalPlot categories: #( 'Queens' 'List' 'NBody' 'Bounce' ).
	plot
		addSeries: 'baseline'
		values: #( -1.2 -0.2 -2.6 4.8 )
		lows: #( -2.4 -2.1 -5.8 2.4 )
		highs: #( 0.5 2.7 3.6 6.4 );
		addSeries: 'tuned'
		values: #( -2 -0.3 -2.7 3.2 )
		lows: #( -2.8 -2.1 -5.7 0.8 )
		highs: #( -0.4 2.7 3 6.6 );
		addSeries: 'optimized'
		values: #( -2.3 -0.8 3 7 )
		lows: #( -4.6 -0.8 -5.5 6.3 )
		highs: #( 0 1.1 6.3 7.5 ).
	^ plot
]

{ #category : 'base examples' }
MRDotIntervalPlot class >> baseShadedBenchmarks [
	"The benchmarks of `baseBenchmarks`, every other one shaded."

	<baseExample>
	^ self baseBenchmarks
		  showBands;
		  yourself
]

{ #category : 'instance creation' }
MRDotIntervalPlot class >> categories: aCollection [
	"Answer a dot and interval plot of one row per element of aCollection, placed at 0, 1, 2... and named by it on the position axis. Add its series with addSeries:values:lows:highs:."

	^ self new
		  initializeCategories: aCollection;
		  yourself
]

{ #category : 'examples' }
MRDotIntervalPlot class >> exampleBenchmarks [
	"Show the gains of three variants on six benchmarks, every other one shaded, with a line at 0 to tell gains from losses."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceBanded;
		xLabel: 'gain (%)';
		showXZeroLine;
		legend;
		legendLocation: #lowerRight.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Gains per benchmark'
]

{ #category : 'examples' }
MRDotIntervalPlot class >> exampleVertical [
	"Show the benchmarks along the x axis, with a line at 0."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceVertical;
		yLabel: 'gain (%)';
		showYZeroLine;
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Gains per benchmark, vertical'
]

{ #category : 'instances' }
MRDotIntervalPlot class >> instanceBanded [
	"Answer `MRDotIntervalPlot class>>instanceBenchmarks` with every other benchmark shaded."

	<sampleInstance>
	^ self instanceBenchmarks
		  showBands;
		  yourself
]

{ #category : 'instances' }
MRDotIntervalPlot class >> instanceBenchmarks [
	"Answer the gains of three variants over a reference on six benchmarks, each a mean and its confidence interval, made up for the demo."

	<sampleInstance>
	| plot |
	plot := self categories: #( 'Queens' 'Towers' 'List' 'Sieve' 'NBody' 'Bounce' ).
	plot
		addSeries: 'baseline'
		values: #( -1.2 -1 -0.2 1.4 -2.6 4.8 )
		lows: #( -2.4 -1.6 -2.1 -0.3 -5.8 2.4 )
		highs: #( 0.5 0 2.7 2.6 3.6 6.4 );
		addSeries: 'tuned'
		values: #( -2 -0.6 -0.3 1 -2.7 3.2 )
		lows: #( -2.8 -1.1 -2.1 -0.4 -5.7 0.8 )
		highs: #( -0.4 0.4 2.7 2.4 3 6.6 );
		addSeries: 'optimized'
		values: #( -2.3 -0.9 -0.8 0.2 3 7 )
		lows: #( -4.6 -1.1 -0.8 -1.4 -5.5 6.3 )
		highs: #( 0 -0.7 1.1 2.4 6.3 7.5 ).
	^ plot
]

{ #category : 'instances' }
MRDotIntervalPlot class >> instanceVertical [
	"Answer `MRDotIntervalPlot class>>instanceBenchmarks` with the benchmarks along the x axis."

	<sampleInstance>
	^ self instanceBenchmarks
		  beVertical;
		  yourself
]

{ #category : 'description' }
MRDotIntervalPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #orientation)
		option: #horizontal send: #beHorizontal;
		option: #vertical send: #beVertical;
		default: #horizontal;
		help: 'Put the categories on the y axis and the values along the x axis, or the other way around.'.
	(aBuilder boolean: #bandsShown)
		label: 'Bands';
		option: true send: #showBands;
		option: false send: #hideBands;
		default: false;
		help: 'Shade every other category across the whole value axis.'.
	(aBuilder color: #bandColor:)
		showing: { Color paleBlue };
		baseExample: self class >> #baseShadedBenchmarks;
		help: 'Set the color of the shaded bands.'.
	(aBuilder number: #width:)
		default: 0.6;
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 0 0.6 0.9 );
		help: 'Set the part of its category over which the series are spread.'.
	(aBuilder number: #markerSize:)
		default: 8;
		minimum: 1;
		showing: #( 5 8 12 ).
	(aBuilder number: #lineWidth:)
		default: 2;
		minimum: 0;
		showing: #( 1 2 4 ).
	super parametersOn: aBuilder
]

{ #category : 'description' }
MRDotIntervalPlot class >> partsSelector [
	"Answer the message answering my described parts, each with its own parameters."

	^ #series
]

{ #category : 'accessing - data' }
MRDotIntervalPlot >> addSeries: aString values: valueNumbers lows: lowNumbers highs: highNumbers [
	"Add a series named aString, with in each category a value, drawn as a dot, and the low and high ends of its interval, and answer it (an `MRDotIntervalSeries`), to style it. A nil value leaves its category empty."

	| newSeries |
	self checkSize: valueNumbers of: 'values'.
	self checkSize: lowNumbers of: 'lows'.
	self checkSize: highNumbers of: 'highs'.
	newSeries := MRDotIntervalSeries
		             plot: self
		             label: aString
		             values: valueNumbers
		             lows: lowNumbers
		             highs: highNumbers.
	series add: newSeries.
	self refresh.
	^ newSeries
]

{ #category : 'accessing - style' }
MRDotIntervalPlot >> bandColor [

	^ bandColor
]

{ #category : 'accessing - style' }
MRDotIntervalPlot >> bandColor: aColor [
	"Set the color of the shaded bands; by default a light, translucent gray that lets the grid show through."

	bandColor := aColor.
	self refresh
]

{ #category : 'accessing - options' }
MRDotIntervalPlot >> bandsShown [

	^ bandsShown
]

{ #category : 'options' }
MRDotIntervalPlot >> beHorizontal [
	"Place my categories along the y axis and my values along the x axis, the default."

	orientation := #horizontal.
	self refresh
]

{ #category : 'options' }
MRDotIntervalPlot >> beVertical [
	"Place my categories along the x axis and my values along the y axis."

	orientation := #vertical.
	self refresh
]

{ #category : 'accessing - data' }
MRDotIntervalPlot >> categories [

	^ categories
]

{ #category : 'private - checking' }
MRDotIntervalPlot >> checkSize: aCollection of: aString [

	aCollection size = categories size ifFalse: [
		self error: ('{1} {2} for {3} categories' format: {
			 aCollection size.
			 aString.
			 categories size }) ]
]

{ #category : 'axes' }
MRDotIntervalPlot >> colorCount [
	"Answer one color of the palette per series."

	^ series size max: 1
]

{ #category : 'private - style' }
MRDotIntervalPlot >> colorOfSeries: aSeriesIndex [
	"Answer the color of the series at aSeriesIndex: its own one or the one my chart gives it from its palette, made transparent by its alpha."

	| aSeries |
	aSeries := series at: aSeriesIndex.
	^ aSeries colorOf: (aSeries color ifNil: [ defaultColors at: aSeriesIndex - 1 \\ defaultColors size + 1 ])
]

{ #category : 'private - computing' }
MRDotIntervalPlot >> compute [
	"Nothing to compute: each series holds its dots and intervals as given."

	
]

{ #category : 'description' }
MRDotIntervalPlot >> describedParts [
	"Answer my series, each with parameters of its own."

	^ series
]

{ #category : 'options' }
MRDotIntervalPlot >> hideBands [
	"Draw no shaded bands behind my categories, the default."

	bandsShown := false.
	self refresh
]

{ #category : 'initialization' }
MRDotIntervalPlot >> initialize [

	super initialize.
	categories := #(  ).
	series := OrderedCollection new.
	width := 0.6.
	orientation := #horizontal.
	markerSize := 8.
	lineWidth := 2.
	bandsShown := false.
	bandColor := Color black alpha: 0.05
]

{ #category : 'initialization' }
MRDotIntervalPlot >> initializeCategories: aCollection [

	categories := aCollection asArray
]

{ #category : 'accessing - options' }
MRDotIntervalPlot >> isHorizontal [
	"Answer whether my categories are on the y axis, the default."

	^ orientation = #horizontal
]

{ #category : 'private - legend' }
MRDotIntervalPlot >> isShownLabel: aString [

	^ aString isNotNil and: [ aString isNotEmpty and: [ aString first ~= $_ ] ]
]

{ #category : 'axes' }
MRDotIntervalPlot >> legendEntries [
	"Answer one entry per series, except those whose label is missing or starts with an underscore."

	^ (1 to: series size)
		  select: [ :index | self isShownLabel: (series at: index) label ]
		  thenCollect: [ :index | (series at: index) label asString -> (self newSwatchOf: index) ]
]

{ #category : 'accessing - style' }
MRDotIntervalPlot >> lineWidth: aNumber [
	"Set the thickness of the intervals, in points."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'axes' }
MRDotIntervalPlot >> managedTicksOn: anAxis [
	"Answer a tick at each category on my position axis, named by it."

	anAxis = self positionAxis ifFalse: [ ^ nil ].
	^ categories withIndexCollect: [ :each :index | index - 1 -> each asString ]
]

{ #category : 'accessing - style' }
MRDotIntervalPlot >> markerSize: aNumber [
	"Set the diameter of the dots, in points."

	markerSize := aNumber.
	self refresh
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> newBands [
	"Answer a band over each category at an even position (0, 2, 4...), half a category on each side of it."

	bandsShown ifFalse: [ ^ #(  ) ].
	^ (1 to: categories size by: 2) collect: [ :index |
		  (MRBandPatch axis: self positionAxis from: index - 1.5 to: index - 0.5)
			  plotter: self;
			  background: bandColor;
			  yourself ]
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> newDotOf: aSeries number: aSeriesIndex at: anIndex [
	"Answer the dot of the value of aSeries at anIndex, outlined in white so that it stands out from its interval."

	| dot |
	dot := MRMarkerPatch new
		       plotter: self;
		       dataset: aSeriesIndex;
		       index: anIndex;
		       amount: (aSeries valueAt: anIndex);
		       dataPoint: (self oriented: (aSeries valueAt: anIndex) @ (self positionOf: aSeriesIndex at: anIndex));
		       area: markerSize squared;
		       marker: MRMarker circle;
		       yourself.
	dot updateShape.
	self paintDot: dot series: aSeriesIndex.
	patchHandlers do: [ :each | self addHandler: each to: dot ].
	^ dot
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> newIntervalOf: aSeries number: aSeriesIndex at: anIndex [
	"Answer the line from the low to the high end of the interval of aSeries at anIndex."

	| position interval |
	position := self positionOf: aSeriesIndex at: anIndex.
	interval := MRPolygonPatch new
		            plotter: self;
		            dataset: aSeriesIndex;
		            closed: false;
		            dataVertices: {
			            (self oriented: (aSeries lowAt: anIndex) @ position).
			            (self oriented: (aSeries highAt: anIndex) @ position) };
		            yourself.
	interval
		background: Color transparent;
		border: (self strokeColor: (self colorOfSeries: aSeriesIndex) width: lineWidth style: #solid).
	patchHandlers do: [ :each | self addHandler: each to: interval ].
	^ interval
]

{ #category : 'private - computing' }
MRDotIntervalPlot >> newPatches [
	"Answer my bands, behind everything, then, for each series in turn, the interval then the dot of each category with a value."

	^ self newBands , ((series withIndexCollect: [ :each :seriesIndex |
		    ((1 to: categories size) reject: [ :index | (each valueAt: index) isNil ]) flatCollect: [ :index |
			    {
				    (self newIntervalOf: each number: seriesIndex at: index).
				    (self newDotOf: each number: seriesIndex at: index) } ] ]) flatCollect: [ :each | each ] as: Array)
]

{ #category : 'private - legend' }
MRDotIntervalPlot >> newSwatchOf: aSeriesIndex [
	"Answer a swatch of a short interval crossed by a dot, in the colors of the series at aSeriesIndex."

	| extent swatch dot side |
	extent := MRLine swatchExtent.
	swatch := BlElement new
		          extent: extent;
		          yourself.
	swatch addChild: (BlElement new
		 geometry: (BlLineGeometry from: 0 @ (extent y / 2) to: extent x @ (extent y / 2));
		 border: (self strokeColor: (self colorOfSeries: aSeriesIndex) width: lineWidth style: #solid);
		 extent: extent;
		 yourself).
	dot := MRMarkerPatch new
		       index: 1;
		       area: markerSize squared;
		       marker: MRMarker circle;
		       yourself.
	dot updateShape.
	self paintDot: dot series: aSeriesIndex.
	side := MRMarker circle extentWithSide: dot side.
	dot
		extent: side;
		position: extent - side / 2.
	swatch addChild: dot.
	^ swatch
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> oriented: aPoint [
	"Answer aPoint, given as (value @ position), in data coordinates: swapped for vertical plots."

	^ self isHorizontal
		  ifTrue: [ aPoint ]
		  ifFalse: [ aPoint y @ aPoint x ]
]

{ #category : 'private - style' }
MRDotIntervalPlot >> paintDot: aMarkerPatch series: aSeriesIndex [

	aMarkerPatch
		background: (self colorOfSeries: aSeriesIndex);
		border: (BlBorder paint: Color white width: self class pixelsPerPoint)
]

{ #category : 'axes' }
MRDotIntervalPlot >> positionAxis [
	"Answer the axis (#x or #y) along which my categories are placed."

	^ self isHorizontal
		  ifTrue: [ #y ]
		  ifFalse: [ #x ]
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> positionOf: aSeriesIndex at: anIndex [
	"Answer where the series at aSeriesIndex is drawn in the category at anIndex: the categories are at 0, 1, 2... and the series spread evenly over my width, centered on their category, the first one lowest."

	| slot |
	slot := width / series size.
	^ anIndex - 1 - (width / 2) + (slot * (aSeriesIndex - 0.5))
]

{ #category : 'axes' }
MRDotIntervalPlot >> requiredValuesOn: anAxis [
	"Answer room for half a category around the first and last ones on my position axis."

	(anAxis = self positionAxis and: [ categories isNotEmpty ]) ifFalse: [ ^ #(  ) ].
	^ {
		  -0.5.
		  (categories size - 0.5) }
]

{ #category : 'accessing - data' }
MRDotIntervalPlot >> series [

	^ series
]

{ #category : 'options' }
MRDotIntervalPlot >> showBands [
	"Shade every other category, from the first one, across the whole value axis, to guide the eye along the rows."

	bandsShown := true.
	self refresh
]

{ #category : 'accessing - options' }
MRDotIntervalPlot >> width [

	^ width
]

{ #category : 'accessing - options' }
MRDotIntervalPlot >> width: aNumber [
	"Set the part of its category over which the series are spread, between 0 and 1: 0 puts them on one line."

	width := aNumber.
	self refresh
]
