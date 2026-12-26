"
I test the line charts of `MRLinePlotlyExamples`: each test checks what makes its Plotly section, on the chart the example draws.
"
Class {
	#name : 'MRLinePlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testBasicDrawsTwoNamedLines [

	| chart |
	chart := MRLinePlotlyExamples basePlotlyBasic.
	self assert: chart plotters size equals: 2.
	self
		assert: (chart plotters flatCollect: [ :each | each legendEntries collect: [ :entry | entry key ] ] as: Array)
		equals: #( 'trace 0' 'trace 1' )
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testConnectedScatterJoinsTheYearsInOrderEvenWhenTheLineTurnsBack [

	| chart botswana |
	chart := MRLinePlotlyExamples basePlotlyConnectedScatter.
	self assert: (chart plotters collect: [ :each | each legendEntries first key ] as: Array) equals: #( 'Botswana' 'Canada' ).
	botswana := chart plotters first linePatch dataVertices.
	self assert: botswana size equals: 12.
	"From 1987 to 2002, life expectancy falls while GDP grows: the line goes back to the left."
	self assert: (botswana at: 8) equals: 63.622 @ 6205.88385.
	self assert: (botswana at: 11) equals: 46.634 @ 11003.60508.
	self assert: chart xLabel equals: 'lifeExp'.
	self assert: chart yLabel equals: 'gdpPercap'
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testConnectedScatterMarksEachPointOnItsLine [
	"Plotly draws a connected scatter with lines and markers: one line per country, its points marked, the data given once."

	| chart |
	chart := MRLinePlotlyExamples basePlotlyConnectedScatter.
	self assert: chart plotters size equals: 2.
	chart plotters do: [ :each | self assert: each markerPatches size equals: 12 ].
	self assert: chart legendLocation equals: #lowerRight
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testConnectedScatterWritesTheYearBelowRightOfEachPoint [

	| labels |
	labels := MRLinePlotlyExamples basePlotlyConnectedScatter plotters first annotations.
	self assert: labels size equals: 12.
	self assert: labels first text asString equals: '1952'.
	self assert: labels last text asString equals: '2007'.
	self assert: (labels at: 11) dataPoint equals: 46.634 @ 11003.60508.
	self assert: (labels collect: [ :each | each textPosition ] as: Set) equals: #( #bottomRight ) asSet
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testLabelledLinesMakesTheInternetThicker [

	| lines |
	lines := MRLinePlotlyExamples basePlotlyLabelledLines plotters.
	self assert: (lines collect: [ :each | each linePatch border width / self ppp ] as: Array) equals: #( 2 2 4 2 )
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testLineAndScatterMixesTheThreeModes [

	| lines |
	lines := MRLinePlotlyExamples basePlotlyLineAndScatter plotters.
	self assert: lines first linePatch isNil.
	self assert: lines first markerPatches size equals: 4.
	self assertEmpty: lines second markerPatches.
	self assert: lines second linePatch isNotNil.
	self assert: lines third linePatch isNotNil.
	self assert: lines third markerPatches size equals: 4
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testLineAndScatterStylingColorsTheMarkersAndWidensTheLine [

	| lines |
	lines := MRLinePlotlyExamples basePlotlyLineAndScatterStyling plotters.
	self assert: lines first markerPatches first background paint color equals: (Color
		 r: 219
		 g: 64
		 b: 82
		 range: 255).
	self assert: (lines second linePatch border width closeTo: 3 * self ppp)
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testLineDashDashesAllButTheSolidLines [

	| lines |
	lines := MRLinePlotlyExamples basePlotlyLineDash plotters.
	self
		assert: (lines collect: [ :each | each linePatch border style dashArray isEmpty ] as: Array)
		equals: #( true false true false )
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testStyledTemperaturesDrawsSixWideLines [

	| lines |
	lines := MRLinePlotlyExamples basePlotlyStyledTemperatures plotters.
	self assert: lines size equals: 6.
	lines do: [ :each | self assert: (each linePatch border width closeTo: 4 * self ppp) ]
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testStylingLinePlotHasAThickAndAThinLine [

	| lines |
	lines := MRLinePlotlyExamples basePlotlyStylingLinePlot plotters.
	self assert: (lines collect: [ :each | each linePatch border width / self ppp ] as: Array) equals: #( 3 1 )
]

{ #category : 'tests' }
MRLinePlotlyExamplesTest >> testTitlesNameTheGraphAndItsAxes [

	| chart |
	chart := MRLinePlotlyExamples basePlotlyTitles.
	self assert: chart title equals: 'Title of the Graph'.
	self assert: chart xLabel equals: 'x-axis title'.
	self assert: chart yLabel equals: 'y-axis title'
]
