"
I test the filled area charts of `MRFillBetweenPlotPlotlyExamples`: each test checks what makes its Plotly section, on the chart the example draws.
"
Class {
	#name : 'MRFillBetweenPlotPlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRFillBetweenPlotPlotlyExamplesTest >> fillsOf: aChart [

	^ aChart plotters select: [ :each | each isKindOf: MRFillBetweenPlot ]
]

{ #category : 'tests' }
MRFillBetweenPlotPlotlyExamplesTest >> testBasicOverlaidFillsTheSecondTraceDownToTheFirst [

	| chart fills |
	chart := MRFillBetweenPlotPlotlyExamples basePlotlyBasicOverlaid.
	fills := self fillsOf: chart.
	self assert: fills size equals: 2.
	self assert: fills first y2Values equals: 0.
	self assert: fills second y2Values equals: fills first y1Values.
	self assert: (chart plotters count: [ :each | each isKindOf: MRLinePlot ]) equals: 2
]

{ #category : 'tests' }
MRFillBetweenPlotPlotlyExamplesTest >> testGradientFillFillsBetweenTheTwoDarkBlueLines [

	| chart |
	chart := MRFillBetweenPlotPlotlyExamples basePlotlyGradientFill.
	self assert: (self fillsOf: chart) size equals: 1.
	self assert: chart plotters size equals: 3
]

{ #category : 'tests' }
MRFillBetweenPlotPlotlyExamplesTest >> testInteriorFillingFillsBetweenTheTwoIndigoLines [

	| chart fill |
	chart := MRFillBetweenPlotPlotlyExamples basePlotlyInteriorFilling.
	fill := (self fillsOf: chart) first.
	self assert: fill y1Values equals: #( 1 6 2 6 ).
	self assert: fill y2Values equals: #( 3 4 8 3 ).
	chart plotters do: [ :each |
		(each isKindOf: MRLinePlot) ifTrue: [
			self assert: each linePatch border paint color equals: (Color
				 r: 75
				 g: 0
				 b: 130
				 range: 255) ] ]
]

{ #category : 'tests' }
MRFillBetweenPlotPlotlyExamplesTest >> testOverlaidWithoutBoundaryLinesDrawsOnlyTheFills [

	| chart |
	chart := MRFillBetweenPlotPlotlyExamples basePlotlyOverlaidWithoutBoundaryLines.
	self assert: chart plotters size equals: 2.
	(self fillsOf: chart) do: [ :each | self assert: each patches first border width isZero ]
]

{ #category : 'tests' }
MRFillBetweenPlotPlotlyExamplesTest >> testSelectHoverPointsDrawsTwoPeaksInFixedLimits [

	| chart |
	chart := MRFillBetweenPlotPlotlyExamples basePlotlySelectHoverPoints.
	self assert: (self fillsOf: chart) size equals: 2.
	self assert: chart title equals: 'hover on points or fill'.
	self assert: chart xLimits asArray equals: #( 0 5.2 ).
	self assert: chart yLimits asArray equals: #( 0 3 )
]
