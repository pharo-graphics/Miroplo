"
I test the charts of `MRHexbinPlotSeabornExamples`: the drawing of each is checked by `MRHexbinPlotSmokeTest`, I check what they show.
"
Class {
	#name : 'MRHexbinPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Hexbin',
	#package : 'Miroplo-Tests',
	#tag : 'Hexbin'
}

{ #category : 'tests' }
MRHexbinPlotSeabornExamplesTest >> testGammaHexbinHasAThousandPointsFallingAlongALine [

	| points |
	points := MRHexbinPlotSeabornExamples gammaPoints.
	self assert: points size equals: 1000.
	points do: [ :each | self assert: each x > 0 ].
	self assert: (points collect: [ :each | each y ]) average < 0
]

{ #category : 'tests' }
MRHexbinPlotSeabornExamplesTest >> testLightMapGoesFromAPaleTintToTheColor [

	| map |
	map := MRHexbinPlotSeabornExamples lightMapTo: Color red.
	self assert: (map value: 1) equals: Color red.
	self assert: (map value: 0) red equals: 1.
	self assert: (map value: 0) green > 0.8
]

{ #category : 'tests' }
MRHexbinPlotSeabornExamplesTest >> testPenguinBillsCountEveryPenguinInAShownHexagon [

	| hexbin |
	hexbin := MRHexbinPlotSeabornExamples baseSeabornPenguinBills plotters first.
	self assert: (hexbin patches inject: 0 into: [ :sum :each | sum + each count ]) equals: 342.
	hexbin patches do: [ :each | self assert: each count >= 1 ]
]
