"
I test the line charts of `MRLinePlotSeabornExamples`: each test checks what makes its seaborn example, on the chart the example draws.
"
Class {
	#name : 'MRLinePlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> linesOf: aChart [

	^ aChart plotters select: [ :each | each isKindOf: MRLinePlot ]
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testDotsSizesWidensTheLinesWithTheCoherence [

	| widths |
	widths := (self linesOf: MRLinePlotSeabornExamples baseSeabornDotsSizes) collect: [ :each |
		          each linePatch border width / MRPlotter pixelsPerPoint ].
	self assert: (widths first closeTo: 0.75).
	self assert: ((widths at: 6) closeTo: 3)
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testErrorBarsSpanTwoStandardErrors [

	| bars |
	bars := (self linesOf: MRLinePlotSeabornExamples baseSeabornFmriErrorBars) select: [ :each | each isKindOf: MRErrorBarPlot ].
	self assert: bars size equals: 2.
	self assert: bars first barPatches size equals: 19
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testFacetsDrawOneChartPerRegion [

	| figure |
	figure := MRLinePlotSeabornExamples exampleFmriFacets.
	self assert: figure charts size equals: 2
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testFlightsByMonthDrawsAColoredLinePerMonth [

	| lines |
	lines := self linesOf: MRLinePlotSeabornExamples baseSeabornFlightsByMonth.
	self assert: lines size equals: 12.
	self assert: (lines collect: [ :each | each linePatch border paint color ] as: Set) size equals: 12
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testFlightsOrientedOnYPutsTheYearsOnY [

	| line |
	line := (self linesOf: MRLinePlotSeabornExamples baseSeabornFlightsOrientedOnY) first.
	self assert: (line points collect: [ :each | each y ] as: Array) equals: MRLinePlotSeabornExamples flightsYears
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testMarkersMarkEachTimepoint [

	(self linesOf: MRLinePlotSeabornExamples baseSeabornFmriMarkers) do: [ :each | self assert: each markerPatches size equals: 19 ]
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testMayFlightsDrawsOneLineOverTwelveYears [

	| lines |
	lines := self linesOf: MRLinePlotSeabornExamples baseSeabornMayFlights.
	self assert: lines size equals: 1.
	self assert: lines first points size equals: 12
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testMeansLieInsideTheirBands [

	#( #baseSeabornFlightsMean #baseSeabornFmriByEvent #baseSeabornFmriRegionAndEvent ) do: [ :selector |
		| plotters |
		plotters := (MRLinePlotSeabornExamples perform: selector) plotters.
		1 to: plotters size by: 2 do: [ :index |
			| band line |
			band := plotters at: index.
			line := plotters at: index + 1.
			line points withIndexDo: [ :point :pointIndex |
				self assert: ((band y1Values at: pointIndex) <= point y and: [ point y <= (band y2Values at: pointIndex) ]) ] ] ]
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testRandomWalkKeepsTheOrderOfItsPoints [

	| line |
	line := (self linesOf: MRLinePlotSeabornExamples baseSeabornRandomWalk) first.
	self assert: line points size equals: 5000.
	self deny: (line points collect: [ :each | each x ] as: Array) isSorted
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testRegionAndEventDashesTheCueLines [

	| lines |
	lines := self linesOf: MRLinePlotSeabornExamples baseSeabornFmriRegionAndEvent.
	self
		assert: (lines collect: [ :each | each linePatch border style dashArray isEmpty ] as: Array)
		equals: #( true false true false )
]

{ #category : 'tests' }
MRLinePlotSeabornExamplesTest >> testSubjectsDrawsAThinLinePerSubjectAndEvent [

	| lines |
	lines := self linesOf: MRLinePlotSeabornExamples baseSeabornFmriSubjects.
	self assert: lines size equals: 28.
	lines do: [ :each | self assert: each linePatch border width equals: MRPlotter pixelsPerPoint ]
]
