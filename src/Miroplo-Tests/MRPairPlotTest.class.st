"
I test `MRPairPlot`: its grid of charts, the axes shared by column and by row, hue groups, the corner grid, and that the Studio edits only its own settings.
"
Class {
	#name : 'MRPairPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRPairPlotTest >> small [

	^ MRPairPlot variables: {
		  ('a' -> #( 1 2 3 4 )).
		  ('b' -> #( 10 30 20 40 )).
		  ('c' -> #( 5 5 6 7 )) }
]

{ #category : 'tests' }
MRPairPlotTest >> testColumnsShareXRowsShareY [

	| plot |
	plot := self small.
	(plot chartAtRow: 2 column: 2) xLimits: #( 0 100 ).
	(plot chartAtRow: 3 column: 1) yLimits: #( -1 9 ).
	self assert: (plot chartAtRow: 1 column: 2) xLimits equals: #( 0 100 ).
	self assert: (plot chartAtRow: 3 column: 2) xLimits equals: #( 0 100 ).
	self assert: (plot chartAtRow: 3 column: 2) yLimits equals: #( -1 9 )
]

{ #category : 'tests' }
MRPairPlotTest >> testCornerLeavesTheUpperTriangleEmpty [

	| plot |
	plot := self small
		        corner;
		        yourself.
	self assert: plot charts size equals: 6.
	self deny: ((plot chartAtRow: 1 column: 2) isKindOf: MRChart)
]

{ #category : 'tests' }
MRPairPlotTest >> testDiagonalHasNoCountTicks [

	self deny: (self small chartAtRow: 1 column: 1) showsYTicks
]

{ #category : 'tests' }
MRPairPlotTest >> testDiagonalHistogramsWithHue [

	| plot |
	plot := self small
		        hue: #( 'y' 'x' 'y' 'x' );
		        diagonalHistograms;
		        yourself.
	self assert: ((plot chartAtRow: 1 column: 1) plotters first isKindOf: MRHistogramPlot)
]

{ #category : 'tests' }
MRPairPlotTest >> testHueMakesOneGroupPerLabelInOrder [

	| plot |
	plot := self small
		        hue: #( 'y' 'x' 'y' 'x' );
		        yourself.
	self assert: plot groups equals: {
		('y' -> #( 1 3 )).
		('x' -> #( 2 4 )) }.
	self assert: (plot chartAtRow: 2 column: 1) plotters size equals: 2.
	self assert: plot showsDensities
]

{ #category : 'tests' }
MRPairPlotTest >> testLabelsOnTheLeftColumnAndTheBottomRow [

	| plot |
	plot := self small.
	self assert: (plot chartAtRow: 3 column: 2) xLabel equals: 'b'.
	self assert: (plot chartAtRow: 2 column: 1) yLabel equals: 'b'.
	self assert: (plot chartAtRow: 2 column: 2) xLabel isEmpty
]

{ #category : 'tests' }
MRPairPlotTest >> testMarkerSizeAndAlpha [

	| scatter |
	scatter := (self small
		            markerSize: 7;
		            pointAlpha: 0.3;
		            chartAtRow: 2 column: 1) plotters first.
	self assert: scatter alpha equals: 0.3
]

{ #category : 'tests' }
MRPairPlotTest >> testOneChartPerPair [

	| plot |
	plot := self small.
	self assert: plot charts size equals: 9.
	self assert: ((plot chartAtRow: 2 column: 1) plotters first isKindOf: MRScatterPlot).
	self assert: ((plot chartAtRow: 3 column: 3) plotters first isKindOf: MRHistogramPlot)
]

{ #category : 'tests' }
MRPairPlotTest >> testScatterPairsColumnOnXRowOnY [

	| scatter |
	scatter := (self small chartAtRow: 3 column: 2) plotters first.
	self assert: scatter pairsOfValues equals: {
		#( 10 30 20 40 ).
		#( 5 5 6 7 ) }
]

{ #category : 'tests' }
MRPairPlotTest >> testTheStudioEditsTheOwnSettingsOnly [

	self deny: MRPairPlot editsMainPlot.
	self assert: MRJointPlot editsMainPlot.
	self assert: MRChart editsMainPlot
]
