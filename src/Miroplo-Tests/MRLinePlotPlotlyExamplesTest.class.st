"
I test the line charts of `MRLinePlotPlotlyExamples`: each test checks what makes its Plotly section, on the chart the example draws.
"
Class {
	#name : 'MRLinePlotPlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testBasicDrawsTwoNamedLines [

	| chart |
	chart := MRLinePlotPlotlyExamples basePlotlyBasic.
	self assert: chart plotters size equals: 2.
	self
		assert: (chart plotters flatCollect: [ :each | each legendEntries collect: [ :entry | entry key ] ] as: Array)
		equals: #( 'trace 0' 'trace 1' )
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testConnectedScatterJoinsTheYearsInOrderEvenWhenTheLineTurnsBack [

	| chart botswana |
	chart := MRLinePlotPlotlyExamples basePlotlyConnectedScatter.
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
MRLinePlotPlotlyExamplesTest >> testConnectedScatterMarksEachPointOnItsLine [
	"Plotly draws a connected scatter with lines and markers: one line per country, its points marked, the data given once."

	| chart |
	chart := MRLinePlotPlotlyExamples basePlotlyConnectedScatter.
	self assert: chart plotters size equals: 2.
	chart plotters do: [ :each | self assert: each markerPatches size equals: 12 ].
	self assert: chart legendLocation equals: #lowerRight
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testConnectedScatterWritesTheYearBelowRightOfEachPoint [

	| labels |
	labels := MRLinePlotPlotlyExamples basePlotlyConnectedScatter plotters first annotations.
	self assert: labels size equals: 12.
	self assert: labels first text asString equals: '1952'.
	self assert: labels last text asString equals: '2007'.
	self assert: (labels at: 11) dataPoint equals: 46.634 @ 11003.60508.
	self assert: (labels collect: [ :each | each textPosition ] as: Set) equals: #( #bottomRight ) asSet
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testLabelledLinesMakesTheInternetThicker [

	| lines |
	lines := MRLinePlotPlotlyExamples basePlotlyLabelledLines plotters.
	self assert: (lines collect: [ :each | each linePatch border width / self ppp ] as: Array) equals: #( 2 2 4 2 )
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testLineAndScatterMixesTheThreeModes [

	| lines |
	lines := MRLinePlotPlotlyExamples basePlotlyLineAndScatter plotters.
	self assert: lines first linePatch isNil.
	self assert: lines first markerPatches size equals: 4.
	self assertEmpty: lines second markerPatches.
	self assert: lines second linePatch isNotNil.
	self assert: lines third linePatch isNotNil.
	self assert: lines third markerPatches size equals: 4
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testLineAndScatterStylingColorsTheMarkersAndWidensTheLine [

	| lines |
	lines := MRLinePlotPlotlyExamples basePlotlyLineAndScatterStyling plotters.
	self assert: lines first markerPatches first background paint color equals: (Color
		 r: 219
		 g: 64
		 b: 82
		 range: 255).
	self assert: (lines second linePatch border width closeTo: 3 * self ppp)
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testLineDashDashesAllButTheSolidLines [

	| lines |
	lines := MRLinePlotPlotlyExamples basePlotlyLineDash plotters.
	self
		assert: (lines collect: [ :each | each linePatch border style dashArray isEmpty ] as: Array)
		equals: #( true false true false )
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testStyledTemperaturesDrawsSixWideLines [

	| lines |
	lines := MRLinePlotPlotlyExamples basePlotlyStyledTemperatures plotters.
	self assert: lines size equals: 6.
	lines do: [ :each | self assert: (each linePatch border width closeTo: 4 * self ppp) ]
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testStylingLinePlotHasAThickAndAThinLine [

	| lines |
	lines := MRLinePlotPlotlyExamples basePlotlyStylingLinePlot plotters.
	self assert: (lines collect: [ :each | each linePatch border width / self ppp ] as: Array) equals: #( 3 1 )
]

{ #category : 'tests' }
MRLinePlotPlotlyExamplesTest >> testTitlesNameTheGraphAndItsAxes [

	| chart |
	chart := MRLinePlotPlotlyExamples basePlotlyTitles.
	self assert: chart title equals: 'Title of the Graph'.
	self assert: chart xLabel equals: 'x-axis title'.
	self assert: chart yLabel equals: 'y-axis title'
]
