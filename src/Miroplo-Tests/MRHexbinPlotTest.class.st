"
I test `MRHexbinPlot`: the counts and reduced values of the hexagons, their colors, the limits and scales of the chart, the rendering, the interaction, and the errors.
"
Class {
	#name : 'MRHexbinPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRHexbinPlotTest >> greysOf: aHexbin [

	^ aHexbin patches collect: [ :each | each background paint color ]
]

{ #category : 'tests' }
MRHexbinPlotTest >> hexbinOf: aCollectionOfPoints [
	"Answer a hexbin of aCollectionOfPoints in a chart, over a region of four by two cells of 1 by 1."

	^ (MRChart new
		   extent: 400 @ 400;
		   addPlotter:
			   (MRHexbinPlot xValues: (aCollectionOfPoints collect: [ :each | each x ]) yValues: (aCollectionOfPoints collect: [ :each | each y ])))
		  region: (0 @ 0 corner: 4 @ 2);
		  gridColumns: 4 rows: 2;
		  yourself
]

{ #category : 'tests' }
MRHexbinPlotTest >> is: aColor within: anInteger of: anotherColor [
	"Answer whether the levels of both colors, between 0 and 255, differ by anInteger at most."

	^ (#( #red #green #blue ) collect: [ :each | ((aColor perform: each) - (anotherColor perform: each)) abs * 255 ]) max
	  < (anInteger + 0.5)
]

{ #category : 'tests' }
MRHexbinPlotTest >> patchOf: aHexbin at: aPoint [

	^ aHexbin patches detect: [ :each | each center = aPoint ]
]

{ #category : 'tests' }
MRHexbinPlotTest >> testAllPointsAreCountedByDefault [

	| random hexbin |
	random := Random seed: 42.
	hexbin := MRHexbinPlot xValues: ((1 to: 200) collect: [ :each | random next ]) yValues: ((1 to: 200) collect: [ :each | random next ]).
	self assert: (hexbin patches inject: 0 into: [ :sum :each | sum + each count ]) equals: 200
]

{ #category : 'tests' }
MRHexbinPlotTest >> testAlphaMakesTheHexagonsTransparent [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin alpha: 0.5.
	self assert: hexbin patches first background paint color alpha closeTo: 0.5 precision: 0.01
]

{ #category : 'tests' }
MRHexbinPlotTest >> testBinCountIsTheNumberOfColors [
	"The edges of the bins of the counts 0, 1 and 2 are 0 and 1."

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin
		colorMap: [ :fraction | Color gray: fraction ];
		binCount: 3.
	self assert: (self greysOf: hexbin) asSet size equals: 3.
	hexbin binCount: 2.
	self assert: (self greysOf: hexbin) asSet size equals: 2
]

{ #category : 'tests' }
MRHexbinPlotTest >> testBinEdgesColorInSteps [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin
		colorMap: [ :fraction | Color gray: fraction ];
		binEdges: #( 1.5 ).
	self assert: (self patchOf: hexbin at: 0 @ 0) background paint color equals: Color black.
	self assert: (self patchOf: hexbin at: 5 / 2 @ (3 / 2)) background paint color equals: Color black.
	self assert: (self patchOf: hexbin at: 1 @ 1) background paint color equals: Color white
]

{ #category : 'tests - errors' }
MRHexbinPlotTest >> testCValuesOfAnotherSizeRaisesError [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	self
		should: [ hexbin cValues: #( 1 ) ]
		raise: Error
		whoseDescriptionIncludes: 'same size'
		description: 'the sizes differ'
]

{ #category : 'tests' }
MRHexbinPlotTest >> testCValuesReduceTheValuesOfEachHexagonToTheirMean [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin cValues: #( 10 20 7 ).
	self assert: (self patchOf: hexbin at: 1 @ 1) amount equals: 15.
	self assert: (self patchOf: hexbin at: 1 @ 1) count equals: 2.
	self assert: hexbin patches size equals: 2
]

{ #category : 'tests' }
MRHexbinPlotTest >> testClassSideAnswersAHexbin [

	self assert: (MRHexbinPlot xValues: #( 1 2 ) yValues: #( 3 4 )) class equals: MRHexbinPlot
]

{ #category : 'tests' }
MRHexbinPlotTest >> testClickOnAHexagonReachesIt [

	| hexbin chart clicked |
	clicked := nil.
	hexbin := self hexbinOf: self threePoints.
	hexbin whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	chart := hexbin chart.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		chart eventSimulator clickAt: chart plotBounds origin + (chart dataTransform pointFor: 1 @ 1) ].
	self assert: clicked center equals: 1 @ 1
]

{ #category : 'tests' }
MRHexbinPlotTest >> testColorMapIsViridisByDefault [

	self
		assert: (self patchOf: (self hexbinOf: self threePoints) at: 1 @ 1) background paint color
		equals: (MRInterpolatedPalette viridis colorAt: 1)
]

{ #category : 'tests' }
MRHexbinPlotTest >> testColorsGoThroughTheColorMap [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin colorMap: [ :fraction | Color gray: fraction ].
	self assert: (self patchOf: hexbin at: 1 @ 1) background paint color equals: Color white.
	self assert: (self patchOf: hexbin at: 0 @ 0) background paint color equals: Color black.
	self assert: (self patchOf: hexbin at: 5 / 2 @ (3 / 2)) background paint color equals: (Color gray: 0.5)
]

{ #category : 'tests' }
MRHexbinPlotTest >> testContinuousColorsAfterBinCountGiveOneColorPerAmount [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin
		colorMap: [ :fraction | Color gray: fraction ];
		binCount: 2;
		continuousColors.
	self assert: (self greysOf: hexbin) asSet size equals: 3
]

{ #category : 'tests' }
MRHexbinPlotTest >> testCountsThePointsOfEachHexagon [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	self assert: (self patchOf: hexbin at: 1 @ 1) count equals: 2.
	self assert: (self patchOf: hexbin at: 1 @ 1) amount equals: 2.
	self assert: (self patchOf: hexbin at: 5 / 2 @ (3 / 2)) count equals: 1
]

{ #category : 'tests - errors' }
MRHexbinPlotTest >> testDifferentSizesRaiseError [

	self
		should: [ MRHexbinPlot xValues: #( 1 2 ) yValues: #( 1 ) ]
		raise: Error
		whoseDescriptionIncludes: 'same size'
		description: 'the sizes differ'
]

{ #category : 'tests' }
MRHexbinPlotTest >> testEdgeColorIsGivenToAllHexagons [

	| hexbin color |
	color := MRQualitativePalette set1 colorAt: 1.
	hexbin := self hexbinOf: self threePoints.
	hexbin
		edgeColor: color;
		lineWidth: 2.
	self assert: (hexbin patches allSatisfy: [ :each | each border paint color = color ]).
	self assert: hexbin patches first border width equals: 2 * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRHexbinPlotTest >> testEdgesHaveTheColorOfTheirHexagon [

	| patch |
	patch := self patchOf: (self hexbinOf: self threePoints) at: 1 @ 1.
	self assert: patch border paint color equals: patch background paint color
]

{ #category : 'tests' }
MRHexbinPlotTest >> testEmptyHexagonsAreShown [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	self assert: hexbin patches size equals: 23.
	self assert: (self patchOf: hexbin at: 0 @ 0) count equals: 0
]

{ #category : 'tests' }
MRHexbinPlotTest >> testGridSizeOfOneHasARow [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin gridSize: 1.
	self assert: hexbin grid rows equals: 1
]

{ #category : 'tests' }
MRHexbinPlotTest >> testGridSizeSetsTheColumnsAndMakesRegularHexagons [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin gridSize: 10.
	self assert: hexbin grid columns equals: 10.
	self assert: hexbin grid rows equals: 5
]

{ #category : 'tests' }
MRHexbinPlotTest >> testHexagonIsPaintedAroundItsCenter [

	| hexbin color form chart center |
	color := MRQualitativePalette set1 colorAt: 2.
	hexbin := self hexbinOf: { (2 @ 1) }.
	hexbin
		colorMap: [ :fraction | color ];
		minCount: 1.
	chart := hexbin chart.
	form := chart asForm.
	center := chart plotBounds origin + (chart dataTransform pointFor: 2 @ 1).
	self assert: (form colorAt: center rounded) equals: color.
	self assert: (form colorAt: (center + (chart plotBounds width / 8 * 0.8 @ 0)) rounded) equals: color.
	self assert: (form colorAt: (center + (chart plotBounds width / 8 * 1.3 @ 0)) rounded) equals: Color white
]

{ #category : 'tests - square bins' }
MRHexbinPlotTest >> testHexagonalBinsByDefault [

	| plot |
	plot := MRHexbinPlot xValues: #( 0 1 ) yValues: #( 0 1 ).
	self deny: plot hasSquareBins.
	plot
		squareBins;
		hexagonalBins.
	plot compute.
	self assert: (plot grid isKindOf: MRHexagonGrid)
]

{ #category : 'tests' }
MRHexbinPlotTest >> testHexbinOfNoDataHasTheUnitRegion [

	self assert: (MRHexbinPlot xValues: #(  ) yValues: #(  )) grid region equals: (0 @ 0 corner: 1 @ 1)
]

{ #category : 'tests' }
MRHexbinPlotTest >> testHexbinTakesNoColorOfThePalette [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRHexbinPlot xValues: #( 1 2 ) yValues: #( 1 2 )).
	self assert: (chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 ))) linePatch border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests - instances' }
MRHexbinPlotTest >> testInstanceMinCountHasFewerHexagons [

	| all |
	all := (MRHexbinPlot points: MRHexbinPlot optionPoints)
		       gridSize: 25;
		       yourself.
	self assert: MRHexbinPlot instanceMinCount patches size < all patches size
]

{ #category : 'tests - square bins' }
MRHexbinPlotTest >> testLabelGivesALegendEntry [

	| plot |
	plot := (MRHexbinPlot xValues: #( 0 1 ) yValues: #( 0 1 ))
		        label: 'a';
		        yourself.
	self assert: (plot legendEntries collect: [ :each | each key ]) equals: #( 'a' )
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLimitsAreTheRegion [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	self assert: hexbin chart xLimits equals: #( 0 4 ).
	self assert: hexbin chart yLimits equals: #( 0 2 )
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLimitsOfRandomDataAreTheRegion [

	| random hexbin region chart |
	random := Random seed: 7.
	chart := MRChart new.
	hexbin := chart addPlotter: (MRHexbinPlot xValues: ((1 to: 50) collect: [ :each | random next ]) yValues: ((1 to: 50) collect: [ :each | random next ])).
	region := hexbin grid region.
	self assert: chart xLimits first equals: region left.
	self assert: chart xLimits last closeTo: region right.
	self assert: chart yLimits last closeTo: region bottom
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLinearXScaleAfterLogXScale [

	| chart hexbin |
	chart := MRChart new.
	hexbin := chart addPlotter: (MRHexbinPlot xValues: #( 1 10 100 ) yValues: #( 1 2 3 )).
	hexbin
		logXScale;
		linearXScale.
	self deny: hexbin isXLogarithmic.
	self assertEmpty: hexbin logAxes
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLogBinsColorTheOrdersOfMagnitude [

	| hexbin |
	hexbin := self hexbinOf: ((1 to: 100) collect: [ :each | 1 @ 1 ]) , ((1 to: 10) collect: [ :each | 2 @ 1 ]) , { (3 @ 1) }.
	hexbin
		colorMap: [ :fraction | Color gray: fraction ];
		logScale.
	self assert: (self patchOf: hexbin at: 2 @ 1) background paint color equals: (Color gray: 0.5)
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLogBinsHideTheEmptyHexagons [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin logScale.
	self assert: (self patchOf: hexbin at: 0 @ 0) background paint color isTransparent.
	self assert: (self patchOf: hexbin at: 0 @ 0) border paint color isTransparent
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLogScaleBinsTheLogarithms [

	| hexbin |
	hexbin := MRHexbinPlot xValues: #( 1 10 100 ) yValues: #( 0 1 2 ).
	hexbin
		gridColumns: 2 rows: 2;
		logXScale.
	self
		assert: ((hexbin patches select: [ :each | each count = 1 ]) collect: [ :each | each center x rounded ] as: Array)
		equals: #( 1 10 100 )
]

{ #category : 'tests - errors' }
MRHexbinPlotTest >> testLogScaleOfNegativeValuesRaisesError [

	| hexbin |
	hexbin := MRHexbinPlot xValues: #( 0 1 ) yValues: #( 1 2 ).
	self
		should: [ hexbin logXScale ]
		raise: Error
		whoseDescriptionIncludes: 'positive'
		description: 'zero has no logarithm'
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLogScalePutsTheChartOnALogScale [

	| chart hexbin |
	chart := MRChart new.
	hexbin := chart addPlotter: (MRHexbinPlot xValues: #( 1 10 100 ) yValues: #( 1 2 3 )).
	hexbin logXScale.
	self assert: chart xScale equals: #log.
	self assert: chart yScale equals: #linear
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLogScaleRegionIsInDataCoordinates [

	| hexbin |
	hexbin := MRHexbinPlot xValues: #( 1 10 100 ) yValues: #( 0 1 2 ).
	hexbin
		region: (10 @ 0 corner: 1000 @ 2);
		gridColumns: 2 rows: 2;
		logXScale.
	self assert: (hexbin patches inject: 0 into: [ :sum :each | sum + each count ]) equals: 2
]

{ #category : 'tests' }
MRHexbinPlotTest >> testLogYScalePutsTheChartYOnALogScale [

	| chart hexbin |
	chart := MRChart new.
	hexbin := chart addPlotter: (MRHexbinPlot xValues: #( 1 2 3 ) yValues: #( 1 10 100 )).
	hexbin logYScale.
	self assert: chart yScale equals: #log.
	self assert: chart xScale equals: #linear
]

{ #category : 'tests' }
MRHexbinPlotTest >> testMinCountAppliesToC [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin
		cValues: #( 10 20 7 );
		minCount: 2.
	self assert: (hexbin patches collect: [ :each | each center ] as: Array) equals: { (1 @ 1) }
]

{ #category : 'tests' }
MRHexbinPlotTest >> testMinCountHidesTheHexagonsWithFewerPoints [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin minCount: 1.
	self assert: hexbin patches size equals: 2.
	hexbin minCount: 2.
	self assert: (hexbin patches collect: [ :each | each center ] as: Array) equals: { (1 @ 1) }
]

{ #category : 'tests' }
MRHexbinPlotTest >> testNoSeamBetweenHexagonsOfTheSameColor [
	"The plot area, white, would show between the antialiased edges of the hexagons, by up to 16 levels of 255. Three levels are left to rounding."

	| hexbin chart color form area |
	color := MRQualitativePalette set1 colorAt: 2.
	chart := MRChart new
		         extent: 400 @ 400;
		         yourself.
	hexbin := chart addPlotter: (MRHexbinPlot xValues: #( 0 4 ) yValues: #( 0 2 )).
	hexbin
		gridColumns: 7 rows: 3;
		colorMap: [ :fraction | color ].
	form := chart asForm.
	area := (chart plotBounds insetBy: 3) rounded.
	self assert: ((area left to: area right) allSatisfy: [ :eachX |
		 (area top to: area bottom) allSatisfy: [ :eachY | self is: (form colorAt: eachX @ eachY) within: 3 of: color ] ])
]

{ #category : 'tests - instances' }
MRHexbinPlotTest >> testPointsCountsEveryPoint [

	self
		assert: ((MRHexbinPlot points: {
			  (0 @ 0).
			  (0 @ 0).
			  (1 @ 1) }) patches inject: 0 into: [ :sum :each | sum + each count ])
		equals: 3
]

{ #category : 'tests' }
MRHexbinPlotTest >> testPointsOutOfTheRegionAreNotCounted [

	| hexbin |
	hexbin := self hexbinOf: self threePoints , { (10 @ 10) }.
	self assert: (hexbin patches inject: 0 into: [ :sum :each | sum + each count ]) equals: 3
]

{ #category : 'tests' }
MRHexbinPlotTest >> testReductionReplacesTheMean [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin
		cValues: #( 10 20 7 );
		reduction: [ :values | values max ].
	self assert: (self patchOf: hexbin at: 1 @ 1) amount equals: 20
]

{ #category : 'tests' }
MRHexbinPlotTest >> testRegionIsTheOneOfTheDataByDefault [

	| hexbin |
	hexbin := MRHexbinPlot xValues: #( 1 2 5 ) yValues: #( -1 3 2 ).
	self assert: hexbin grid region equals: (1 @ -1 corner: 5 @ 3)
]

{ #category : 'tests' }
MRHexbinPlotTest >> testRegionOfEqualValuesIsWidened [

	| hexbin |
	hexbin := MRHexbinPlot xValues: #( 10 10 ) yValues: #( 0 0 ).
	self assert: hexbin grid region equals: (9 @ -0.1 corner: 11 @ 0.1)
]

{ #category : 'tests - square bins' }
MRHexbinPlotTest >> testSquareBinsCountThePointsInRectangles [

	| plot |
	plot := (MRHexbinPlot xValues: #( 0 0.1 1 2 ) yValues: #( 0 0.1 1 2 ))
		        squareBins;
		        gridSize: 2;
		        yourself.
	plot compute.
	self assert: plot grid size equals: 4.
	self assert: plot counts equals: #( 2 0 0 2 )
]

{ #category : 'tests' }
MRHexbinPlotTest >> testVMinAndVMaxAreTheEndsOfTheColorMap [

	| hexbin |
	hexbin := self hexbinOf: self threePoints.
	hexbin
		colorMap: [ :fraction | Color gray: fraction ];
		vMin: 1;
		vMax: 3.
	self assert: (self patchOf: hexbin at: 1 @ 1) background paint color equals: (Color gray: 0.5).
	self assert: (self patchOf: hexbin at: 0 @ 0) background paint color equals: Color black
]

{ #category : 'tests' }
MRHexbinPlotTest >> threePoints [
	"Two points in the hexagon of 1 @ 1, one in the hexagon of 2.5 @ 1.5."

	^ {
		  (1 @ 1).
		  (1.1 @ 1.1).
		  (2.5 @ 1.5) }
]
