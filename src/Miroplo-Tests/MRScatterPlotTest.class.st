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
MRScatterPlotTest >> testColorAfterColorValuesShowsNoMoreNumbers [

	| scatter |
	scatter := self scatter.
	scatter
		colorValues: #( 0 5 10 );
		color: Color red.
	self deny: scatter showsNumbersByColors.
	self assert: scatter patches last background paint color equals: Color red
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorGivesOneColorForAllPoints [

	self
		assert: ((self scatter
			  color: Color red;
			  yourself) patches collect: [ :each | each background paint color ] as: Set) asArray
		equals: { Color red }
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorMapCanBeABlock [

	self
		assert: (self scatter
			 colorValues: #( 0 1 2 );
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
			 colorValues: #( 0 1 2 );
			 colorMap: palette;
			 yourself) patches last background paint color
		equals: (palette colorAt: 1)
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorValuesAreMappedThroughViridis [

	self
		assert: ((self scatter
			  colorValues: #( 0 5 10 );
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			(MRInterpolatedPalette viridis colorAt: 0).
			(MRInterpolatedPalette viridis colorAt: 0.5).
			(MRInterpolatedPalette viridis colorAt: 1) }
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorValuesFromToClipTheColorMap [

	self
		assert: ((self scatter
			  colorValues: #( 0 3 10 );
			  colorValuesFrom: 2 to: 4;
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			(MRInterpolatedPalette viridis colorAt: 0).
			(MRInterpolatedPalette viridis colorAt: 0.5).
			(MRInterpolatedPalette viridis colorAt: 1) }
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testColorValuesOfWrongSizeRaiseError [

	self
		should: [ self scatter colorValues: #( 1 2 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '2 color values for 3 points' ]
]

{ #category : 'tests' }
MRScatterPlotTest >> testColorsGiveOneColorPerPoint [

	| colors |
	colors := {
		          Color red.
		          Color green.
		          Color blue }.
	self
		assert: ((self scatter
			  colors: colors;
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: colors
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testColorsOfWrongSizeRaiseError [

	self
		should: [ self scatter colors: { Color red } ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 colors for 3 points' ]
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
MRScatterPlotTest >> testEdgeHasTheFaceColorByDefault [

	| patch |
	patch := (self scatter
		          color: Color red;
		          yourself) patches first.
	self assert: patch border paint color equals: Color red
]

{ #category : 'tests - description' }
MRScatterPlotTest >> testEveryBaseExampleDrawsPoints [

	MRScatterPlot baseExamples do: [ :each | self denyEmpty: (MRChartConfiguration on: each) newChart patches ]
]

{ #category : 'tests' }
MRScatterPlotTest >> testHideMarkerEdgesRemovesTheEdge [

	self
		assert: (self scatter
			 hideMarkerEdges;
			 yourself) patches first border width
		equals: 0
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

{ #category : 'tests - sizes' }
MRScatterPlotTest >> testLargestBubblesAreDrawnFirst [

	| plot |
	plot := (MRScatterPlot xValues: #( 1 2 3 ) yValues: #( 1 2 3 ))
		        sizeValues: #( 10 30 20 );
		        yourself.
	plot compute.
	self assert: (plot newPatches collect: [ :each | each index ]) equals: #( 2 3 1 )
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerEdgeColorGivesTheEdgeColor [

	self
		assert: (self scatter
			 markerEdgeColor: Color black;
			 yourself) patches first border paint color
		equals: Color black
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerEdgeColorsGiveOneEdgeColorPerPoint [

	self
		assert: ((self scatter
			  markerEdgeColors: {
				  Color black.
				  Color white.
				  Color black };
			  yourself) patches collect: [ :each | each border paint color ] as: Array)
		equals: {
			Color black.
			Color white.
			Color black }
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testMarkerEdgeColorsOfWrongSizeRaiseError [

	self
		should: [ self scatter markerEdgeColors: { Color red } ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 marker edge colors for 3 points' ]
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerEdgeWidthIsInPoints [

	self assert: ((self scatter
		  markerEdgeColor: Color black;
		  markerEdgeWidth: 2;
		  yourself) patches first border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerEdgeWidthsGiveOneWidthPerPoint [

	self
		assert: ((self scatter
			  markerEdgeColor: Color black;
			  markerEdgeWidths: #( 1 2 3 );
			  yourself) patches collect: [ :each | each border width / MRPlotter pixelsPerPoint ] as: Array)
		equals: #( 1 2 3 )
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testMarkerEdgeWidthsOfWrongSizeRaiseError [

	self
		should: [ self scatter markerEdgeWidths: #( 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 marker edge widths for 3 points' ]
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

{ #category : 'tests - description' }
MRScatterPlotTest >> testMarkerParameterGivesTheMarker [

	| parameter scatter |
	parameter := MRScatterPlot parameters detect: [ :each | each name = #marker ].
	scatter := MRScatterPlot baseBodySizes.
	parameter applyValue: MRMarker square to: scatter.
	self assert: scatter patches first marker identicalTo: MRMarker square
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerSizeIsTheSideInPoints [

	self assert: ((self scatter
		  markerSize: 10;
		  yourself) patches first side closeTo: 10 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRScatterPlotTest >> testMarkerSizesGiveOneSizePerPoint [

	self
		assert: ((self scatter
			  markerSizes: #( 1 2 3 );
			  yourself) patches collect: [ :each | each area ] as: Array)
		equals: #( 1 4 9 )
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testMarkerSizesOfWrongSizeRaiseError [

	self
		should: [ self scatter markerSizes: #( 1 2 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '2 marker sizes for 3 points' ]
]

{ #category : 'tests' }
MRScatterPlotTest >> testNoLegendEntryWithoutLabel [

	self assert: self scatter legendEntries isEmpty
]

{ #category : 'tests - sizes' }
MRScatterPlotTest >> testNoSizeLegendByDefault [

	| plot |
	plot := (MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 ))
		        sizeValues: #( 1 5 );
		        label: 'a';
		        yourself.
	plot compute.
	self assert: plot legendEntries size equals: 1
]

{ #category : 'tests - texts' }
MRScatterPlotTest >> testNoTextsByDefault [

	self assertEmpty: self scatter annotations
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
MRScatterPlotTest >> testPatchesKnowTheirColorValue [

	self
		assert: ((self scatter
			  colorValues: #( 7 8 9 );
			  yourself) patches collect: [ :each | each amount ] as: Array)
		equals: #( 7 8 9 )
]

{ #category : 'tests' }
MRScatterPlotTest >> testPatchesKnowTheirIndex [

	self assert: (self scatter patches collect: [ :each | each index ] as: Array) equals: #( 1 2 3 )
]

{ #category : 'tests - texts' }
MRScatterPlotTest >> testPlanetsAreNamedRightOfTheirPoint [

	| labels |
	labels := MRScatterPlot basePlanets plotters first annotations.
	self
		assert: (labels collect: [ :each | each text asString ] as: Array)
		equals: #( 'Mercury' 'Venus' 'Earth' 'Mars' 'Jupiter' 'Saturn' ).
	self assert: labels first textPosition equals: #middleRight
]

{ #category : 'tests' }
MRScatterPlotTest >> testPointsGiveTheOffsets [

	self
		assert: (MRScatterPlot points: {
			 (1 @ 4).
			 (2 @ 5) }) offsets
		equals: {
			(1 @ 4).
			(2 @ 5) }
]

{ #category : 'tests' }
MRScatterPlotTest >> testPointsOfNoPointDrawNothing [

	self assertEmpty: (MRScatterPlot points: #(  )) patches
]

{ #category : 'tests - description' }
MRScatterPlotTest >> testScatterDescribesItsMarkersAndColors [

	self
		assert: (MRScatterPlot parameters collect: [ :each | each name ] as: Array)
		equals: #( #marker #markerSize: #color: #markerEdgeColor: #markerEdgeWidth: #showsSizeLegend #textPosition #alpha: )
]

{ #category : 'tests - description' }
MRScatterPlotTest >> testScatterHasBaseExamples [

	self
		assertCollection: (MRScatterPlot baseExamples collect: [ :each | each selector ])
		includesAll: #( #baseBodySizes #baseColorValues #basePlanets #baseThreeGroups )
]

{ #category : 'tests - sizes' }
MRScatterPlotTest >> testSizeLegendAddsRoundValues [

	| plot |
	plot := (MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 ))
		        sizeValues: #( 1613 5140 );
		        label: 'cars';
		        showSizeLegend;
		        yourself.
	plot compute.
	self assert: plot sizeLegendValues equals: #( 2000 3000 4000 5000 ).
	self assert: (plot legendEntries collect: [ :each | each key ]) equals: #( 'cars' '2000' '3000' '4000' '5000' )
]

{ #category : 'tests - sizes' }
MRScatterPlotTest >> testSizeLimitsAreSharedValues [

	| plot |
	plot := (MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 ))
		        sizeValues: #( 10 20 );
		        sizeLimits: #( 0 40 );
		        smallestArea: 0 largestArea: 400;
		        yourself.
	self assert: (plot areaOf: 20) equals: 200.
	plot automaticSizeLimits.
	self assert: plot sizeLimits equals: #( 10 20 )
]

{ #category : 'tests - sizes' }
MRScatterPlotTest >> testSizeValuesMapToAreasBetweenTheSmallestAndLargest [

	| plot |
	plot := (MRScatterPlot xValues: #( 1 2 3 ) yValues: #( 1 2 3 ))
		        sizeValues: #( 10 20 30 );
		        yourself.
	plot compute.
	self assert: (plot areaOf: 10) equals: 40.
	self assert: (plot areaOf: 20) equals: 220.
	self assert: (plot areaOf: 30) equals: 400
]

{ #category : 'tests - description' }
MRScatterPlotTest >> testTextPositionParameterMovesTheTexts [

	| parameter scatter |
	parameter := MRScatterPlot parameters detect: [ :each | each name = #textPosition ].
	scatter := MRScatterPlot basePlanets plotters first.
	parameter applyValue: #bottomRight to: scatter.
	self assertCollection: (scatter annotations collect: [ :each | each textPosition ]) hasSameElements: #( #bottomRight )
]

{ #category : 'tests - texts' }
MRScatterPlotTest >> testTextsGiveOneLabelPerPoint [

	| scatter |
	scatter := self scatter.
	scatter
		texts: #( 'a' 'b' 'c' );
		textPosition: #middleRight.
	self assert: (scatter annotations collect: [ :each | each text asString ] as: Array) equals: #( 'a' 'b' 'c' ).
	self assert: (scatter annotations collect: [ :each | each dataPoint ] as: Array) equals: {
		(1 @ 4).
		(2 @ 5).
		(3 @ 6) }.
	self assert: (scatter annotations collect: [ :each | each textPosition ] as: Set) equals: #( #middleRight ) asSet
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testTextsOfWrongSizeRaiseError [

	self
		should: [ self scatter texts: #( 'a' ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 texts for 3 points' ]
]

{ #category : 'tests' }
MRScatterPlotTest >> testUnfilledMarkerIsDrawnWithItsColor [

	| patch |
	patch := (self scatter
		          color: Color red;
		          marker: MRMarker plus;
		          yourself) patches first.
	self assert: patch background isTransparent.
	self assert: patch border paint color equals: Color red
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testUnknownTextPositionRaisesError [

	self
		should: [ self scatter textPosition: #above ]
		raise: Error
		withExceptionDo: [ :error | self assert: (error messageText beginsWith: 'Unknown text position #above') ]
]

{ #category : 'tests - errors' }
MRScatterPlotTest >> testXAndYOfDifferentSizesRaiseError [

	self should: [ MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 ) ] raise: Error
]
