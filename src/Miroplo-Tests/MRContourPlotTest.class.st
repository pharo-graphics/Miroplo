"
I test `MRContourPlot`, `MRContourPatch` and `MRBivariateDensityPlot`: levels, fills and outlines, colors, and the iso-proportion levels of the density.
"
Class {
	#name : 'MRContourPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRContourPlotTest >> pyramid [

	^ MRContourPlot xValues: (1 to: 5) yValues: (1 to: 5) function: [ :x :y | 4 - ((x - 3) abs max: (y - 3) abs) ]
]

{ #category : 'tests' }
MRContourPlotTest >> testAutomaticLevelsSpreadBetweenTheEnds [
	"The pyramid goes from 2 at its corners to 4 at its top."

	self
		assert: (self pyramid
			 levels: 3;
			 levels) asArray
		equals: {
			(5 / 2).
			3.
			(7 / 2) }
]

{ #category : 'tests' }
MRContourPlotTest >> testColorDarkensWithTheLevel [

	| patches |
	patches := self pyramid
		           levelValues: #( 1.5 3.5 );
		           color: Color blue;
		           patches.
	self assert: patches last background paint color blue > patches first background paint color red.
	self assert: patches last background paint color red < (patches at: 2) background paint color red
]

{ #category : 'tests' }
MRContourPlotTest >> testColorMapColorsTheLevels [
	"The color scale spans the levels and the lowest value: the base takes its low end, the highest level its high end."

	| patches |
	patches := self pyramid
		           levelValues: #( 2.5 3.5 );
		           patches.
	self assert: patches last background paint color equals: (MRInterpolatedPalette viridis colorAt: 1).
	self assert: patches first background paint color equals: (MRInterpolatedPalette viridis colorAt: 0)
]

{ #category : 'tests' }
MRContourPlotTest >> testColorOutlinesInOneColor [

	| patches |
	patches := self pyramid
		           displayedAsOutlines;
		           color: Color red;
		           patches.
	patches do: [ :each | self assert: each border paint color equals: Color red ]
]

{ #category : 'tests' }
MRContourPlotTest >> testDensityBandwidthFactor [

	| plot |
	plot := MRBivariateDensityPlot instancePenguinBills
		        bandwidthFactor: 0.2;
		        yourself.
	self assert: plot estimate factor equals: 0.2
]

{ #category : 'tests' }
MRContourPlotTest >> testDensityDefaultsToOutlinesInOneColor [

	| plot |
	plot := MRBivariateDensityPlot instancePenguinBills.
	self deny: plot isFilled.
	self deny: plot showsNumbersByColors
]

{ #category : 'tests' }
MRContourPlotTest >> testDensityGridExtendsByCut [

	| plot |
	plot := MRBivariateDensityPlot instancePenguinBills
		        cut: 0;
		        points: 20;
		        yourself.
	self assert: plot xValues size equals: 20.
	self assert: plot xValues first closeTo: MRHexbinPlotSeabornExamples penguinBillLengths min.
	self assert: plot yValues last closeTo: MRHexbinPlotSeabornExamples penguinBillDepths max
]

{ #category : 'tests' }
MRContourPlotTest >> testDensityLeavesTheLowestRegionEmpty [

	| plot |
	plot := MRBivariateDensityPlot instancePenguinBills
		        displayedAsAreas;
		        yourself.
	self assert: plot patches size equals: 9
]

{ #category : 'tests' }
MRContourPlotTest >> testDensityLevelsAreIsoProportions [
	"The region above the lowest level holds 1 - threshold of the mass."

	| plot all lowest |
	plot := MRBivariateDensityPlot instancePenguinBills.
	all := plot zValues flatCollect: [ :each | each ].
	lowest := plot levels first.
	self assert: (all select: [ :each | each >= lowest ]) sum / all sum closeTo: 0.95 precision: 0.01.
	self assert: plot levels size equals: 9
]

{ #category : 'tests' }
MRContourPlotTest >> testDensityThreshold [

	| plot all |
	plot := MRBivariateDensityPlot instancePenguinBills
		        threshold: 0.2;
		        levels: 4;
		        yourself.
	all := plot zValues flatCollect: [ :each | each ].
	self assert: (all select: [ :each | each >= plot levels first ]) sum / all sum closeTo: 0.8 precision: 0.01.
	self assert: plot levels size equals: 4
]

{ #category : 'tests' }
MRContourPlotTest >> testFilledHasABaseThenOnePatchPerLevel [
	"The base lies at the lowest value of the pyramid, 2."

	| patches |
	patches := self pyramid
		           levelValues: #( 2.5 3 3.5 );
		           patches.
	self assert: (patches collect: [ :each | each level ] as: Array) equals: #( 2 2.5 3 3.5 )
]

{ #category : 'tests' }
MRContourPlotTest >> testFilledPathIsClosed [

	| plot chart |
	plot := self pyramid
		        levelValues: #( 2.5 );
		        yourself.
	chart := MRChart new.
	chart extent: 300 @ 300.
	chart addPlotter: plot.
	chart asForm.
	self assert: (plot patches last pathString includes: $Z)
]

{ #category : 'tests' }
MRContourPlotTest >> testLabelMakesALegendEntry [

	self
		assert: (self pyramid
			 label: 'z';
			 legendEntries) first key
		equals: 'z'.
	self assertEmpty: self pyramid legendEntries
]

{ #category : 'tests' }
MRContourPlotTest >> testLevelValues [

	| plot |
	plot := self pyramid
		        levelValues: #( 3 1 2 );
		        yourself.
	self assert: plot levels asArray equals: #( 1 2 3 ).
	plot automaticLevels.
	self assert: plot levels size equals: 8
]

{ #category : 'tests' }
MRContourPlotTest >> testLevelValuesKeepsTheArgument [

	| values |
	values := #( 3 1 2 ) copy.
	self pyramid levelValues: values.
	self assert: values equals: #( 3 1 2 )
]

{ #category : 'tests' }
MRContourPlotTest >> testOutlineLeavesOutTheSideOfTheGrid [

	| plot chart path |
	plot := MRContourPlot xValues: (1 to: 5) yValues: (1 to: 5) function: [ :x :y | x ].
	plot
		levelValues: #( 3.5 );
		displayedAsOutlines.
	chart := MRChart new.
	chart extent: 300 @ 300.
	chart addPlotter: plot.
	chart asForm.
	path := plot patches first pathString.
	self assert: (path occurrencesOf: $M) equals: 1.
	self deny: (path includes: $Z)
]

{ #category : 'tests' }
MRContourPlotTest >> testOutlinesHaveNoBase [

	| patches |
	patches := self pyramid
		           levelValues: #( 1.5 2.5 3.5 );
		           displayedAsOutlines;
		           patches.
	self assert: patches size equals: 3.
	patches do: [ :each | self assert: each isOutline ]
]

{ #category : 'tests' }
MRContourPlotTest >> testShowsNumbersByColorsWithAColorMapOnly [

	self assert: self pyramid showsNumbersByColors.
	self deny: (self pyramid
		 color: Color red;
		 showsNumbersByColors)
]
