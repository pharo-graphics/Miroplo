"
I test `MRDumbbellPlot`: its segments and their gradient, the values and series names written by the dots. What it inherits (categories, bands, orientation, markers) is covered by `MRDotIntervalPlotTest`.
"
Class {
	#name : 'MRDumbbellPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'helpers' }
MRDumbbellPlotTest >> labelsOf: aPlot [

	^ aPlot annotations collect: [ :each | each text asString -> each textPosition ] as: Array
]

{ #category : 'helpers' }
MRDumbbellPlotTest >> plot [
	"Women below men in a, above them in b."

	| plot |
	plot := MRDumbbellPlot categories: #( 'a' 'b' ).
	(plot addSeries: 'Women' values: #( 21 40 )) color: Color orange.
	(plot addSeries: 'Men' values: #( 34 30 )) color: Color green.
	^ plot
]

{ #category : 'helpers' }
MRDumbbellPlotTest >> segmentsOf: aPlot [

	^ aPlot patches select: [ :each | each isKindOf: MRPolygonPatch ]
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testCategoryWithOneValueHasNoSegment [

	| plot |
	plot := MRDumbbellPlot categories: #( 'a' ).
	plot addSeries: 'Women' values: #( 21 ).
	plot addSeries: 'Men' values: #( nil ).
	self assertEmpty: (self segmentsOf: plot)
]

{ #category : 'tests - description' }
MRDumbbellPlotTest >> testDumbbellDescribesItsSegmentsAndLabels [

	self
		assertCollection: (MRDumbbellPlot parameters collect: [ :each | each name ])
		includesAll: #( #segmentWidth: #valuesShown #seriesNamesShown ).
	self deny: ((MRDumbbellPlot parameters collect: [ :each | each name ]) includes: #lineWidth:)
]

{ #category : 'tests - description' }
MRDumbbellPlotTest >> testDumbbellHasItsOwnBaseExample [

	self assert: MRDumbbellPlot defaultBaseExample selector equals: #baseEducationLevels
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testHiddenValuesDoNotWidenTheValueAxis [

	self assertEmpty: (self plot requiredValuesOn: #x)
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testHideValuesRemovesThem [

	| plot |
	plot := self plot.
	plot
		showValues;
		hideValues.
	self assertEmpty: plot annotations
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testSegmentGradientGoesFromTheColorOfTheLowestToTheHighestValue [

	| segments |
	segments := self segmentsOf: self plot.
	self assert: (segments first border paint stops collect: [ :each | each value ] as: Array) equals: {
		(Color orange alpha: 0.5).
		(Color green alpha: 0.5) }.
	self assert: (segments last border paint stops collect: [ :each | each value ] as: Array) equals: {
		(Color green alpha: 0.5).
		(Color orange alpha: 0.5) }
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testSegmentJoinsTheLowestAndHighestValueOfEachCategory [

	self assert: ((self segmentsOf: self plot) collect: [ :each | each dataVertices ] as: Array) equals: {
		{
			(21 @ 0).
			(34 @ 0) }.
		{
			(30 @ 1).
			(40 @ 1) } }
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testSegmentWidthIsInPoints [

	| plot |
	plot := self plot.
	plot segmentWidth: 4.
	self assert: (self segmentsOf: plot) first border width equals: 4 * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testSegmentsAreDrawnBehindTheDots [

	| plot patches |
	plot := self plot.
	patches := plot patches.
	self assert: (patches first: 2) asArray equals: (self segmentsOf: plot) asArray.
	(patches allButFirst: 2) do: [ :each | self assert: (each isKindOf: MRMarkerPatch) ]
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testSeriesNamesAreWrittenBeyondTheValues [

	| plot |
	plot := self plot.
	plot
		showValues;
		showSeriesNames.
	self assert: ((self labelsOf: plot) collect: [ :each | each key ]) equals: #( '21' '40   Women' '34' 'Men   30' )
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testSeriesShareTheLineOfTheirCategory [

	self assert: MRDumbbellPlot new width equals: 0
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testShowSeriesNamesWritesThemOnTheTopRowOnly [

	| plot |
	plot := self plot.
	plot showSeriesNames.
	self assert: (self labelsOf: plot) equals: {
		('Women' -> #middleRight).
		('Men' -> #middleLeft) }.
	self assert: (plot annotations collect: [ :each | each dataPoint ] as: Array) equals: {
		(40 @ 1).
		(30 @ 1) }
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testShowValuesWritesEachValueOnTheOuterSide [

	| plot |
	plot := self plot.
	plot showValues.
	self assert: (self labelsOf: plot) equals: {
		('21' -> #middleLeft).
		('40' -> #middleRight).
		('34' -> #middleRight).
		('30' -> #middleLeft) }
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testShownValuesWidenTheValueAxis [

	| plot |
	plot := self plot.
	plot showValues.
	self assert: (plot requiredValuesOn: #x) equals: {
		(21 - (19 * 0.15)).
		(40 + (19 * 0.15)) }
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testValueFormatFormatsTheValues [

	| plot |
	plot := self plot.
	plot
		showValues;
		valueFormat: [ :value | value printString , ' k' ].
	self assert: (self labelsOf: plot) first key equals: '21 k'
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testValuesAreHiddenByDefault [

	self assertEmpty: self plot annotations
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testValuesAreWrittenInTheColorOfTheirSeries [

	| plot label |
	plot := self plot.
	plot showValues.
	label := plot annotations first.
	self
		assert: ((label text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint
		equals: Color orange
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testValuesClearTheirDot [

	| plot |
	plot := self plot.
	plot
		markerSize: 10;
		showValues.
	self assert: plot annotations first spacing equals: 8 * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRDumbbellPlotTest >> testVerticalSegmentsGoAlongY [

	| plot |
	plot := self plot.
	plot beVertical.
	self assert: (self segmentsOf: plot) first dataVertices equals: {
		(0 @ 21).
		(0 @ 34) }
]

{ #category : 'tests - values' }
MRDumbbellPlotTest >> testVerticalValuesAreBelowAndAbove [

	| plot |
	plot := self plot.
	plot
		beVertical;
		showValues.
	self
		assert: ((self labelsOf: plot) collect: [ :each | each value ])
		equals: #( #bottomCenter #topCenter #topCenter #bottomCenter )
]
