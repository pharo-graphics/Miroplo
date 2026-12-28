"
I test `MRJointPlot` and what it relies on: the discovery of the plotters a composite chart can show (`MRPlotter class>>canBeDisplayedIn:`), the shared limits of its charts and the alignment of their plot areas.
"
Class {
	#name : 'MRJointPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRJointPlotTest >> drawn: aJointPlot [

	| figure |
	figure := aJointPlot figure.
	figure extent: 600 @ 600.
	figure forceLayout.
	^ aJointPlot
]

{ #category : 'tests' }
MRJointPlotTest >> testAroundAPlotterMakesItsMainChart [

	| plot joint |
	plot := MRScatterPlot xValues: #( 1 2 3 ) yValues: #( 4 5 6 ).
	joint := MRJointPlot around: plot.
	self assert: joint plotters asArray equals: { plot }.
	self assert: joint isChart
]

{ #category : 'tests' }
MRJointPlotTest >> testHistogramsForOneGroupDensitiesForSeveral [

	self deny: MRJointPlot instancePenguinBills showsDensities.
	self assert: MRJointPlot basePenguinsBySpecies showsDensities.
	self assert: (MRJointPlot instancePenguinBills topChart plotters first isKindOf: MRHistogramPlot)
]

{ #category : 'tests' }
MRJointPlotTest >> testHostedPlotterClassesAreAsked [

	self assert: MRJointPlot hostedPlotterClasses asArray equals: {
		MRBivariateDensityPlot.
		MRHexbinPlot.
		MRRegressionPlot.
		MRScatterPlot }
]

{ #category : 'tests' }
MRJointPlotTest >> testMarginalDensities [

	| joint |
	joint := MRJointPlot instancePenguinBills
		         marginalDensities;
		         yourself.
	self assert: (joint topChart plotters first isKindOf: MRDensityPlot).
	self assert: joint rightChart plotters first isHorizontal
]

{ #category : 'tests' }
MRJointPlotTest >> testMarginalsShareTheLimitsOfTheMainChart [

	| joint |
	joint := MRJointPlot instancePenguinBills.
	joint mainChart
		xLimits: #( 30 60 );
		yLimits: #( 12 22 ).
	self assert: joint topChart xLimits equals: #( 30 60 ).
	self assert: joint rightChart yLimits equals: #( 12 22 )
]

{ #category : 'tests' }
MRJointPlotTest >> testOneMarginalPerGroupAndAxis [

	| joint |
	joint := MRJointPlot basePenguinsBySpecies.
	self assert: joint topChart plotters size equals: 3.
	self assert: joint rightChart plotters size equals: 3
]

{ #category : 'tests' }
MRJointPlotTest >> testOtherPlottersCannotBeDisplayed [

	self deny: (MRPiePlot canBeDisplayedIn: MRJointPlot).
	self deny: (MRScatterPlot canBeDisplayedIn: MRCompositeChart)
]

{ #category : 'tests' }
MRJointPlotTest >> testPaletteGoesToAllCharts [

	| joint palette |
	joint := MRJointPlot instancePenguinBills.
	palette := MRPalette default.
	joint palette: palette.
	joint charts do: [ :each | self assert: each palette equals: palette ]
]

{ #category : 'tests' }
MRJointPlotTest >> testPlotAreasLineUp [

	| joint main |
	joint := self drawn: MRJointPlot instancePenguinBills.
	main := joint mainChart plotArea boundsInSpace.
	self assert: joint topChart plotArea boundsInSpace left closeTo: main left.
	self assert: joint topChart plotArea boundsInSpace right closeTo: main right.
	self assert: joint rightChart plotArea boundsInSpace top closeTo: main top.
	self assert: joint rightChart plotArea boundsInSpace bottom closeTo: main bottom
]

{ #category : 'tests' }
MRJointPlotTest >> testRatioSizesTheMainChart [

	| joint |
	joint := self drawn: (MRJointPlot instancePenguinBills
		          ratio: 4;
		          yourself).
	self assert: joint mainChart width / joint rightChart width closeTo: 4 precision: 0.1
]
