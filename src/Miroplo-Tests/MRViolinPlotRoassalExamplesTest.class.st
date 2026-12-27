"
I test the violin charts of `MRViolinPlotRoassalExamples`: each test checks what makes its Roassal example, on the chart the example draws.
"
Class {
	#name : 'MRViolinPlotRoassalExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRViolinPlotRoassalExamplesTest >> testColorsGoBeyondTheValues [

	| violins |
	violins := MRViolinPlotRoassalExamples baseRoassalColors plotters first.
	self assert: violins statistics first coordinates first < -5
]

{ #category : 'tests' }
MRViolinPlotRoassalExamplesTest >> testDaysAreThreeDodgedGroups [

	| plotters |
	plotters := MRViolinPlotRoassalExamples baseRoassalDays plotters.
	self assert: plotters size equals: 3.
	self assert: (plotters first managedTicksOn: #x) equals: {
		(1 -> 'Day 1').
		(2 -> 'Day 2').
		(3 -> 'Day 3') }.
	self assert: (plotters first drawnPositionAt: 1) < (plotters last drawnPositionAt: 1)
]

{ #category : 'tests' }
MRViolinPlotRoassalExamplesTest >> testStyledBordersOutlineEachViolinInItsColor [

	| violins |
	violins := MRViolinPlotRoassalExamples baseRoassalStyledBorders plotters first.
	self assert: ((violins parts at: #bodies) collect: [ :each | each border paint color ]) asArray equals: {
		Color red.
		Color orange.
		Color green }
]
