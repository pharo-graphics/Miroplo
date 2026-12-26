"
I am a dumbbell plot: for each category, the dots of two (or more) series on one line, joined by a thick segment from the lowest value to the highest one, painted with a gradient between the colors of the series at its ends. I compare two measures per category, such as the values of women and men at each education level.

## Examples

```
MRDumbbellPlot exampleEducationLevels
```

## Design Rationale

- I am a `MRDotIntervalPlot` whose series have no intervals (`addSeries:values:`): I keep its categories, series, markers, orientation, bands and texts, and add my segments through its `newSegments` hook, drawn after the bands and before the dots. My `width` is 0, so that the dots of a category are on one line.
- A segment is an open `MRPolygonPatch` whose border is a `BlLinearGradientPaint`. Its colors are those of the series at its ends, half transparent (`segmentAlpha`), so the dots stand out. A Bloc gradient is laid in the coordinates of its element, so the segment lays it from its low end to its high end each time its element is laid out (`layGradient:along:`): left to right, or bottom to top when vertical.
- `showValues` writes each value in the color of its series on the outer side of its category: before the lowest value, after the others (above and below when vertical), `markerSize / 2 + 3` points from the center of the dot to clear it (`MRPointLabel>>distance:`). `valueFormat:` formats the values, as `MRBarPlot>>valueFormat:`.
- `showSeriesNames` names each series once, on the top row (my last category), beyond its value, instead of a legend: the name and the value are one `MRPointLabel`, so they never overlap.

## Usage

1. `MRDotIntervalPlot class>>categories:` creates me, `addSeries:values:` adds each series and answers it to style it, and `MRChart>>addPlotter:` adds me to a chart, as `MRDumbbellPlot class>>exampleEducationLevels` does; see `MRDotIntervalPlot` for the rest.
2. My chart reads my `annotations`: the texts of my series, then my values and series names.

- I am mutable: each setter rebuilds my patches and labels.

## Invariants and Assumptions

