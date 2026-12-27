"
I test the density charts of `MRDensityPlotSeabornExamples`: each test checks what makes its seaborn example, on the chart the example draws.
"
Class {
	#name : 'MRDensityPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRDensityPlotSeabornExamplesTest >> testTipsDataHasLunchAndDinner [

	self assert: MRDensityPlotSeabornExamples tipsLunchBills size equals: 68.
	self assert: MRDensityPlotSeabornExamples tipsDinnerBills size equals: 176
]

{ #category : 'tests' }
MRDensityPlotSeabornExamplesTest >> testTipsFractionsSumToOne [

	| plot |
	plot := MRDensityPlotSeabornExamples baseSeabornTipsFractions plotters first.
	plot patches.
	plot curves last do: [ :each | self assert: (each y closeTo: 1) ]
]

{ #category : 'tests' }
MRDensityPlotSeabornExamplesTest >> testTipsMoreSmoothingCutStopsAtTheValues [

	| plot |
	plot := MRDensityPlotSeabornExamples baseSeabornTipsMoreSmoothingCut plotters first.
	plot patches.
	self assert: plot curves first first x equals: MRDensityPlotSeabornExamples tipsBills min.
	self assert: plot curves first last x equals: MRDensityPlotSeabornExamples tipsBills max
]

{ #category : 'tests' }
MRDensityPlotSeabornExamplesTest >> testTipsOnYIsHorizontal [

	self assert: MRDensityPlotSeabornExamples baseSeabornTipsOnY plotters first isHorizontal
]

{ #category : 'tests' }
MRDensityPlotSeabornExamplesTest >> testTipsStackedWeighsByTheShareOfEachTime [

	| plot lunch dinner |
	plot := MRDensityPlotSeabornExamples baseSeabornTipsStacked plotters first.
	plot patches.
	lunch := plot curves first inject: 0 into: [ :sum :each | sum + each y ].
	dinner := (plot curves second with: plot bottoms second collect: [ :each :bottom | each y - bottom ]) sum.
	self assert: lunch / dinner closeTo: 68 / 176 precision: 0.01
]
