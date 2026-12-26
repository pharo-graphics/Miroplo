"
I test the line charts of `MRLineSeabornExamples`: each test checks what makes its seaborn example, on the chart the example draws.
"
Class {
	#name : 'MRLineSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRLineSeabornExamplesTest >> linesOf: aChart [

	^ aChart plotters select: [ :each | each isKindOf: MRLine ]
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testDotsSizesWidensTheLinesWithTheCoherence [

	| widths |
	widths := (self linesOf: MRLineSeabornExamples baseSeabornDotsSizes) collect: [ :each |
		          each linePatch border width / MRPlotter pixelsPerPoint ].
	self assert: (widths first closeTo: 0.75).
	self assert: ((widths at: 6) closeTo: 3)
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testErrorBarsSpanTwoStandardErrors [

	| bars |
	bars := (self linesOf: MRLineSeabornExamples baseSeabornFmriErrorBars) select: [ :each | each isKindOf: MRErrorBar ].
	self assert: bars size equals: 2.
	self assert: bars first barPatches size equals: 19
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testFacetsDrawOneChartPerRegion [

	| figure |
	figure := MRLineSeabornExamples exampleFmriFacets.
	self assert: figure charts size equals: 2
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testFlightsByMonthDrawsAColoredLinePerMonth [

	| lines |
	lines := self linesOf: MRLineSeabornExamples baseSeabornFlightsByMonth.
	self assert: lines size equals: 12.
	self assert: (lines collect: [ :each | each linePatch border paint color ] as: Set) size equals: 12
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testFlightsOrientedOnYPutsTheYearsOnY [

	| line |
	line := (self linesOf: MRLineSeabornExamples baseSeabornFlightsOrientedOnY) first.
	self assert: (line points collect: [ :each | each y ] as: Array) equals: MRLineSeabornExamples flightsYears
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testMarkersMarkEachTimepoint [

	(self linesOf: MRLineSeabornExamples baseSeabornFmriMarkers) do: [ :each | self assert: each markerPatches size equals: 19 ]
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testMayFlightsDrawsOneLineOverTwelveYears [

	| lines |
	lines := self linesOf: MRLineSeabornExamples baseSeabornMayFlights.
	self assert: lines size equals: 1.
	self assert: lines first points size equals: 12
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testMeansLieInsideTheirBands [

	#( #baseSeabornFlightsMean #baseSeabornFmriByEvent #baseSeabornFmriRegionAndEvent ) do: [ :selector |
		| plotters |
		plotters := (MRLineSeabornExamples perform: selector) plotters.
		1 to: plotters size by: 2 do: [ :index |
			| band line |
			band := plotters at: index.
			line := plotters at: index + 1.
			line points withIndexDo: [ :point :pointIndex |
				self assert: ((band y1Values at: pointIndex) <= point y and: [ point y <= (band y2Values at: pointIndex) ]) ] ] ]
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testRandomWalkKeepsTheOrderOfItsPoints [

	| line |
	line := (self linesOf: MRLineSeabornExamples baseSeabornRandomWalk) first.
	self assert: line points size equals: 5000.
	self deny: (line points collect: [ :each | each x ] as: Array) isSorted
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testRegionAndEventDashesTheCueLines [

	| lines |
	lines := self linesOf: MRLineSeabornExamples baseSeabornFmriRegionAndEvent.
	self
		assert: (lines collect: [ :each | each linePatch border style dashArray isEmpty ] as: Array)
		equals: #( true false true false )
]

{ #category : 'tests' }
MRLineSeabornExamplesTest >> testSubjectsDrawsAThinLinePerSubjectAndEvent [

	| lines |
	lines := self linesOf: MRLineSeabornExamples baseSeabornFmriSubjects.
	self assert: lines size equals: 28.
	lines do: [ :each | self assert: each linePatch border width equals: MRPlotter pixelsPerPoint ]
]
