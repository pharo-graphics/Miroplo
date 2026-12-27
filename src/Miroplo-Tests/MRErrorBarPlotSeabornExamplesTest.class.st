"
I test the charts of `MRErrorBarPlotSeabornExamples`: the drawing of each is checked by `MRErrorBarPlotSmokeTest`, I check what they show.
"
Class {
	#name : 'MRErrorBarPlotSeabornExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-ErrorBar',
	#package : 'Miroplo-Tests',
	#tag : 'ErrorBar'
}

{ #category : 'tests' }
MRErrorBarPlotSeabornExamplesTest >> testPenguinsBySexHasOneSeriesPerSex [

	| plotters |
	plotters := MRErrorBarPlotSeabornExamples baseSeabornPenguinsBySex plotters.
	self assert: plotters size equals: 2.
	self assert: plotters first barPatches second dataVertices first y equals: 5104.5 - 153.7
]

{ #category : 'tests' }
MRErrorBarPlotSeabornExamplesTest >> testPenguinsDodgedShiftsEachSexAndHasCaps [

	| plotters |
	plotters := MRErrorBarPlotSeabornExamples baseSeabornPenguinsDodged plotters.
	self assert: (plotters first barPatches first dataVertices first x closeTo: -0.2).
	self assert: (plotters last barPatches first dataVertices first x closeTo: 0.2).
	plotters do: [ :each | self assert: each capPatches size equals: 6 ]
]

{ #category : 'tests' }
MRErrorBarPlotSeabornExamplesTest >> testPenguinsMassHasOneBarPerIslandAroundItsMean [

	| plotter |
	plotter := MRErrorBarPlotSeabornExamples baseSeabornPenguinsMass plotters first.
	self assert: plotter barPatches size equals: 3.
	self assert: plotter barPatches second dataVertices equals: {
		(1 @ (4716.0 - 118.7)).
		(1 @ (4716.0 + 118.7)) }
]
