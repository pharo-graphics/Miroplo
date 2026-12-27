"
I test the stacked area charts of `MRStackPlotSeabornExamples`: each test checks what makes its seaborn example, on the chart the example draws.
"
Class {
	#name : 'MRStackPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRStackPlotSeabornExamplesTest >> testHealthExpSharesSumTo100OnCompleteYears [

	| stack |
	stack := MRStackPlotSeabornExamples baseSeabornHealthExpShares plotters first.
	stack patches.
	self assert: stack isNormalized.
	stack stacks last do: [ :each | self assert: (each closeTo: 100) ].
	stack layers do: [ :layer | self assert: (layer allSatisfy: [ :each | each > 0 ]) ]
]

{ #category : 'tests' }
MRStackPlotSeabornExamplesTest >> testHealthExpStackedStacksSixCountries [

	| stack |
	stack := MRStackPlotSeabornExamples baseSeabornHealthExpStacked plotters first.
	stack patches.
	self assert: stack stacks size equals: 6.
	self assert: stack xValues size equals: 51.
	self assert: stack legendEntries size equals: 6.
	self assert: (stack patches first background paint color alpha closeTo: 0.7 precision: 0.01)
]
