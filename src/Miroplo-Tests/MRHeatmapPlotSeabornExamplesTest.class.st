"
I test the charts of `MRHeatmapPlotSeabornExamples`: the drawing of each is checked by `MRHeatmapPlotSmokeTest`, I check what they show.
"
Class {
	#name : 'MRHeatmapPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Heatmap',
	#package : 'Miroplo-Tests',
	#tag : 'Heatmap'
}

{ #category : 'tests' }
MRHeatmapPlotSeabornExamplesTest >> testFlightsAnnotatedWriteThePassengers [

	| heatmap |
	heatmap := MRHeatmapPlotSeabornExamples baseSeabornFlightsAnnotated plotters first.
	self assert: heatmap patches first label text asString equals: '112'.
	self assert: heatmap patches first border paint color equals: Color white
]

{ #category : 'tests' }
MRHeatmapPlotSeabornExamplesTest >> testFlightsCenteredPutJanuary1955InTheMiddle [

	self assert: (MRHeatmapPlotSeabornExamples baseSeabornFlightsCentered plotters first colorScale fractionOf: 242) equals: 1 / 2
]

{ #category : 'tests' }
MRHeatmapPlotSeabornExamplesTest >> testFlightsHaveOneRowPerMonthAndOneColumnPerYear [

	| heatmap |
	heatmap := MRHeatmapPlotSeabornExamples baseSeabornFlights plotters first.
	self assert: heatmap rowCount equals: 12.
	self assert: heatmap columnCount equals: 12.
	self assert: (heatmap amountAtRow: 7 column: 12) equals: 622
]

{ #category : 'tests' }
MRHeatmapPlotSeabornExamplesTest >> testFlightsSquareHaveSquareCells [

	| chart |
	chart := MRHeatmapPlotSeabornExamples baseSeabornFlightsSquare.
	chart asForm.
	self assert: (chart plotBounds width closeTo: chart plotBounds height precision: 0.5)
]
