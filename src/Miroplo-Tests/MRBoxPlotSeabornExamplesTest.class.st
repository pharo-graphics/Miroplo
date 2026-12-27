"
I test the charts of `MRBoxPlotSeabornExamples`: the drawing of each is checked by `MRBoxPlotSmokeTest`, I check what they show.
"
Class {
	#name : 'MRBoxPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Box',
	#package : 'Miroplo-Tests',
	#tag : 'Box'
}

{ #category : 'tests' }
MRBoxPlotSeabornExamplesTest >> testTitanicAgeByClassIsOneHorizontalBoxPerClass [

	| boxPlot |
	boxPlot := MRBoxPlotSeabornExamples baseSeabornTitanicAgeByClass plotters first.
	self assert: boxPlot isHorizontal.
	self assert: boxPlot statistics size equals: 3.
	self assert: boxPlot positionLabels equals: #( 'First' 'Second' 'Third' )
]

{ #category : 'tests' }
MRBoxPlotSeabornExamplesTest >> testTitanicDodgedIsOneFilledBoxPlotPerAlive [

	| plotters |
	plotters := MRBoxPlotSeabornExamples baseSeabornTitanicDodged plotters.
	self assert: (plotters collect: [ :each | each dodgeIndex ] as: Array) equals: #( 1 2 ).
	plotters do: [ :each |
		self assert: each isFilled.
		self assert: each dodgeCount equals: 2 ]
]

{ #category : 'tests' }
MRBoxPlotSeabornExamplesTest >> testTitanicExtremaHasNoFlier [

	self assertEmpty: (MRBoxPlotSeabornExamples baseSeabornTitanicExtrema plotters first parts at: #fliers)
]

{ #category : 'tests' }
MRBoxPlotSeabornExamplesTest >> testTitanicNotchedHasNotchesAndNoCaps [

	| boxPlot |
	boxPlot := MRBoxPlotSeabornExamples baseSeabornTitanicNotched plotters first.
	self assert: boxPlot isNotched.
	self assertEmpty: (boxPlot parts at: #caps).
	self assert: (boxPlot parts at: #medians) first border paint color equals: Color red
]
