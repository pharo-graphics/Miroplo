"
I test `MRScatterPlot`: one marker per point, sizes, colors given or mapped through a color map, alpha, edges, unfilled markers and legend entries.
"
Class {
	#name : 'MRScatterPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRScatterPlotTest >> scatter [

	^ MRScatterPlot xValues: #( 1 2 3 ) yValues: #( 4 5 6 )
]

{ #category : 'tests' }
MRScatterPlotTest >> testAlphaMakesTheFacesTransparent [

	self
		assert: (self scatter
			 alpha: 0.5;
			 yourself) patches first background paint color alpha
		closeTo: 0.5
		precision: 0.01
]

{ #category : 'tests' }
MRScatterPlotTest >> testCGivesOneColorForAllPoints [

	self
		assert: ((self scatter
			  c: Color red;
			  yourself) patches collect: [ :each | each background paint color ] as: Set) asArray
		equals: { Color red }
]

{ #category : 'tests' }
MRScatterPlotTest >> testCGivesOneColorPerPoint [

	| colors |
	colors := {
		          Color red.
		          Color green.
		          Color blue }.
	self
		assert: ((self scatter
	  c: colors;
	  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: colors
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorMapCanBeABlock [

	self
		assert: (self scatter
			 c: #( 0 1 2 );
			 colorMap: [ :fraction | Color gray: fraction ];
			 yourself) patches last background paint color
		equals: (Color gray: 1)
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorMapCanBeAPalette [

	| palette |
	palette := MRInterpolatedPalette name: 'ends' anchors: (MRSequentialPalette greys: 9) colors.
	self
		assert: (self scatter
			 c: #( 0 1 2 );
			 colorMap: palette;
			 yourself) patches last background paint color
		equals: (palette colorAt: 1)
]

{ #category : 'tests' }
MRScatterPlotTest >> testDefaultColorIsTheFirstColorOfTheCycle [

	self assert: self scatter patches first background paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRScatterPlotTest >> testDefaultSizeIsTheSquareOfASixPointMarker [

	self assert: self scatter patches first area equals: 36
]

{ #category : 'tests' }
MRScatterPlotTest >> testEdgeColorsGivesTheEdgeColor [

	self
		assert: (self scatter
			 edgeColors: Color black;
			 yourself) patches first border paint color
		equals: Color black
]

{ #category : 'tests' }
MRScatterPlotTest >> testEdgeHasTheFaceColorByDefault [

	| patch |
	patch := (self scatter c: Color red;
		          yourself) patches first.
	self assert: patch border paint color equals: Color red
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testInstanceClickablePointsHasFiftyPoints [

	self assert: MRScatterPlot instanceClickablePoints patches size equals: 50
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testInstanceColoredPointsShowsNumbersByColors [

	| scatter |
	scatter := MRScatterPlot instanceColoredPoints.
	self assert: scatter offsets size equals: 5.
	self assert: scatter showsNumbersByColors
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testInstanceMarkerPointsAreTheSameEachTime [

	self assert: MRScatterPlot instanceMarkerPoints offsets equals: MRScatterPlot instanceMarkerPoints offsets
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testInstanceMarkerPointsHasTenPointsColoredByTheirDistance [

	| scatter |
	scatter := MRScatterPlot instanceMarkerPoints.
	self assert: scatter offsets size equals: 10.
	self assert: scatter showsNumbersByColors
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testInstanceRandomPointsHasFiftyPointsColoredByNumbers [

	| scatter |
	scatter := MRScatterPlot instanceRandomPoints.
	self assert: scatter offsets size equals: 50.
	self assert: scatter showsNumbersByColors
]

{ #category : 'tests' }
MRScatterPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self scatter
	  label: 'points';
	  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'points' )
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testLabeledInstanceHasSevenHundredFiftyPoints [

	self assert: MRScatterPlot instanceGreenLabeled offsets size equals: 750
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testLabeledInstancesDrawDifferentPoints [

	| firstPoints |
	firstPoints := {
		               MRScatterPlot instanceBlueLabeled.
		               MRScatterPlot instanceOrangeLabeled.
		               MRScatterPlot instanceGreenLabeled } collect: [ :each | each offsets first ].
	self assert: firstPoints asSet size equals: 3
]

{ #category : 'tests - instances' }
MRScatterPlotTest >> testLabeledInstancesHaveTheirColorNameAsLabel [

	self
		assert: ({
			 MRScatterPlot instanceBlueLabeled.
			 MRScatterPlot instanceOrangeLabeled.
			 MRScatterPlot instanceGreenLabeled } collect: [ :each | each legendEntries first key ])
		equals: #( 'blue' 'orange' 'green' )
]

{ #category : 'tests' }
MRScatterPlotTest >> testLineWidthsAreInPoints [

	self assert: ((self scatter
		  edgeColors: Color black;
		  lineWidths: 2;
		  yourself) patches first border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testMarkerGivenAsAStringRaisesError [

	self
		should: [ (MRScatterPlot xValues: #( 1 2 ) yValues: #( 3 4 )) marker: 'o' ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle' ]
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerIsGivenToThePatches [

	self
		assert: (self scatter
			 marker: MRMarker triangleUp;
			 yourself) patches first marker vertices size
		equals: 3
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerSideIsTheSquareRootOfTheSizeInPoints [

	self assert: ((self scatter
		  s: 100;
		  yourself) patches first side closeTo: 10 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRScatterPlotTest >> testNoLegendEntryWithoutLabel [

	self assert: self scatter legendEntries isEmpty
]

{ #category : 'tests' }
MRScatterPlotTest >> testNumbersOfCAreMappedThroughViridis [

	self
		assert: ((self scatter
	  c: #( 0 5 10 );
	  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			(MRInterpolatedPalette viridis colorAt: 0).
			(MRInterpolatedPalette viridis colorAt: 0.5).
			(MRInterpolatedPalette viridis colorAt: 1) }
]

{ #category : 'tests' }
MRScatterPlotTest >> testOffsetsArePointsOfXAndY [

	self assert: self scatter offsets equals: {
		(1 @ 4).
		(2 @ 5).
		(3 @ 6) }
]

{ #category : 'tests' }
MRScatterPlotTest >> testOnePatchPerPoint [

	| scatter |
	scatter := self scatter.
	self assert: (scatter patches collect: [ :each | each dataPoint ] as: Array) equals: scatter offsets
]

{ #category : 'tests' }
MRScatterPlotTest >> testPatchCoversOnlyItsPointInDataCoordinates [

	self assert: self scatter patches first dataBounds equals: (1 @ 4 corner: 1 @ 4)
]

{ #category : 'tests' }
MRScatterPlotTest >> testPatchesKnowTheValueOfC [

	self
		assert: ((self scatter
	  c: #( 7 8 9 );
	  yourself) patches collect: [ :each | each amount ] as: Array)
		equals: #( 7 8 9 )
]

{ #category : 'tests' }
MRScatterPlotTest >> testPatchesKnowTheirIndex [

	self assert: (self scatter patches collect: [ :each | each index ] as: Array) equals: #( 1 2 3 )
]

{ #category : 'tests' }
MRScatterPlotTest >> testSizesCanBeGivenPerPoint [

	self
		assert: ((self scatter
	  s: #( 10 20 30 );
	  yourself) patches collect: [ :each | each area ] as: Array)
		equals: #( 10 20 30 )
]

{ #category : 'tests' }
MRScatterPlotTest >> testTransparentEdgeColorRemovesTheEdge [

	self
		assert: (self scatter
			 edgeColors: Color transparent;
			 yourself) patches first border width
		equals: 0
]

{ #category : 'tests' }
MRScatterPlotTest >> testUnfilledMarkerIsDrawnWithItsColor [

	| patch |
	patch := (self scatter c: Color red;
		          marker: MRMarker plus;
		          yourself) patches first.
	self assert: patch background isTransparent.
	self assert: patch border paint color equals: Color red
]

{ #category : 'tests' }
MRScatterPlotTest >> testVMinAndVMaxClipTheColorMap [

	self
		assert: ((self scatter
			  c: #( 0 3 10 );
			  vMin: 2;
			  vMax: 4;
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			(MRInterpolatedPalette viridis colorAt: 0).
			(MRInterpolatedPalette viridis colorAt: 0.5).
			(MRInterpolatedPalette viridis colorAt: 1) }
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testXAndYOfDifferentSizesRaiseError [

	self should: [ MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 ) ] raise: Error
]
