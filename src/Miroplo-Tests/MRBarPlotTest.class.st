"
I check `MRBarPlot`, as `MRChart>>barXValues:heightValues:` and `MRChart>>barhYValues:widthValues:` create it: the rectangle of each bar (position, width, bottom, alignment, orientation), the broadcasting of settings given once, categories and tick labels, styles, legend entries, sticky bottoms and log scale.

## Implementation Notes

- My fixture has three bars at 1, 2 and 3, 4, 5 and 6 high, with the default width 0.8.
- The bar plot is not in a figure: the bars are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRBarPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRBarPlotTest >> bars [
	"Three bars at 1, 2 and 3, 4, 5 and 6 high."

	^ MRBarPlot new
		  xValues: #( 1 2 3 ) heightValues: #( 4 5 6 );
		  yourself
]

{ #category : 'tests' }
MRBarPlotTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRBarPlotTest >> testAlphaMakesTheBarsTransparent [

	self assert: ((self bars
		  alpha: 0.5;
		  yourself) patches first background paint color alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testBarhYWidthAnswersHorizontalBars [

	| bars |
	bars := MRBarPlot barhYValues: #( 1 2 ) widthValues: #( 3 4 ).
	self assert: bars orientation equals: #horizontal.
	self assert: bars positions equals: #( 1 2 ).
	self assert: bars patches second dataBounds corner x equals: 4
]

{ #category : 'tests' }
MRBarPlotTest >> testBarsAreBelowTheGrid [

	self deny: self bars isAboveGrid
]

{ #category : 'tests' }
MRBarPlotTest >> testBarsAreCenteredOnTheirPositionsAndEightTenthsWide [

	self assert: self bars patches first dataBounds equals: (0.6 @ 0 corner: 1.4 @ 4)
]

{ #category : 'tests' }
MRBarPlotTest >> testBarsHaveNoOutlineByDefault [

	self assert: self bars patches first border width equals: 0
]

{ #category : 'tests' }
MRBarPlotTest >> testBarsKnowTheirIndexAndHeight [

	| bar |
	bar := self bars patches second.
	self assert: bar bin equals: 2.
	self assert: bar amount equals: 5
]

{ #category : 'tests' }
MRBarPlotTest >> testBarsTakeTheFirstColorOfTheCycle [

	self assert: self bars patches first background paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRBarPlotTest >> testBottomsAreStickyOnTheValueAxis [

	| bars |
	bars := self bars
		        bottom: 1;
		        yourself.
	self assert: (bars stickyValuesOn: #y) equals: #( 1 ).
	self assert: (bars stickyValuesOn: #x) isEmpty
]

{ #category : 'tests' }
MRBarPlotTest >> testCategoriesArePositionedFromZero [

	| bars |
	bars := MRBarPlot new
		        xValues: #( 'apple' 'cherry' 'apple' ) heightValues: #( 1 2 3 );
		        yourself.
	self assert: bars positions equals: #( 0 1 0 ).
	self assert: bars patches first dataBounds equals: (-0.4 @ 0 corner: 0.4 @ 1)
]

{ #category : 'tests' }
MRBarPlotTest >> testCategoriesAreTheTicksOfThePositionAxis [

	| bars |
	bars := MRBarPlot new
		        xValues: #( 'apple' 'cherry' 'apple' ) heightValues: #( 1 2 3 );
		        yourself.
	self assert: (bars managedTicksOn: #x) equals: {
		(0 -> 'apple').
		(1 -> 'cherry') }.
	self assert: (bars managedTicksOn: #y) isNil
]

{ #category : 'tests' }
MRBarPlotTest >> testChartBarhAddsHorizontalBars [

	| bars |
	bars := (MRChart new barhYValues: #( 1 2 ) widthValues: #( 3 4 ))
		        width: 1 / 2;
		        yourself.
	self assert: bars orientation equals: #horizontal.
	self assert: bars patches second dataBounds equals: (0 @ (7 / 4) corner: 4 @ (9 / 4))
]

{ #category : 'tests' }
MRBarPlotTest >> testColorPerBar [

	self
		assert: ((self bars
			  color: {
	Color red.
	Color blue.
	Color red };
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			Color red.
			Color blue.
			Color red }
]

{ #category : 'tests' }
MRBarPlotTest >> testEdgeAlignStartsTheBarsAtTheirPositions [

	self
		assert: (self bars
			 align: #edge;
			 yourself) patches first dataBounds
		equals: (1 @ 0 corner: 1.8 @ 4)
]

{ #category : 'tests' }
MRBarPlotTest >> testEdgeColorAndLineWidthOutlineTheBars [

	| bar |
	bar := (self bars edgeColor: Color white;
		        lineWidth: 0.7;
		        yourself) patches first.
	self assert: bar border paint color equals: Color white.
	self assert: (bar border width closeTo: 0.7 * self ppp)
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testGroupedInstancesAreShiftedByTheirWidth [

	self
		assert: ({
			 MRBarPlot instanceBillDepths.
			 MRBarPlot instanceBillLengths.
			 MRBarPlot instanceFlipperLengths } collect: [ :each | each positions first ])
		equals: #( 0 0.25 0.5 )
]

{ #category : 'tests' }
MRBarPlotTest >> testHandlersAreKeptWhenTheBarsAreRebuilt [

	| bars clicked |
	bars := self bars.
	clicked := nil.
	bars whenPatch: BlClickEvent do: [ :event :bar | clicked := bar ].
	bars color: Color red.
	BlEvent fireEvent: BlClickEvent new target: bars patches second.
	self assert: clicked identicalTo: bars patches second
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testHeightsOfAnotherSizeRaiseError [

	self should: [ MRBarPlot new xValues: #( 1 2 3 ) heightValues: #( 1 2 ) ] raise: Error
]

{ #category : 'tests' }
MRBarPlotTest >> testHorizontalBottomsAreStickyOnTheXAxis [

	self
		assert: ((self bars
			  orientation: #horizontal;
			  yourself) stickyValuesOn: #x)
		equals: #( 0 )
]

{ #category : 'tests' }
MRBarPlotTest >> testHorizontalSwapsTheCoordinates [

	self
		assert: (self bars
			 orientation: #horizontal;
			 yourself) patches first dataBounds
		equals: (0 @ 0.6 corner: 4 @ 1.4)
]

{ #category : 'tests' }
MRBarPlotTest >> testHorizontalTicksAreOnTheYAxis [

	| bars |
	bars := self bars
		        orientation: #horizontal;
		        tickLabel: #( 'a' 'b' 'c' );
		        yourself.
	self assert: (bars managedTicksOn: #x) isNil.
	self assert: (bars managedTicksOn: #y) size equals: 3
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstanceAboveAverageMassStandsOnTheBelowOne [

	self
		assert: MRBarPlot instanceAboveAverageMass patches first dataBounds origin y
		equals: MRBarPlot instanceBelowAverageMass patches first dataBounds corner y
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstanceBillLengthsLabelsTheTicksWithTheSpecies [

	self
		assert: ((MRBarPlot instanceBillLengths managedTicksOn: #x) collect: [ :each | each value ] as: Array)
		equals: #( 'Adelie' 'Chinstrap' 'Gentoo' )
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstanceHorizontalBarsLabelsTheYAxis [

	self assert: (MRBarPlot instanceHorizontalBars managedTicksOn: #y) size equals: 5
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstanceInteractiveBarsShowsTheClickedBarInTheTitle [

	| chart bars |
	chart := MRChart new.
	bars := chart addPlotter: MRBarPlot instanceInteractiveBars.
	BlEvent fireEvent: BlClickEvent new target: bars patches second.
	self assert: chart title equals: 'blueberry: 100'
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstancePlotTypeHasEightBars [

	self assert: MRBarPlot instancePlotType patches size equals: 8
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstanceThreeBarsHasAPositionPerFruit [

	self assert: MRBarPlot instanceThreeBars positions equals: #( 0 1 2 )
]

{ #category : 'tests' }
MRBarPlotTest >> testLabelGivesOneLegendEntry [

	self
		assert: ((self bars
			  label: 'data';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'data' )
]

{ #category : 'tests' }
MRBarPlotTest >> testLabelPerBarGivesAnEntryPerBarButHidesUnderscoreLabels [

	self
		assert: ((self bars
			  label: #( 'red' 'blue' '_red' );
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'red' 'blue' )
]

{ #category : 'tests' }
MRBarPlotTest >> testLegendSwatchHasTheColorOfItsBar [

	self
		assert: (self bars
			 color: {
	Color red.
	Color blue.
	Color green };
			 label: #( 'red' 'blue' 'green' );
			 yourself) legendEntries second value background paint color
		equals: Color blue
]

{ #category : 'tests' }
MRBarPlotTest >> testLogPutsTheValueAxisOnALogScale [

	self assert: self bars logAxes isEmpty.
	self
		assert: (self bars
			 log: true;
			 yourself) logAxes
		equals: #( #y ).
	self
		assert: (self bars
			 log: true;
			 orientation: #horizontal;
			 yourself) logAxes
		equals: #( #x )
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testMixedNumbersAndCategoriesRaiseError [

	self should: [ MRBarPlot new xValues: #( 1 'apple' ) heightValues: #( 1 2 ) ] raise: Error
]

{ #category : 'tests' }
MRBarPlotTest >> testNegativeWidthWithEdgeAlignEndsTheBarsAtTheirPositions [

	self
		assert: (self bars
			 align: #edge;
			 width: -4 / 5;
			 yourself) patches first dataBounds
		equals: (1 / 5 @ 0 corner: 1 @ 4)
]

{ #category : 'tests' }
MRBarPlotTest >> testNoLabelGivesNoLegendEntry [

	self assert: self bars legendEntries isEmpty
]

{ #category : 'tests' }
MRBarPlotTest >> testNumericPositionsLetTheChartChooseTheTicks [

	self assert: (self bars managedTicksOn: #x) isNil
]

{ #category : 'tests' }
MRBarPlotTest >> testOneBarPerValue [

	self assert: self bars patches size equals: 3
]

{ #category : 'tests' }
MRBarPlotTest >> testOneHeightIsSharedByAllBars [

	self
		assert: ((MRBarPlot new
			  xValues: #( 1 2 3 ) heightValues: 2;
			  yourself) patches collect: [ :each | each amount ] as: Array)
		equals: #( 2 2 2 )
]

{ #category : 'tests' }
MRBarPlotTest >> testResults [

	| bars |
	bars := self bars.
	self assert: bars positions equals: #( 1 2 3 ).
	self assert: bars dataValues equals: #( 4 5 6 )
]

{ #category : 'tests' }
MRBarPlotTest >> testTickLabelLabelsTheBarsAtTheirPositions [

	self
		assert: ((self bars
			  tickLabel: #( 'a' 'b' 'c' );
			  yourself) managedTicksOn: #x)
		equals: {
			(1 -> 'a').
			(2 -> 'b').
			(3 -> 'c') }
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testUnknownAlignRaisesError [

	self should: [ self bars align: #middle ] raise: Error
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testUnknownOrientationRaisesError [

	self should: [ self bars orientation: #diagonal ] raise: Error
]

{ #category : 'tests' }
MRBarPlotTest >> testWidthAndBottom [

	self
		assert: (self bars
			 width: 0.5;
			 bottom: 1;
			 yourself) patches first dataBounds
		equals: (0.75 @ 1 corner: 1.25 @ 5)
]

{ #category : 'tests' }
MRBarPlotTest >> testWidthAndBottomPerBar [

	self
		assert: (self bars
			 width: #( 0.5 1 2 );
			 bottom: #( 0 1 2 );
			 yourself) patches last dataBounds
		equals: (2 @ 2 corner: 4 @ 8)
]
