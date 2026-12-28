"
I am a dot and interval plot, also called a forest plot: for each category, one dot per series (`MRDotIntervalSeries`) at its value, on a line from the low to the high end of its interval, such as a mean and its confidence interval. The dots of a category are spread across it so that the series can be compared side by side. Each dot is an `MRMarkerPatch` (a circle outlined in white by default) and each interval an `MRPolygonPatch`. A series added with `addSeries:values:` has no intervals: I am then a dot plot (`MRDotIntervalPlotPlotlyExamples`).

## Examples

```
MRDotIntervalPlot exampleBenchmarks.
MRDotIntervalPlot exampleVertical
```

## Design Rationale

- Seaborn's pointplot is not a class of its own: `MRDotIntervalPlot class>>pointsOf:by:` and `pointsOf:by:hue:` group observations by category, each series (`addSeries:samples:`) keeping its observations and taking their means as values and an `MRErrorInterval` around them as intervals (`errorInterval:`, `showConfidenceIntervals`, `showStandardDeviations`, `showStandardErrors`); `joinDots` joins the dots of each series with a line.
- I follow `MRBarPlot`: my class creates me with my categories (`MRDotIntervalPlot class>>categories:`), `addSeries:values:lows:highs:` adds each series and answers it, and what describes a measure (label, color, alpha) belongs to the series, what describes the layout (`width:`, `markerSize:`, `lineWidth:`, `beHorizontal` / `beVertical`) to me.
- Horizontal is my default, unlike `MRBarPlot`: the categories are often long names (benchmarks, studies), easier to read on the y axis.
- The series spread evenly over `width:` of their category, the first one lowest (leftmost when vertical), as the series of a grouped bar plot.
- With `width: 0` all the series of a category are on one line, as in Plotly's dot plots. It stays a setting rather than the default without intervals, so that adding a series never moves the others.
- `texts:` of a series writes a text by each of its dots, at my `textPosition:`, with an `MRPointLabel` per dot (my `annotations`).
- A nil value leaves its category empty for that series, so that missing measures need no other data.
- I draw no line at 0: my chart does (`MRChart>>showXZeroLine`, `MRChart>>showYZeroLine`).

## Usage

1. My class creates me, `addSeries:values:lows:highs:` adds the series, and `MRChart>>addPlotter:` gives me one color of its palette per series (`colorCount`).
2. My chart reads my `managedTicksOn:` (the categories at 0, 1, 2… on my position axis), my `requiredValuesOn:` (half a category of room around them) and my `legendEntries` (one per series with a label not starting with an underscore).

- I am mutable: each setter, mine or of a series, rebuilds my patches.
- Each dot knows its series (`dataset`), its category (`index`) and its value (`amount`), so that a handler given to `whenPatch:do:` can tell them apart.

## Implementation Notes

- `showBands` shades every other category with an `MRBandPatch`, which spans the value axis whatever its limits and does not widen it.

## Invariants and Assumptions

