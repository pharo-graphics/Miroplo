"
I test the band charts of `MRFillBetweenSeabornExamples`: each test checks what makes its seaborn example, on the chart the example draws.
"
Class {
	#name : 'MRFillBetweenSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRFillBetweenSeabornExamplesTest >> testFmriEstimateDrawsTheMeanInsideItsInterval [

	| plotters band line |
	plotters := MRFillBetweenSeabornExamples baseSeabornFmriEstimate plotters.
	self assert: plotters size equals: 4.
	band := plotters first.
	line := plotters second.
	1 to: 19 do: [ :index |
		self assert:
			((band y1Values at: index) <= (line points at: index) y and: [ (line points at: index) y <= (band y2Values at: index) ]) ]
]

{ #category : 'tests' }
MRFillBetweenSeabornExamplesTest >> testFmriFullExtentCoversEverySubject [

	| plotters bands |
	plotters := MRFillBetweenSeabornExamples baseSeabornFmriFullExtent plotters.
	bands := plotters select: [ :each | each isKindOf: MRFillBetween ].
	self assert: bands size equals: 2.
	self assert: plotters size equals: 30
]

{ #category : 'tests' }
MRFillBetweenSeabornExamplesTest >> testSeaIceIsAFaintRibbonWithoutEdges [

	| fill polygon |
	fill := MRFillBetweenSeabornExamples baseSeabornSeaIce plotters first.
	self assert: fill xValues size equals: 365.
	polygon := fill patches first.
	self assert: (polygon background paint color alpha closeTo: 0.2 precision: 0.01).
	self assert: polygon border width isZero
]

{ #category : 'tests' }
MRFillBetweenSeabornExamplesTest >> testSeaIceWithEdgesHasOpaqueEdgesOnAHalfTransparentFill [

	| polygon |
	polygon := MRFillBetweenSeabornExamples baseSeabornSeaIceWithEdges plotters first patches first.
	self assert: (polygon background paint color alpha closeTo: 0.5 precision: 0.01).
	self assert: polygon border paint color alpha equals: 1.
	self assert: polygon border width equals: 2 * MRPlotter pixelsPerPoint
]
