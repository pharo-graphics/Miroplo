"
I test the violin charts of `MRViolinPlotSeabornExamples`: each test checks what makes its seaborn example, on the chart the example draws.
"
Class {
	#name : 'MRViolinPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRViolinPlotSeabornExamplesTest >> testTitanicAgeByClassIsHorizontalWithInnerBoxes [

	| violins |
	violins := MRViolinPlotSeabornExamples baseSeabornTitanicAgeByClass plotters first.
	self assert: violins isHorizontal.
	self assert: (violins parts at: #innerBoxes) size equals: 3.
	self assert: (violins managedTicksOn: #y) last equals: 3 -> 'Third'
]

{ #category : 'tests' }
MRViolinPlotSeabornExamplesTest >> testTitanicAgesAreThe714KnownAges [

	self assert: (MRViolinPlotSeabornExamples titanicAgesByClass inject: 0 into: [ :sum :each | sum + each size ]) equals: 714
]

{ #category : 'tests' }
MRViolinPlotSeabornExamplesTest >> testTitanicDodgedShiftsEachAliveAQuarterAway [

	| plotters |
	plotters := MRViolinPlotSeabornExamples baseSeabornTitanicDodged plotters.
	self assert: ((1 to: 3) collect: [ :each | plotters first drawnPositionAt: each ]) equals: #( 0.8 1.8 2.8 ).
	self assert: ((1 to: 3) collect: [ :each | plotters last drawnPositionAt: each ]) equals: #( 1.2 2.2 3.2 )
]

{ #category : 'tests' }
MRViolinPlotSeabornExamplesTest >> testTitanicSplitDrawsOneHalfPerAlive [

	| plotters |
	plotters := MRViolinPlotSeabornExamples baseSeabornTitanicSplit plotters.
	self deny: plotters first showsHighHalf.
	self deny: plotters last showsLowHalf
]