- A category with fewer than two values has no segment.
"
Class {
	#name : 'MRDumbbellPlot',
	#superclass : 'MRDotIntervalPlot',
	#instVars : [
		'segmentWidth',
		'valuesShown',
		'valueFormat',
		'seriesNamesShown'
	],
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'base examples' }
MRDumbbellPlot class >> baseEducationLevels [
	"A dumbbell plot of the values of women and men at eight education levels, the lowest level on the top row, each value written on the outer side of its dot and the series named on the top row instead of a legend, after a Plotly chart."

	<baseExample>
	| plot |
	plot := MRDumbbellPlot categories: #( 'Doctorate Degree' 'Master''s Degree' 'Bachelor''s Degree' 'Associate Degree' 'Some college, no degree' 'High School' '9th 12th (no degree)' 'Less Than 9th Grade' ).
	(plot addSeries: 'Women' values: #( 91 69 54 38 35 29 22 21 ))
		color: (Color r: 211 g: 84 b: 0 range: 255).
	(plot addSeries: 'Men' values: #( 151 99 84 56 53 47 37 34 ))
		color: (Color r: 31 g: 112 b: 101 range: 255).
	plot
		showValues;
		showSeriesNames.
	^ plot
]

{ #category : 'base examples' }
MRDumbbellPlot class >> baseShadedEducationLevels [
	"The education levels of baseEducationLevels with every other level shaded."

	<baseExample>
	^ self baseEducationLevels
		  showBands;
		  yourself
]

{ #category : 'examples' }
MRDumbbellPlot class >> exampleEducationLevels [
	"Show the dumbbell plot of the education levels in a chart, with room on the left for the name of the first series."

	<example>
	^ MRChart new
		  addPlotter: self instanceEducationLevels;
		  xLimits: #( 0 165 );
		  yourself
]

{ #category : 'instances' }
MRDumbbellPlot class >> instanceEducationLevels [
	"Answer the dumbbell plot of the education levels, with its values and series names."

	<sampleInstance>
	^ self baseEducationLevels
]

{ #category : 'description' }
MRDumbbellPlot class >> ownParametersOn: aBuilder [
	"Describe my own settings: those of a dot plot without intervals, then my segments, values and series names."

	self orientationParameterOn: aBuilder.
	self bandParametersOn: aBuilder baseExample: self class >> #baseShadedEducationLevels.
	(aBuilder number: #markerSize:)
		default: 10;
		minimum: 1;
		showing: #( 6 14 ).
	(aBuilder number: #segmentWidth:)
		default: 6;
		minimum: 0;
		maximum: 20;
		step: 1;
		showing: #( 2 12 );
		help: 'Set the width of the segments joining the dots of a category, in points.'.
	(aBuilder boolean: #valuesShown)
		label: 'Values';
		option: true send: #showValues;
		option: false send: #hideValues;
		default: true;
		getter: #valuesShown;
		help: 'Write each value next to its dot, on the outer side of its category.'.
	(aBuilder boolean: #seriesNamesShown)
		label: 'Series names';
		option: true send: #showSeriesNames;
		option: false send: #hideSeriesNames;
		default: true;
		getter: #seriesNamesShown;
		help: 'Write the name of each series on the top row, instead of a legend.'
]

{ #category : 'accessing' }
MRDumbbellPlot >> annotations [
	"Answer the texts of my series, then, when shown, my values and the names of my series, each next to its dot on the outer side of its category."

	^ super annotations , ((valuesShown or: [ seriesNamesShown ])
		   ifTrue: [ self valueLabels ]
		   ifFalse: [ #(  ) ])
]

{ #category : 'options' }
MRDumbbellPlot >> hideSeriesNames [
	"Stop writing the names of the series on the top row (see showSeriesNames)."

	seriesNamesShown := false.
	self refresh
]

{ #category : 'options' }
MRDumbbellPlot >> hideValues [
	"Stop writing the values next to the dots (see showValues)."

	valuesShown := false.
	self refresh
]

{ #category : 'initialization' }
MRDumbbellPlot >> initialize [

	super initialize.
	width := 0.
	markerSize := 10.
	segmentWidth := 6.
	valuesShown := false.
	seriesNamesShown := false.
	valueFormat := [ :value | value printString ]
]

{ #category : 'private - labels' }
MRDumbbellPlot >> labelOf: aSeriesIndex at: anIndex [
	"Answer the label of the dot of the series at aSeriesIndex in the category at anIndex, in the color of the series, clear of the dot, or nil when it shows nothing: its value when shown, and its series name on the top row when shown, beyond the value."

	| low name value text |
	low := (self seriesIndexesWithValueAt: anIndex) first = aSeriesIndex.
	name := (seriesNamesShown and: [ anIndex = categories size ]) ifTrue: [ (series at: aSeriesIndex) label asString ].
	value := valuesShown ifTrue: [ valueFormat value: ((series at: aSeriesIndex) valueAt: anIndex) ].
	text := {
		        name.
		        value } reject: [ :each | each isNil ].
	text ifEmpty: [ ^ nil ].
	low ifFalse: [ text := text reversed ].
	^ (MRPointLabel
		   text: ((text joinUsing: '   ') asRopedText foreground: (self colorOfSeries: aSeriesIndex))
		   at: (self dataPointOf: aSeriesIndex at: anIndex)
		   position: (self outerPositionOfLow: low))
		  distance: markerSize / 2 + 3;
		  yourself
]

{ #category : 'private - patches' }
MRDumbbellPlot >> layGradient: aGradient along: aSegment [
	"Lay aGradient from the low end of aSegment to its high end: left to right, or bottom to top when vertical."

	self isHorizontal
		ifTrue: [
			aGradient
				start: 0 @ 0;
				end: aSegment width @ 0 ]
		ifFalse: [
			aGradient
				start: 0 @ aSegment height;
				end: 0 @ 0 ].
	aSegment invalidate
]

{ #category : 'private - patches' }
MRDumbbellPlot >> newSegmentAt: anIndex [
	"Answer the segment of the category at anIndex, painted with a gradient from the color of its lowest value to the one of its highest value, lighter than the dots. The gradient is laid along the segment once its element has its size."

	| ends low high segment gradient |
	ends := self seriesIndexesWithValueAt: anIndex.
	low := ends first.
	high := ends last.
	gradient := BlLinearGradientPaint new
		            stops: {
			            (0 -> ((self colorOfSeries: low) alpha: self segmentAlpha)).
			            (1 -> ((self colorOfSeries: high) alpha: self segmentAlpha)) };
		            yourself.
	segment := MRPolygonPatch new
		           plotter: self;
		           closed: false;
		           dataVertices: {
			           (self oriented: ((series at: low) valueAt: anIndex) @ (anIndex - 1)).
			           (self oriented: ((series at: high) valueAt: anIndex) @ (anIndex - 1)) };
		           yourself.
	segment
		background: Color transparent;
		border: (BlBorder paint: gradient width: segmentWidth * self class pixelsPerPoint).
	segment whenLayoutedDo: [ self layGradient: gradient along: segment ].
	patchHandlers do: [ :each | self addHandler: each to: segment ].
	^ segment
]

{ #category : 'private - patches' }
MRDumbbellPlot >> newSegments [
	"Answer the segment of each category with at least two values, from its lowest value to its highest one."

	^ (1 to: categories size)
		  select: [ :index | (self seriesIndexesWithValueAt: index) size >= 2 ]
		  thenCollect: [ :index | self newSegmentAt: index ]
]

{ #category : 'private - labels' }
MRDumbbellPlot >> outerPositionOfLow: aBoolean [
	"Answer where a label is written around its dot: before it on the value axis for the lowest value of its category (aBoolean true), after it otherwise."

	self isHorizontal ifTrue: [
		^ aBoolean
			  ifTrue: [ #middleLeft ]
			  ifFalse: [ #middleRight ] ].
	^ aBoolean
		  ifTrue: [ #bottomCenter ]
		  ifFalse: [ #topCenter ]
]

{ #category : 'axes' }
MRDumbbellPlot >> requiredValuesOn: anAxis [
	"Answer, besides the room for my categories, room for my values and series names on my value axis when they are shown: 15% of the range of my values on each side, as Plotly widens its axes for texts, since the plot area clips what overflows it."

	| values range |
	anAxis = self positionAxis ifTrue: [ ^ super requiredValuesOn: anAxis ].
	(valuesShown or: [ seriesNamesShown ]) ifFalse: [ ^ #(  ) ].
	values := series flatCollect: [ :each | each values reject: [ :value | value isNil ] ].
	values ifEmpty: [ ^ #(  ) ].
	range := values max - values min.
	^ {
		  (values min - (range * 0.15)).
		  (values max + (range * 0.15)) }
]

{ #category : 'accessing - style' }
MRDumbbellPlot >> segmentAlpha [
	"Answer the opacity of the colors of the segments, lighter than their dots."

	^ 0.5
]

{ #category : 'accessing - style' }
MRDumbbellPlot >> segmentWidth: aNumber [
	"Set the width of the segments joining the dots of a category, in points (6 by default)."

	segmentWidth := aNumber.
	self refresh
]

{ #category : 'private - patches' }
MRDumbbellPlot >> seriesIndexesWithValueAt: anIndex [
	"Answer the indexes of the series having a value in the category at anIndex, from the lowest value to the highest."

	^ ((1 to: series size) reject: [ :seriesIndex | ((series at: seriesIndex) valueAt: anIndex) isNil ]) asSortedCollection: [
		  :first
		  :second | ((series at: first) valueAt: anIndex) <= ((series at: second) valueAt: anIndex) ]
]

{ #category : 'accessing' }
MRDumbbellPlot >> seriesNamesShown [

	^ seriesNamesShown
]

{ #category : 'options' }
MRDumbbellPlot >> showSeriesNames [
	"Write the name of each series once, on the top row (my last category), on the outer side of its dot, beyond its value: in place of a legend."

	seriesNamesShown := true.
	self refresh
]

{ #category : 'options' }
MRDumbbellPlot >> showValues [
	"Write each value next to its dot, in the color of its series, on the outer side: before the lowest value of its category, after the highest one."

	valuesShown := true.
	self refresh
]

{ #category : 'accessing - style' }
MRDumbbellPlot >> valueFormat: aBlock [
	"Write each value as aBlock answers it for the value (printString by default)."

	valueFormat := aBlock.
	self refresh
]

{ #category : 'private - labels' }
MRDumbbellPlot >> valueLabels [
	"Answer, for each series in turn, the label of each of its dots that shows its value or its name."

	^ (1 to: series size) flatCollect: [ :seriesIndex |
		  ((self indexesWithValueOf: (series at: seriesIndex))
			   collect: [ :index | self labelOf: seriesIndex at: index ]
			   thenReject: [ :each | each isNil ]) asArray ]
]

{ #category : 'accessing' }
MRDumbbellPlot >> valuesShown [

	^ valuesShown
]