- Each series has one value per category, and one low and high per category or none; `addSeries:values:lows:highs:` checks it.
"
Class {
	#name : 'MRDotIntervalPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'categories',
		'series',
		'width',
		'markerSize',
		'lineWidth',
		'bandsShown',
		'bandColor',
		'textPosition',
		'isHorizontal',
		'errorInterval',
		'joinsDots'
	],
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'description' }
MRDotIntervalPlot class >> bandParametersOn: aBuilder baseExample: aMethod [
	"Describe the shaded bands behind every other category, their color shown on aMethod, a base example with bands."

	(aBuilder boolean: #bandsShown)
		label: 'Bands';
		option: true send: #showBands;
		option: false send: #hideBands;
		default: false;
		getter: #bandsShown;
		help: 'Shade every other category across the whole value axis.'.
	(aBuilder color: #bandColor:)
		showing: { Color paleBlue };
		baseExample: aMethod;
		help: 'Set the color of the shaded bands.'
]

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
MRDotIntervalPlot class >> baseLabeledBenchmarks [
	"The benchmarks of baseBenchmarks, the mean of the optimized series written above its dot."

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
		highs: #( -0.4 2.7 3 6.6 ).
	(plot
		 addSeries: 'optimized'
		 values: #( -2.3 -0.8 3 7 )
		 lows: #( -4.6 -0.8 -5.5 6.3 )
		 highs: #( 0 1.1 6.3 7.5 )) texts: #( '-2.3' '-0.8' '+3.0' '+7.0' ).
	^ plot
]

{ #category : 'base examples' }
MRDotIntervalPlot class >> baseSeabornTitanicAges [
	"The mean age of the Titanic passengers per class, of those who died and those who survived, with 95% confidence intervals: seaborn's pointplot(titanic, x='class', y='age', hue='alive')."

	<baseExample>
	| rows |
	rows := MRViolinPlotSeabornExamples titanicRows.
	^ self pointsOf: rows first by: rows second hue: rows third
]

{ #category : 'base examples' }
MRDotIntervalPlot class >> baseSeabornTitanicAgesDeviations [
	"The point plot of `baseSeabornTitanicAges` with one standard deviation around each mean, horizontal and without lines: seaborn's pointplot(..., errorbar='sd', linestyle='none', orient='h')."

	<baseExample>
	^ self baseSeabornTitanicAges
		  showStandardDeviations;
		  separateDots;
		  beHorizontal;
		  yourself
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
MRDotIntervalPlot class >> orientationParameterOn: aBuilder [
	"Describe the orientation of the categories."

	(aBuilder choice: #orientation)
		option: #horizontal send: #beHorizontal;
		option: #vertical send: #beVertical;
		default: #horizontal;
		help: 'Put the categories on the y axis and the values along the x axis, or the other way around.'
]

{ #category : 'description' }
MRDotIntervalPlot class >> ownParametersOn: aBuilder [
	"Describe my own settings, before those of every plotter; MRDumbbellPlot describes its own instead."

	self orientationParameterOn: aBuilder.
	self bandParametersOn: aBuilder baseExample: self class >> #baseShadedBenchmarks.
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
	(aBuilder boolean: #joinsDots)
		label: 'Join dots';
		option: true send: #joinDots;
		option: false send: #separateDots;
		default: false;
		baseExample: self class >> #baseSeabornTitanicAges;
		help: 'Join the dots of each series with a line, as a point plot.'.
	(aBuilder choice: #errorInterval)
		option: #confidence send: #showConfidenceIntervals;
		option: #deviation send: #showStandardDeviations;
		option: #error send: #showStandardErrors;
		default: #confidence;
		baseExample: self class >> #baseSeabornTitanicAges;
		help:
			'For series of observations: draw around each mean its 95% confidence interval, one standard deviation or one standard error.'.
	self textPositionParameterOn: aBuilder baseExample: self class >> #baseLabeledBenchmarks
]

{ #category : 'description' }
MRDotIntervalPlot class >> parametersOn: aBuilder [

	self ownParametersOn: aBuilder.
	super parametersOn: aBuilder
]

{ #category : 'description' }
MRDotIntervalPlot class >> partsSelector [
	"Answer the message answering my described parts, each with its own parameters."

	^ #series
]

{ #category : 'instance creation' }
MRDotIntervalPlot class >> pointsOf: someValues by: someLabels [
	"Answer a point plot: one category per distinct label of someLabels, in the order of their first occurrence, with the mean of the values of its rows and a 95% confidence interval around it, as seaborn's pointplot. someValues and someLabels have one element per row."

	^ self pointsOf: someValues by: someLabels hue: (Array new: someLabels size withAll: '')
]

{ #category : 'instance creation' }
MRDotIntervalPlot class >> pointsOf: someValues by: someLabels hue: otherLabels [
	"Answer a point plot of someValues by someLabels, with one series per distinct label of otherLabels, each joining the means of its rows in every category (seaborn's pointplot with hue)."

	| categories hues plot |
	(someValues size = someLabels size and: [ someLabels size = otherLabels size ]) ifFalse: [
		self error: 'The values, the labels and the hue labels must be as many' ].
	categories := someLabels asOrderedCollection removeDuplicates asArray.
	hues := otherLabels asOrderedCollection removeDuplicates asArray.
	plot := (self categories: categories)
		        beVertical;
		        joinDots;
		        width: (hues size > 1
			         ifTrue: [ 0.2 ]
			         ifFalse: [ 0 ]);
		        yourself.
	hues do: [ :hue |
		plot addSeries: hue samples: (categories collect: [ :category |
			 (1 to: someValues size)
				 select: [ :index | (someLabels at: index) = category and: [ (otherLabels at: index) = hue ] ]
				 thenCollect: [ :index | someValues at: index ] ]) ].
	^ plot
]

{ #category : 'accessing' }
MRDotIntervalPlot >> addSeries: aString samples: someSamples [
	"Add a series named aString summarizing the observations of each category (one collection of numbers per category, empty when it has none): its value is their mean, its interval the one of my error interval (a 95% confidence interval by default), and answer it."

	| newSeries |
	self checkSize: someSamples of: 'samples'.
	newSeries := MRDotIntervalSeries
		             plot: self
		             label: aString
		             values: #(  )
		             lows: #(  )
		             highs: #(  ).
	newSeries samples: someSamples summarizedBy: errorInterval.
	series add: newSeries.
	self refresh.
	^ newSeries
]

{ #category : 'accessing - data' }
MRDotIntervalPlot >> addSeries: aString values: valueNumbers [
	"Add a series named aString, with in each category a value drawn as a dot, without interval (a dot plot), and answer it (an `MRDotIntervalSeries`), to style it. A nil value leaves its category empty."

	^ self
		  addSeries: aString
		  values: valueNumbers
		  lows: #(  )
		  highs: #(  )
]

{ #category : 'accessing - data' }
MRDotIntervalPlot >> addSeries: aString values: valueNumbers lows: lowNumbers highs: highNumbers [
	"Add a series named aString, with in each category a value, drawn as a dot, and the low and high ends of its interval, and answer it (an `MRDotIntervalSeries`), to style it. A nil value leaves its category empty. Empty lows and highs draw no interval (see addSeries:values:)."

	| newSeries |
	self checkSize: valueNumbers of: 'values'.
	(lowNumbers isEmpty and: [ highNumbers isEmpty ]) ifFalse: [
		self checkSize: lowNumbers of: 'lows'.
		self checkSize: highNumbers of: 'highs' ].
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

{ #category : 'accessing' }
MRDotIntervalPlot >> annotations [
	"Answer the label of each dot whose series was given texts."

	^ (1 to: series size) flatCollect: [ :seriesIndex |
		  | aSeries indexes |
		  aSeries := series at: seriesIndex.
		  indexes := aSeries texts ifEmpty: [ #(  ) ] ifNotEmpty: [ self indexesWithValueOf: aSeries ].
		  self
			  labelsAt: (indexes collect: [ :index | self dataPointOf: seriesIndex at: index ])
			  texts: (indexes collect: [ :index | aSeries texts at: index ])
			  position: textPosition ]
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

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRDotIntervalPlot >> beVertical [
	"Place my categories along the x axis and my values along the y axis."

	isHorizontal := false.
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

{ #category : 'private - patches' }
MRDotIntervalPlot >> dataPointOf: aSeriesIndex at: anIndex [
	"Answer where the dot of the series at aSeriesIndex is in the category at anIndex, in data coordinates."

	^ self oriented: ((series at: aSeriesIndex) valueAt: anIndex) @ (self positionOf: aSeriesIndex at: anIndex)
]

{ #category : 'description' }
MRDotIntervalPlot >> describedParts [
	"Answer my series, each with parameters of its own."

	^ series
]

{ #category : 'accessing' }
MRDotIntervalPlot >> errorInterval [

	^ errorInterval
]

{ #category : 'configuring' }
MRDotIntervalPlot >> errorInterval: anErrorInterval [
	"Set the interval drawn around the mean of the series summarizing observations: an MRConfidenceInterval (the default, at 95%), an MRStandardDeviationInterval or an MRStandardErrorInterval."

	errorInterval := anErrorInterval.
	series do: [ :each | each hasSamples ifTrue: [ each summarizeBy: errorInterval ] ].
	self refresh
]

{ #category : 'options' }
MRDotIntervalPlot >> hideBands [
	"Draw no shaded bands behind my categories, the default."

	bandsShown := false.
	self refresh
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> indexesWithValueOf: aSeries [
	"Answer the indexes of the categories in which aSeries has a value."

	^ (1 to: categories size) reject: [ :index | (aSeries valueAt: index) isNil ]
]

{ #category : 'initialization' }
MRDotIntervalPlot >> initialize [

	super initialize.
	categories := #(  ).
	series := OrderedCollection new.
	width := 0.6.
	isHorizontal := true.
	markerSize := 8.
	lineWidth := 2.
	bandsShown := false.
	bandColor := Color black alpha: 0.12.
	textPosition := #topCenter.
	errorInterval := MRConfidenceInterval new.
	joinsDots := false
]

{ #category : 'initialization' }
MRDotIntervalPlot >> initializeCategories: aCollection [

	categories := aCollection asArray
]

{ #category : 'accessing - options' }
MRDotIntervalPlot >> isHorizontal [
	"Answer whether my categories are on the y axis, the default."

	^ isHorizontal
]

{ #category : 'private - legend' }
MRDotIntervalPlot >> isShownLabel: aString [

	^ aString isNotNil and: [ aString isNotEmpty and: [ aString first ~= $_ ] ]
]

{ #category : 'configuring' }
MRDotIntervalPlot >> joinDots [
	"Join the dots of each series, from category to category, with a line in its color (seaborn's pointplot)."

	joinsDots := true.
	self refresh
]

{ #category : 'testing' }
MRDotIntervalPlot >> joinsDots [

	^ joinsDots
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
	"Answer the dot of the value of aSeries at anIndex, drawn with its marker and outlined, in white by default, so that it stands out from its interval."

	| dot |
	dot := MRMarkerPatch new
		       plotter: self;
		       dataset: aSeriesIndex;
		       index: anIndex;
		       amount: (aSeries valueAt: anIndex);
		       dataPoint: (self dataPointOf: aSeriesIndex at: anIndex);
		       area: markerSize squared;
		       marker: aSeries marker;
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

{ #category : 'private - drawing' }
MRDotIntervalPlot >> newJoins [
	"Answer, when I join my dots, the line through the dots of each series with at least two values."

	joinsDots ifFalse: [ ^ #(  ) ].
	^ (series withIndexCollect: [ :each :seriesIndex | each -> seriesIndex ])
		  select: [ :pair | (self indexesWithValueOf: pair key) size >= 2 ]
		  thenCollect: [ :pair |
			  | join |
			  join := MRPolygonPatch new
				          plotter: self;
				          dataset: pair value;
				          closed: false;
				          dataVertices: ((self indexesWithValueOf: pair key) collect: [ :index | self dataPointOf: pair value at: index ]);
				          yourself.
			  join
				  background: Color transparent;
				  border: (self strokeColor: (self colorOfSeries: pair value) width: lineWidth style: #solid).
			  join ]
]

{ #category : 'private - drawing' }
MRDotIntervalPlot >> newPatches [
	"Answer my bands, behind everything, then my segments and the lines joining my dots, then, for each series in turn, the interval, when it has intervals, then the dot of each category with a value."

	^ self newBands , self newSegments , self newJoins , ((series withIndexCollect: [ :each :seriesIndex |
		    (self indexesWithValueOf: each) flatCollect: [ :index |
			    | dot |
			    dot := self newDotOf: each number: seriesIndex at: index.
			    each hasIntervals
				    ifTrue: [
					    {
						    (self newIntervalOf: each number: seriesIndex at: index).
						    dot } ]
				    ifFalse: [ { dot } ] ] ]) flatCollect: [ :each | each ] as: Array)
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> newSegments [
	"Answer the patches drawn between my bands and my series, none by default: MRDumbbellPlot joins the dots of each category with them."

	^ #(  )
]

{ #category : 'private - legend' }
MRDotIntervalPlot >> newSwatchOf: aSeriesIndex [
	"Answer a swatch of a dot, crossed by a short interval when the series at aSeriesIndex has intervals, in its colors."

	| extent swatch dot side aSeries |
	aSeries := series at: aSeriesIndex.
	extent := MRLinePlot swatchExtent.
	swatch := BlElement new
		          extent: extent;
		          yourself.
	aSeries hasIntervals ifTrue: [
		swatch addChild: (BlElement new
			 geometry: (BlLineGeometry from: 0 @ (extent y / 2) to: extent x @ (extent y / 2));
			 border: (self strokeColor: (self colorOfSeries: aSeriesIndex) width: lineWidth style: #solid);
			 extent: extent;
			 yourself) ].
	dot := MRMarkerPatch new
		       index: 1;
		       area: markerSize squared;
		       marker: aSeries marker;
		       yourself.
	dot updateShape.
	self paintDot: dot series: aSeriesIndex.
	side := aSeries marker extentWithSide: dot side.
	dot
		extent: side;
		position: extent - side / 2.
	swatch addChild: dot.
	^ swatch
]

{ #category : 'private - patches' }
MRDotIntervalPlot >> oriented: aPoint [
	"Answer aPoint, given as (value @ position), in data coordinates: swapped for vertical plots."

	^ isHorizontal
		  ifTrue: [ aPoint ]
		  ifFalse: [ aPoint y @ aPoint x ]
]

{ #category : 'private - style' }
MRDotIntervalPlot >> paintDot: aMarkerPatch series: aSeriesIndex [

	| aSeries |
	aSeries := series at: aSeriesIndex.
	aMarkerPatch
		background: (self colorOfSeries: aSeriesIndex);
		border: (BlBorder paint: aSeries markerEdgeColor width: aSeries markerEdgeWidth * self class pixelsPerPoint)
]

{ #category : 'axes' }
MRDotIntervalPlot >> positionAxis [
	"Answer the axis (#x or #y) along which my categories are placed."

	^ isHorizontal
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

{ #category : 'configuring' }
MRDotIntervalPlot >> separateDots [
	"Leave the dots of each series apart, the default."

	joinsDots := false.
	self refresh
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

{ #category : 'configuring' }
MRDotIntervalPlot >> showConfidenceIntervals [
	"Draw around each mean its 95% confidence interval, the default (see errorInterval:)."

	self errorInterval: MRConfidenceInterval new
]

{ #category : 'configuring' }
MRDotIntervalPlot >> showStandardDeviations [
	"Draw around each mean one standard deviation of the observations on each side (see errorInterval:)."

	self errorInterval: MRStandardDeviationInterval new
]

{ #category : 'configuring' }
MRDotIntervalPlot >> showStandardErrors [
	"Draw around each mean one standard error on each side (see errorInterval:)."

	self errorInterval: MRStandardErrorInterval new
]

{ #category : 'accessing - texts' }
MRDotIntervalPlot >> textPosition: aSymbol [
	"Write the texts of my series at this position around their dot: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition)."

	MRPointLabel checkPosition: aSymbol.
	textPosition := aSymbol.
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
