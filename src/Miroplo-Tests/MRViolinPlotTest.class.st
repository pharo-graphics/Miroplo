"
I check `MRViolinPlot`, as `MRViolinPlot class>>values:` and `MRViolinPlot class>>values:positions:` create it: the bodies (shape, positions, widths, sides, orientation, resolution), the lines at the extrema, means, medians and quantiles, colors, line widths and alpha, the drawing order, the legend entry and handlers, and the sample instances.

## Implementation Notes

- My fixture draws two violins of three and four values with 5 points each, so that body vertices can be listed. The violins are not in a figure: patches are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRViolinPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRViolinPlotTest >> testAddPlotterAddsTheViolinsAtTheirPositions [

	| chart violins |
	chart := MRChart new.
	violins := chart addPlotter: (MRViolinPlot values: #( #( 1 2 3 ) #( 2 4 4 6 ) ) positions: #( 2 4 )).
	self assert: chart plotters last identicalTo: violins.
	self assert: violins positions equals: #( 2 4 )
]

{ #category : 'tests' }
MRViolinPlotTest >> testAlphaSetsTheOpacityOfTheBodies [

	self assert: (((self violinsWith: [ :violins | violins alpha: 0.9 ]) parts at: #bodies) first background paint color alpha
		 closeTo: 0.9
		 precision: 0.01)
]

{ #category : 'tests' }
MRViolinPlotTest >> testBandwidthIsGivenToTheStatistics [

	self assert: (self violinsWith: [ :violins | violins bandwidth: 0.5 ]) statistics first factor equals: 0.5
]

{ #category : 'tests' }
MRViolinPlotTest >> testBeVerticalAfterBeHorizontalStandsTheViolinsUp [

	self deny: (self violins
		 beHorizontal;
		 beVertical;
		 isHorizontal)
]

{ #category : 'tests' }
MRViolinPlotTest >> testBodiesAreTheCycleColorWithAlpha [

	| color |
	color := (self violins parts at: #bodies) first background paint color.
	self assert: (color alpha closeTo: 0.3 precision: 0.01).
	self assert: (color alpha: 1) equals: ((MRPalette default colorAt: 1) alpha: 1)
]

{ #category : 'tests' }
MRViolinPlotTest >> testBodyIsAClosedPolygonThroughBothSidesOfTheDensity [

	| body |
	body := (self violins parts at: #bodies) first.
	self assert: body isClosed.
	self assert: (self verticesOf: body) size equals: 10.
	self assert: (self ysOf: body) equals: #( 1 1.5 2 2.5 3 3 2.5 2 1.5 1 )
]

{ #category : 'tests' }
MRViolinPlotTest >> testBodyIsHalfTheWidthWideAtTheHighestDensity [

	| xs |
	xs := self xsOf: (self violins parts at: #bodies) first.
	self assert: ((xs at: 3) closeTo: 0.75).
	self assert: ((xs at: 8) closeTo: 1.25).
	self assert: xs min equals: (xs at: 3)
]

{ #category : 'tests - ticks' }
MRViolinPlotTest >> testChartShowsATickUnderEachViolin [

	| chart violins |
	violins := MRViolinPlot instanceWideViolins.
	violins positions: #( 1.5 3 7 ).
	chart := MRChart new.
	chart addPlotter: violins.
	self assert: (chart ticks select: [ :each | each axis = #x ] thenCollect: [ :each | each location ]) asArray equals: #( 1.5 3 7 )
]

{ #category : 'tests - instances' }
MRViolinPlotTest >> testCustomInstancesHaveSixViolins [

	self assert: MRViolinPlot instanceCustomFour statistics size equals: 6.
	self assert: MRViolinPlot instanceHorizontalCustomFour statistics size equals: 6
]

{ #category : 'tests' }
MRViolinPlotTest >> testExtremaAreShownByDefault [

	| parts |
	parts := self violins parts.
	self assert: (self verticesOf: (parts at: #maxima) first) equals: {
		(0.875 @ 3).
		(1.125 @ 3) }.
	self assert: (self verticesOf: (parts at: #minima) second) equals: {
		(1.875 @ 2).
		(2.125 @ 2) }.
	self assert: (self verticesOf: (parts at: #bars) first) equals: {
		(1 @ 1).
		(1 @ 3) }
]

{ #category : 'tests' }
MRViolinPlotTest >> testExtremaOfOneSideReachThePositionAndHalfTheWidth [

	self assert: (self verticesOf: ((self violinsWith: [ :violins | violins side: #low ]) parts at: #maxima) first) equals: {
		(0.75 @ 3).
		(1 @ 3) }
]

{ #category : 'tests' }
MRViolinPlotTest >> testFaceColorCanBeGivenPerViolin [

	self
		assert: (((self violinsWith: [ :violins | violins faceColor: {
	Color red.
	Color green } ]) parts at: #bodies) collect: [ :each |
			 each background paint color alpha: 1 ])
		equals: {
			Color red.
			Color green }
]

{ #category : 'tests - instances' }
MRViolinPlotTest >> testHalvesInstancesAreOnBothSides [

	self assert: MRViolinPlot instanceLowHalves statistics size equals: 4.
	self assert: MRViolinPlot instanceHighHalves statistics size equals: 4
]

{ #category : 'tests' }
MRViolinPlotTest >> testHandlersAreKeptWhenTheViolinsAreRebuilt [

	| violins clicked |
	violins := self violins.
	clicked := nil.
	violins whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	violins showMeans: true.
	BlEvent fireEvent: BlClickEvent new target: (violins parts at: #bodies) first.
	self assert: clicked identicalTo: (violins parts at: #bodies) first
]

{ #category : 'tests' }
MRViolinPlotTest >> testHighSideKeepsTheHalfAboveThePosition [

	| xs |
	xs := self xsOf: ((self violinsWith: [ :violins | violins side: #high ]) parts at: #bodies) first.
	self assert: xs min equals: 1.
	self assert: (xs max closeTo: 1.25)
]

{ #category : 'tests' }
MRViolinPlotTest >> testHorizontalSwapsTheCoordinates [

	| body |
	body := ((self violinsWith: [ :violins | violins beHorizontal ]) parts at: #bodies) first.
	self assert: (self xsOf: body) equals: #( 1 1.5 2 2.5 3 3 2.5 2 1.5 1 )
]

{ #category : 'tests - ticks' }
MRViolinPlotTest >> testHorizontalTicksAreOnTheYAxis [

	| violins |
	violins := MRViolinPlot instanceWideViolins.
	violins beHorizontal.
	self assert: (violins managedTicksOn: #x) isNil.
	self assert: ((violins managedTicksOn: #y) collect: [ :each | each key ] as: Array) equals: #( 2 4 6 )
]

{ #category : 'tests - instances' }
MRViolinPlotTest >> testInstanceWideViolinsIsAtItsPositions [

	self assert: MRViolinPlot instanceWideViolins positions equals: #( 2 4 6 )
]

{ #category : 'tests' }
MRViolinPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self violinsWith: [ :violins | violins label: 'samples' ]) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'samples' )
]

{ #category : 'tests' }
MRViolinPlotTest >> testLineColorColorsTheLines [

	self
		assert: ((self violinsWith: [ :violins | violins lineColor: Color black ]) parts at: #bars) first border paint color
		equals: Color black
]

{ #category : 'tests' }
MRViolinPlotTest >> testLineWidthSetsTheWidthOfTheLines [

	self assert:
		(((self violinsWith: [ :violins | violins lineWidth: 3 ]) parts at: #bars) first border width closeTo:
			 3 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRViolinPlotTest >> testLinesAreDrawnAboveTheBodies [

	| violins |
	violins := self violins.
	self assert: violins patches first identicalTo: (violins parts at: #bodies) first.
	self assert: violins patches last identicalTo: (violins parts at: #bars) last
]

{ #category : 'tests' }
MRViolinPlotTest >> testLinesAreTheCycleColor [

	| line |
	line := (self violins parts at: #bars) first.
	self assert: line border paint color equals: (MRPalette default colorAt: 1).
	self assert: (line border width closeTo: 1.5 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRViolinPlotTest >> testLowSideKeepsTheHalfBelowThePosition [

	| xs |
	xs := self xsOf: ((self violinsWith: [ :violins | violins side: #low ]) parts at: #bodies) first.
	self assert: xs max equals: 1.
	self assert: (xs min closeTo: 0.75)
]

{ #category : 'tests' }
MRViolinPlotTest >> testMeansAndMediansAreHiddenByDefault [

	| parts |
	parts := self violins parts.
	self assert: (parts at: #means) isEmpty.
	self assert: (parts at: #medians) isEmpty.
	self assert: (parts at: #quantiles) isEmpty
]

{ #category : 'tests' }
MRViolinPlotTest >> testNoLabelGivesNoLegendEntry [

	self assert: self violins legendEntries isEmpty
]

{ #category : 'tests - ticks' }
MRViolinPlotTest >> testNoTicksOnTheValueAxis [

	self assert: (MRViolinPlot instanceWideViolins managedTicksOn: #y) isNil
]

{ #category : 'tests' }
MRViolinPlotTest >> testOneBodyPerDataset [

	self assert: (self violins parts at: #bodies) size equals: 2
]

{ #category : 'tests' }
MRViolinPlotTest >> testOneCollectionOfNumbersIsOneViolin [

	self
		assert: ((MRViolinPlot new
			  values: #( 1 2 3 );
			  yourself) parts at: #bodies) size
		equals: 1
]

{ #category : 'tests' }
MRViolinPlotTest >> testPointsSetTheResolutionOfTheBodies [

	self assert: (self verticesOf: ((self violinsWith: [ :violins | violins points: 20 ]) parts at: #bodies) first) size equals: 40
]

{ #category : 'tests - errors' }
MRViolinPlotTest >> testPositionsOfAnotherSizeRaiseError [

	self should: [ self violins positions: #( 1 2 3 ) ] raise: Error
]

{ #category : 'tests' }
MRViolinPlotTest >> testPositionsPlaceTheViolins [

	| xs |
	xs := self xsOf: ((self violinsWith: [ :violins | violins positions: #( 10 20 ) ]) parts at: #bodies) second.
	self assert: (xs max + xs min / 2 closeTo: 20)
]

{ #category : 'tests' }
MRViolinPlotTest >> testQuantilesCanDifferPerViolin [

	| lines |
	lines := (self violinsWith: [ :violins | violins quantiles: #( #( 0.5 ) #(  ) ) ]) parts at: #quantiles.
	self assert: lines size equals: 1.
	self assert: (self verticesOf: lines first) equals: {
		(0.875 @ 2).
		(1.125 @ 2) }
]

{ #category : 'tests' }
MRViolinPlotTest >> testQuantilesDrawALineAtEachQuantile [

	self assert: ((self violinsWith: [ :violins | violins quantiles: #( 0.25 0.75 ) ]) parts at: #quantiles) size equals: 4
]

{ #category : 'tests' }
MRViolinPlotTest >> testShowExtremaFalseHidesThem [

	| parts |
	parts := (self violinsWith: [ :violins | violins showExtrema: false ]) parts.
	self assert: (#( #maxima #minima #bars ) allSatisfy: [ :each | (parts at: each) isEmpty ])
]

{ #category : 'tests' }
MRViolinPlotTest >> testShowMeansDrawsALineAtEachMean [

	self
		assert:
		(((self violinsWith: [ :violins | violins showMeans: true ]) parts at: #means) collect: [ :each | (self ysOf: each) first ])
		equals: #( 2 4 )
]

{ #category : 'tests' }
MRViolinPlotTest >> testShowMediansDrawsALineAtEachMedian [

	self
		assert:
		(((self violinsWith: [ :violins | violins showMedians: true ]) parts at: #medians) collect: [ :each | (self ysOf: each) first ])
		equals: #( 2 4 )
]

{ #category : 'tests - ticks' }
MRViolinPlotTest >> testTicksAreAtThePositions [

	self assert: (MRViolinPlot instanceWideViolins managedTicksOn: #x) asArray equals: {
		(2 -> '2').
		(4 -> '4').
		(6 -> '6') }
]

{ #category : 'tests - errors' }
MRViolinPlotTest >> testUnknownSideRaisesError [

	self should: [ self violins side: #middle ] raise: Error
]

{ #category : 'tests - data' }
MRViolinPlotTest >> testValuesGiveOneViolinPerCollection [

	self assert: (MRViolinPlot values: #( #( 1 2 3 ) #( 4 5 6 ) )) statistics size equals: 2
]

{ #category : 'tests - instances' }
MRViolinPlotTest >> testValuesOfNumbersCreateOneViolin [

	self assert: (MRViolinPlot values: #( 1 2 3 )) statistics size equals: 1
]

{ #category : 'tests - data' }
MRViolinPlotTest >> testValuesPositionsPlaceTheViolins [

	self assert: (MRViolinPlot values: #( #( 1 2 3 ) #( 4 5 6 ) ) positions: #( 10 20 )) positions equals: #( 10 20 )
]

{ #category : 'tests' }
MRViolinPlotTest >> testViolinsTakeTheNextColorOfTheCycle [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	self assert: ((chart addPlotter: (MRViolinPlot values: #( 1 2 3 ))) parts at: #bars) first border paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - errors' }
MRViolinPlotTest >> testWidthsOfAnotherSizeRaiseError [

	self should: [ self violins widths: #( 1 2 3 ) ] raise: Error
]

{ #category : 'tests' }
MRViolinPlotTest >> testWidthsSetTheWidthOfEachViolin [

	| bodies |
	bodies := (self violinsWith: [ :violins | violins widths: #( 2 1 ) ]) parts at: #bodies.
	self assert: ((self xsOf: bodies first) max closeTo: 2).
	self assert: ((self xsOf: bodies second) max closeTo: 2.5)
]

{ #category : 'tests' }
MRViolinPlotTest >> verticesOf: aPatch [

	^ aPatch dataVertices asArray
]

{ #category : 'tests' }
MRViolinPlotTest >> violins [
	"Two violins: 1, 2, 3 (median and mean 2) and 2, 4, 4, 6 (median and mean 4), with 5 points each."

	^ MRViolinPlot new
		  points: 5;
		  values: #( #( 1 2 3 ) #( 2 4 4 6 ) );
		  yourself
]

{ #category : 'tests' }
MRViolinPlotTest >> violinsWith: aBlock [

	^ self violins
		  in: aBlock;
		  yourself
]

{ #category : 'tests' }
MRViolinPlotTest >> xsOf: aPatch [

	^ (self verticesOf: aPatch) collect: [ :each | each x ]
]

{ #category : 'tests' }
MRViolinPlotTest >> ysOf: aPatch [

	^ (self verticesOf: aPatch) collect: [ :each | each y ]
]
