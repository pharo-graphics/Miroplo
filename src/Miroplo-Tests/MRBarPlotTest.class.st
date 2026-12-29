"
I test `MRBarPlot` and `MRBarSeries`: the groups of bars (categories, positions, width shared by the series, alignment, stacking, orientation), the single-series shortcuts, the styles and legend entries of the series, ticks, sticky bottoms and log scale.

- `bars` is one series of three bars at 1, 2 and 3, 4, 5 and 6 high; `penguins` two series over three islands.
- The plots are not in a figure: the bars are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRBarPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'helpers' }
MRBarPlotTest >> alphasOf: aBars series: anIndex [

	^ (aBars patches
		   select: [ :each | each dataset = anIndex ]
		   thenCollect: [ :each | each background paint color alpha roundTo: 0.01 ]) asSet
]

{ #category : 'tests' }
MRBarPlotTest >> bars [
	"Three bars at 1, 2 and 3, 4, 5 and 6 high."

	^ MRBarPlot new
		  xValues: #( 1 2 3 ) heightValues: #( 4 5 6 );
		  yourself
]

{ #category : 'helpers' }
MRBarPlotTest >> penguinTable [

	^ #( #( 'Species' 'Bill Depth' 'Bill Length' ) #( 'Adelie' 18.35 38.79 ) #( 'Chinstrap' 18.43 48.83 ) )
]

{ #category : 'running' }
MRBarPlotTest >> penguins [
	"Answer two series, males and females, over three islands."

	| bars |
	bars := MRBarPlot categories: #( 'Torgersen' 'Biscoe' 'Dream' ).
	bars
		addSeries: 'Male' heightValues: #( 4 5 4 );
		addSeries: 'Female' heightValues: #( 3 4 3 ).
	^ bars
]

{ #category : 'tests' }
MRBarPlotTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests - shares' }
MRBarPlotTest >> testAbsoluteAndEqualWidthsByDefault [

	| bars |
	bars := (MRBarPlot categories: #( a ))
		        addSeries: 'x' heightValues: #( 5 );
		        normalized;
		        absolute;
		        proportionalWidths;
		        equalWidths;
		        yourself.
	bars compute.
	self assert: (bars heightOf: bars series first at: 1) equals: 5.
	self assert: bars positions equals: #( 0 )
]

{ #category : 'tests' }
MRBarPlotTest >> testAddSeriesAnswersTheSeries [

	| bars series |
	bars := MRBarPlot categories: #( 'a' 'b' ).
	series := bars addSeries: 'count' heightValues: #( 1 2 ).
	self assert: series label equals: 'count'.
	self assert: series heights equals: #( 1 2 ).
	self assert: bars series asArray equals: { series }
]

{ #category : 'tests' }
MRBarPlotTest >> testAlphaMakesTheBarsTransparent [

	self assert: ((self bars
		  alpha: 0.5;
		  yourself) patches first background paint color alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests - gap' }
MRBarPlotTest >> testBarGapIsZeroByDefault [

	| bars |
	bars := MRBarPlot positions: #( 0 ).
	bars
		addSeries: 'a' heightValues: #( 1 );
		addSeries: 'b' heightValues: #( 2 ).
	self assert: bars patches first dataBounds right equals: bars patches second dataBounds left
]

{ #category : 'tests - gap' }
MRBarPlotTest >> testBarGapKeepsTheGroupsCentered [

	| bars lefts rights |
	bars := MRBarPlot basePenguinAttributes.
	bars barGap: 0.3.
	lefts := bars patches select: [ :each | each bin = 2 ] thenCollect: [ :each | each dataBounds left ].
	rights := bars patches select: [ :each | each bin = 2 ] thenCollect: [ :each | each dataBounds right ].
	self assert: (lefts min + rights max / 2 closeTo: 1)
]

{ #category : 'tests - gap' }
MRBarPlotTest >> testBarGapLeavesAFractionOfEachSlotEmpty [

	| bars |
	bars := MRBarPlot positions: #( 0 ).
	bars
		width: 1;
		barGap: 0.5;
		addSeries: 'a' heightValues: #( 1 );
		addSeries: 'b' heightValues: #( 2 ).
	self assert: bars patches first dataBounds equals: (-0.375 @ 0 corner: -0.125 @ 1).
	self assert: bars patches second dataBounds equals: (0.125 @ 0 corner: 0.375 @ 2)
]

{ #category : 'tests - gap' }
MRBarPlotTest >> testBarGapNarrowsTheStackedColumns [

	| bars |
	bars := MRBarPlot positions: #( 0 ).
	bars
		width: 0.8;
		barGap: 0.5;
		beStacked;
		addSeries: 'a' heightValues: #( 1 );
		addSeries: 'b' heightValues: #( 2 ).
	self assert: bars patches first dataBounds equals: (-0.1 @ 0 corner: 0.1 @ 1).
	self assert: bars patches second dataBounds equals: (-0.1 @ 1 corner: 0.1 @ 3)
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testBarGapOfOneRaisesError [

	self
		should: [ MRBarPlot basePenguinAttributes barGap: 1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The bar gap is a fraction of a slot, from 0 to less than 1' ]
]

{ #category : 'tests - bar width' }
MRBarPlotTest >> testBarWidthKeepsItsWidthWhenSeriesAreAdded [

	| bars |
	bars := self twoSeriesAtZero.
	bars barWidth: 0.25.
	bars addSeries: 'c' heightValues: #( 3 ).
	bars patches do: [ :each | self assert: each dataBounds width equals: 0.25 ]
]

{ #category : 'tests - bar width' }
MRBarPlotTest >> testBarWidthPerGroup [

	| bars |
	bars := MRBarPlot positions: #( 0 2 ).
	bars
		addSeries: 'a' heightValues: #( 1 1 );
		barWidth: #( 0.5 1 );
		beStacked.
	self assert: (bars patches collect: [ :each | each dataBounds width ] as: Array) equals: #( 0.5 1 )
]

{ #category : 'tests - bar width' }
MRBarPlotTest >> testBarWidthSetsTheWidthOfAStackedColumn [

	| bars |
	bars := self twoSeriesAtZero.
	bars
		barWidth: 0.5;
		beStacked.
	self assert: bars patches first dataBounds equals: (-0.25 @ 0 corner: 0.25 @ 1).
	self assert: bars patches second dataBounds equals: (-0.25 @ 1 corner: 0.25 @ 3)
]

{ #category : 'tests - bar width' }
MRBarPlotTest >> testBarWidthSetsTheWidthOfEachGroupedBar [

	| bars |
	bars := self twoSeriesAtZero.
	bars barWidth: 0.25.
	self assert: bars patches first dataBounds equals: (-0.25 @ 0 corner: 0 @ 1).
	self assert: bars patches second dataBounds equals: (0 @ 0 corner: 0.25 @ 2)
]

{ #category : 'tests' }
MRBarPlotTest >> testBarhYWidthAnswersHorizontalBars [

	| bars |
	bars := MRBarPlot barhYValues: #( 1 2 ) widthValues: #( 3 4 ).
	self assert: bars isHorizontal.
	self assert: bars positions equals: #( 1 2 ).
	self assert: bars patches second dataBounds corner x equals: 4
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
MRBarPlotTest >> testBarsKnowTheirSeries [

	self assert: (self penguins patches collect: [ :each | each dataset ] as: Array) equals: #( 1 1 1 2 2 2 )
]

{ #category : 'tests' }
MRBarPlotTest >> testBarsTakeTheFirstColorOfTheCycle [

	self assert: self bars patches first background paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRBarPlotTest >> testBeGroupedPutsStackedSeriesBackSideBySide [

	| bars |
	bars := self penguins
		        beStacked;
		        beGrouped;
		        yourself.
	self deny: bars isStacked.
	self assert: bars patches fourth dataBounds equals: (0 @ 0 corner: 0.4 @ 3)
]

{ #category : 'tests' }
MRBarPlotTest >> testBeVerticalTurnsHorizontalBarsBack [

	| bars |
	bars := self bars
		        beHorizontal;
		        beVertical;
		        yourself.
	self deny: bars isHorizontal.
	self assert: bars patches first dataBounds equals: (0.6 @ 0 corner: 1.4 @ 4)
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
MRBarPlotTest >> testCategoriesNameTheCenterOfTheirGroups [

	self assert: (self penguins managedTicksOn: #x) equals: {
			(0 -> 'Torgersen').
			(1 -> 'Biscoe').
			(2 -> 'Dream') }
]

{ #category : 'tests' }
MRBarPlotTest >> testCategoriesPlaceTheirGroupsFromZero [

	| bars |
	bars := MRBarPlot categories: #( #small #large ).
	bars addSeries: 'count' heightValues: #( 1 2 ).
	self assert: bars positions equals: #( 0 1 ).
	self assert: (bars managedTicksOn: #x) equals: {
			(0 -> 'small').
			(1 -> 'large') }
]

{ #category : 'tests' }
MRBarPlotTest >> testChartBarhAddsHorizontalBars [

	| bars |
	bars := (MRChart new barhYValues: #( 1 2 ) widthValues: #( 3 4 ))
		        width: 1 / 2;
		        yourself.
	self assert: bars isHorizontal.
	self assert: bars patches second dataBounds equals: (0 @ (7 / 4) corner: 4 @ (9 / 4))
]

{ #category : 'tests' }
MRBarPlotTest >> testColorGivesTheColorOfAllTheBarsOfASeries [

	| bars |
	bars := self penguins.
	bars series second color: Color red.
	self assert: ((bars patches select: [ :each | each dataset = 2 ]) collect: [ :each | each background paint color ] as: Set) asArray equals: { Color red }.
	self deny: bars patches first background paint color equals: Color red
]

{ #category : 'tests' }
MRBarPlotTest >> testColorsGiveOneColorPerBar [

	| bars |
	bars := self bars.
	bars series first colors: {
			Color red.
			Color blue.
			Color red }.
	self
		assert: (bars patches collect: [ :each | each background paint color ] as: Array)
		equals: {
				Color red.
				Color blue.
				Color red }
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testCountsOfHueOfAnotherSizeRaisesError [

	self
		should: [ MRBarPlot countsOf: #( #a #b ) hue: #( #x ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The labels and the hue labels must be as many' ]
]

{ #category : 'tests - counts' }
MRBarPlotTest >> testCountsOfHueOneSeriesPerHueLabel [

	| bars |
	bars := MRBarPlot countsOf: #( #a #b #a #c #a ) hue: #( #x #y #y #x #x ).
	self assert: (bars series collect: [ :each | each label ] as: Array) equals: #( #x #y ).
	self assert: bars series first heights equals: #( 2 0 1 ).
	self assert: bars series last heights equals: #( 1 1 0 )
]

{ #category : 'tests - counts' }
MRBarPlotTest >> testCountsOfOneBarPerLabelInOrder [

	| bars |
	bars := MRBarPlot countsOf: #( #b #a #b #c #b ).
	self assert: bars categories equals: #( #b #a #c ).
	self assert: bars series first heights equals: #( 3 1 1 )
]

{ #category : 'tests - values' }
MRBarPlotTest >> testEachLabelIsOnItsBar [

	| bars |
	bars := MRBarPlot basePenguinAttributes.
	bars showValues.
	self assert: (bars annotations collect: [ :each | each patch ] as: Array) equals: bars patches asArray
]

{ #category : 'tests' }
MRBarPlotTest >> testEachSeriesGivesALegendEntry [

	| entries |
	entries := self penguins legendEntries.
	self assert: (entries collect: [ :each | each key ] as: Array) equals: #( 'Male' 'Female' ).
	self assert: entries second value background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests' }
MRBarPlotTest >> testEachSeriesTakesAColorOfThePalette [

	| chart bars |
	chart := MRChart new.
	bars := chart addPlotter: self penguins.
	self assert: bars colorCount equals: 2.
	self assert: bars patches first background paint color equals: (chart palette colorAt: 1).
	self assert: bars patches fourth background paint color equals: (chart palette colorAt: 2)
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
MRBarPlotTest >> testEdgeAlignStartsTheGroupAtItsPosition [

	| bars |
	bars := self penguins
		        align: #edge;
		        yourself.
	self assert: bars patches first dataBounds equals: (0 @ 0 corner: 0.4 @ 4).
	self assert: bars patches fourth dataBounds equals: (0.4 @ 0 corner: 0.8 @ 3)
]

{ #category : 'tests' }
MRBarPlotTest >> testEdgeColorAndLineWidthOutlineTheBars [

	| bars bar |
	bars := self bars.
	bars series first
		edgeColor: Color white;
		lineWidth: 0.7.
	bar := bars patches first.
	self assert: bar border paint color equals: Color white.
	self assert: (bar border width closeTo: 0.7 * self ppp)
]

{ #category : 'tests - values' }
MRBarPlotTest >> testGroupedValuesAreOutsideAtTheEndOfTheBars [

	| bars |
	bars := MRBarPlot positions: #( 1 2 ).
	bars
		addSeries: 's' heightValues: #( 3 -2 );
		showValues.
	self assert: (bars annotations collect: [ :each | each placement -> each side ] as: Array) equals: {
		(#outside -> #up).
		(#outside -> #down) }
]

{ #category : 'tests' }
MRBarPlotTest >> testHandlersAreKeptWhenTheBarsAreRebuilt [

	| bars clicked |
	bars := self bars.
	clicked := nil.
	bars whenPatch: BlClickEvent do: [ :event :bar | clicked := bar ].
	bars series first color: Color red.
	BlEvent fireEvent: BlClickEvent new target: bars patches second.
	self assert: clicked identicalTo: bars patches second
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testHeightsOfASeriesOfAnotherSizeRaiseError [

	self should: [ (MRBarPlot categories: #( 'a' 'b' )) addSeries: 'count' heightValues: #( 1 2 3 ) ] raise: Error
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testHeightsOfAnotherSizeRaiseError [

	self should: [ MRBarPlot new xValues: #( 1 2 3 ) heightValues: #( 1 2 ) ] raise: Error
]

{ #category : 'tests - values' }
MRBarPlotTest >> testHideValuesRemovesTheLabels [

	| bars |
	bars := MRBarPlot basePenguinAttributes.
	bars
		showValues;
		hideValues.
	self assertEmpty: bars annotations
]

{ #category : 'tests' }
MRBarPlotTest >> testHorizontalBottomsAreStickyOnTheXAxis [

	self
		assert: ((self bars
			  beHorizontal;
			  yourself) stickyValuesOn: #x)
		equals: #( 0 )
]

{ #category : 'tests' }
MRBarPlotTest >> testHorizontalSwapsTheCoordinates [

	self
		assert: (self bars
			 beHorizontal;
			 yourself) patches first dataBounds
		equals: (0 @ 0.6 corner: 4 @ 1.4)
]

{ #category : 'tests' }
MRBarPlotTest >> testHorizontalTicksAreOnTheYAxis [

	| bars |
	bars := self bars
		        beHorizontal;
		        tickLabel: #( 'a' 'b' 'c' );
		        yourself.
	self assert: (bars managedTicksOn: #x) isNil.
	self assert: (bars managedTicksOn: #y) size equals: 3
]

{ #category : 'tests - values' }
MRBarPlotTest >> testHorizontalValuesAreRightOfTheBars [

	| bars |
	bars := MRBarPlot positions: #( 1 2 ).
	bars
		addSeries: 's' heightValues: #( 3 -2 );
		beHorizontal;
		showValues.
	self assert: (bars annotations collect: [ :each | each side ] as: Array) equals: #( #right #left )
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstanceBarColorsHasAColorAndALabelPerBar [

	self
		assert: (MRBarPlot instanceBarColors legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'red' 'blue' 'orange' )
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
MRBarPlotTest >> testInstancePenguinAttributesHasASeriesPerAttribute [

	self
		assert: (MRBarPlot instancePenguinAttributes series collect: [ :each | each label ] as: Array)
		equals: #( 'Bill Depth' 'Bill Length' 'Flipper Length' )
]

{ #category : 'tests - instances' }
MRBarPlotTest >> testInstancePenguinMassesStacksAboveOnBelow [

	| bars |
	bars := MRBarPlot instancePenguinMasses.
	self assert: bars isStacked.
	self assert: bars patches fourth dataBounds origin y equals: bars patches first dataBounds corner y
]

{ #category : 'tests - ticks' }
MRBarPlotTest >> testInstancePlotTypeHasATickUnderEachBar [

	| chart |
	chart := MRChart new.
	chart addPlotter: MRBarPlot instancePlotType.
	self
		assert: (chart ticks select: [ :each | each axis = #x ] thenCollect: [ :each | each location ]) asArray
		equals: ((0 to: 7) collect: [ :each | each + 0.5 ])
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

	| bars |
	bars := self bars.
	bars series first label: 'data'.
	self assert: (bars legendEntries collect: [ :each | each key ] as: Array) equals: #( 'data' )
]

{ #category : 'tests - values' }
MRBarPlotTest >> testLabelsAreDrawnAboveThePatches [

	| bars chart children lastPatch |
	bars := MRBarPlot basePenguinAttributes.
	bars showValues.
	chart := MRChart new.
	chart addPlotter: bars.
	children := chart plotArea children asArray.
	lastPatch := children indexOf: chart plotArea patches last.
	chart plotArea annotations do: [ :each | self assert: (children indexOf: each) > lastPatch ]
]

{ #category : 'tests' }
MRBarPlotTest >> testLabelsGiveAnEntryPerBarButHideUnderscoreLabels [

	| bars |
	bars := self bars.
	bars series first labels: #( 'red' 'blue' '_red' ).
	self assert: (bars legendEntries collect: [ :each | each key ] as: Array) equals: #( 'red' 'blue' )
]

{ #category : 'tests' }
MRBarPlotTest >> testLegendSwatchHasTheColorOfItsBar [

	| bars |
	bars := self bars.
	bars series first
		colors: {
				Color red.
				Color blue.
				Color green };
		labels: #( 'red' 'blue' 'green' ).
	self assert: bars legendEntries second value background paint color equals: Color blue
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
			 beHorizontal;
			 yourself) logAxes
		equals: #( #x )
]

{ #category : 'tests' }
MRBarPlotTest >> testMiddleSeriesOfThreeIsCenteredOnItsGroup [

	| bars middle |
	bars := MRBarPlot positions: #( 1 ).
	bars
		width: 0.6;
		addSeries: 'a' heightValues: #( 1 );
		addSeries: 'b' heightValues: #( 1 );
		addSeries: 'c' heightValues: #( 1 ).
	middle := bars patches second dataBounds.
	self assert: (middle left closeTo: 0.9).
	self assert: (middle right closeTo: 1.1)
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testMixedNumbersAndCategoriesRaiseError [

	self should: [ MRBarPlot new xValues: #( 1 'apple' ) heightValues: #( 1 2 ) ] raise: Error
]

{ #category : 'tests - shares' }
MRBarPlotTest >> testMosaicOfHue [

	| bars |
	bars := MRBarPlot mosaicOf: #( a a a b ) hue: #( x y y x ).
	bars compute.
	self assert: bars isNormalized.
	self assert: bars hasProportionalWidths.
	self assert: (bars heightOf: bars series first at: 1) equals: 1 / 3.
	self assert: (bars thicknessAt: 1) equals: 3 / 4
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testNegativeBarGapRaisesError [

	self
		should: [ MRBarPlot basePenguinAttributes barGap: -0.1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The bar gap is a fraction of a slot, from 0 to less than 1' ]
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testNegativeSeriesAlphaRaisesError [

	self
		should: [ self twoSeriesBars series first alpha: -0.1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'An alpha is an opacity, from 0 to 1' ]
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

{ #category : 'tests - shares' }
MRBarPlotTest >> testNormalizedStackedColumnsReachOne [

	| bars |
	bars := (MRBarPlot categories: #( a b ))
		        addSeries: 'x' heightValues: #( 1 3 );
		        addSeries: 'y' heightValues: #( 3 1 );
		        beStacked;
		        normalized;
		        yourself.
	bars compute.
	self assert: (bars heightOf: bars series first at: 1) equals: 1 / 4.
	self assert: (bars baseOfSeries: 2 at: 1) equals: 1 / 4.
	self assert: (bars heightOf: bars series last at: 1) equals: 3 / 4
]

{ #category : 'tests' }
MRBarPlotTest >> testNumbersCanBeCategories [

	| bars |
	bars := MRBarPlot categories: #( 1949 1950 ).
	bars addSeries: 'passengers' heightValues: #( 1520 1676 ).
	self assert: bars positions equals: #( 0 1 ).
	self assert: (bars managedTicksOn: #x) equals: {
			(0 -> '1949').
			(1 -> '1950') }
]

{ #category : 'tests - ticks' }
MRBarPlotTest >> testNumericPositionsPutATickUnderEachGroup [

	| bars |
	bars := MRBarPlot positions: #( 0.5 1.5 2.5 ).
	bars addSeries: 'count' heightValues: #( 1 2 3 ).
	self assert: (bars managedTicksOn: #x) asArray equals: {
		(0.5 -> '0.5').
		(1.5 -> '1.5').
		(2.5 -> '2.5') }
]

{ #category : 'tests' }
MRBarPlotTest >> testOneBarPerCategoryAndSeries [

	self assert: self penguins patches size equals: 6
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

{ #category : 'tests - stacking' }
MRBarPlotTest >> testOutlinedBarOfZeroHeightIsNotDrawn [
	"An outlined bar of height 0 has no area: its outline would be drawn as a line on the axis or on the bar below."

	| f bar |
	f := MRBarPlotPlotlyExamples exampleWaterfall.
	bar := ((f chartAtRow: 1 column: 1) plotters first patches select: [ :each | each dataset = 4 ]) first.
	self assert: bar amount equals: 0.
	self deny: bar isVisible
]

{ #category : 'tests - values' }
MRBarPlotTest >> testOutsideValuesMakeRoomAboveTheBars [

	| bars plain labeled |
	bars := MRBarPlot positions: #( 1 2 ).
	bars addSeries: 's' heightValues: #( 10 20 ).
	plain := MRChart new.
	plain addPlotter: bars.
	bars := MRBarPlot positions: #( 1 2 ).
	bars
		addSeries: 's' heightValues: #( 10 20 );
		showValues.
	labeled := MRChart new.
	labeled addPlotter: bars.
	self assert: labeled yLimits last > plain yLimits last
]

{ #category : 'tests' }
MRBarPlotTest >> testPositionsAreThePlacesOfTheGroups [

	| bars |
	bars := MRBarPlot positions: #( 10 20 ).
	bars
		width: 0.5;
		addSeries: 'count' heightValues: #( 1 2 ).
	self assert: bars positions equals: #( 10 20 ).
	self assert: bars patches second dataBounds equals: (19.75 @ 0 corner: 20.25 @ 2)
]

{ #category : 'tests - shares' }
MRBarPlotTest >> testProportionalWidthsSpanTheShares [

	| bars |
	bars := (MRBarPlot categories: #( a b ))
		        addSeries: 'x' heightValues: #( 1 6 );
		        addSeries: 'y' heightValues: #( 1 0 );
		        beStacked;
		        proportionalWidths;
		        yourself.
	bars compute.
	self assert: bars positions equals: {
		(1 / 8).
		(5 / 8) }.
	self assert: (bars thicknessAt: 2) equals: 3 / 4
]

{ #category : 'tests' }
MRBarPlotTest >> testResults [

	| bars |
	bars := self bars.
	self assert: bars positions equals: #( 1 2 3 ).
	self assert: bars series first heights equals: #( 4 5 6 )
]

{ #category : 'tests - alpha' }
MRBarPlotTest >> testSeriesAlpha [

	| bars |
	bars := self twoSeriesBars.
	bars series first alpha: 0.5.
	self assert: (self alphasOf: bars series: 1) equals: #( 0.5 ) asSet.
	self assert: (self alphasOf: bars series: 2) equals: #( 1.0 ) asSet
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testSeriesAlphaAboveOneRaisesError [

	self
		should: [ self twoSeriesBars series first alpha: 1.5 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'An alpha is an opacity, from 0 to 1' ]
]

{ #category : 'tests - alpha' }
MRBarPlotTest >> testSeriesAlphaColorsItsLegendSwatch [

	| bars swatch |
	bars := self twoSeriesBars.
	bars series first alpha: 0.5.
	swatch := bars legendEntries first value.
	self assert: (swatch background paint color alpha roundTo: 0.01) equals: 0.5
]

{ #category : 'tests - alpha' }
MRBarPlotTest >> testSeriesAlphaOverridesThePlotAlpha [

	| bars |
	bars := self twoSeriesBars.
	bars alpha: 0.3.
	bars series first alpha: 0.6.
	self assert: (self alphasOf: bars series: 1) equals: #( 0.6 ) asSet.
	self assert: (self alphasOf: bars series: 2) equals: #( 0.3 ) asSet
]

{ #category : 'tests' }
MRBarPlotTest >> testSeriesShareTheWidthOfTheirGroup [

	| bars |
	bars := self penguins.
	self assert: bars patches first dataBounds equals: (-0.4 @ 0 corner: 0 @ 4).
	self assert: bars patches fourth dataBounds equals: (0 @ 0 corner: 0.4 @ 3)
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testSeriesTextsOfAnotherSizeRaiseError [

	| bars |
	bars := MRBarPlot categories: #( 'a' 'b' ).
	bars addSeries: 's' heightValues: #( 20 14 ).
	self
		should: [ bars series first texts: #( 'one' ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A series needs one text per bar: 2 expected, 1 given' ]
]

{ #category : 'tests - values' }
MRBarPlotTest >> testSeriesTextsReplaceTheValues [

	| bars |
	bars := MRBarPlot categories: #( 'a' 'b' ).
	bars
		addSeries: 's' heightValues: #( 20 14 );
		showValues.
	bars series first texts: #( 'high' 'low' ).
	self assert: (self textsOf: bars) equals: #( 'high' 'low' )
]

{ #category : 'tests - values' }
MRBarPlotTest >> testShowValuesLabelsEachBarWithItsHeight [

	| bars |
	bars := MRBarPlot categories: #( 'a' 'b' 'c' ).
	bars
		addSeries: 's' heightValues: #( 20 4.5 8.0 );
		showValues.
	self assert: (self textsOf: bars) equals: #( '20' '4.5' '8' )
]

{ #category : 'tests - stacking' }
MRBarPlotTest >> testStackedColumnIsAsWideAsOneGroupedBar [

	| bars grouped |
	bars := MRBarPlot basePenguinAttributes.
	grouped := bars patches first dataBounds width.
	bars beStacked.
	bars patches do: [ :each | self assert: (each dataBounds width closeTo: grouped) ]
]

{ #category : 'tests - stacking' }
MRBarPlotTest >> testStackedColumnIsCenteredOnItsPosition [

	| bars |
	bars := MRBarPlot basePenguinAttributes.
	bars
		width: 0.6;
		beStacked.
	self assert: (bars patches detect: [ :each | each bin = 2 ]) dataBounds left equals: 0.9.
	self assert: (bars patches detect: [ :each | each bin = 2 ]) dataBounds right equals: 1.1
]

{ #category : 'tests - stacking' }
MRBarPlotTest >> testStackedColumnWithEdgeAlignStartsAtItsPosition [

	| bars |
	bars := MRBarPlot basePenguinAttributes.
	bars
		width: 0.6;
		align: #edge;
		beStacked.
	self assert: (bars patches detect: [ :each | each bin = 2 ]) dataBounds left equals: 1.
	self assert: (bars patches detect: [ :each | each bin = 2 ]) dataBounds right equals: 1.2
]

{ #category : 'tests - stacking' }
MRBarPlotTest >> testStackedNegativeValuesGoDownFromANonZeroBottom [

	| bars |
	bars := MRBarPlot positions: #( 0 ).
	bars
		addSeries: 'a' heightValues: #( 3 );
		addSeries: 'b' heightValues: #( -2 );
		bottom: 10;
		beStacked.
	self assert: bars patches second dataBounds top equals: 8.
	self assert: bars patches second dataBounds bottom equals: 10
]

{ #category : 'tests - stacking' }
MRBarPlotTest >> testStackedNegativeValuesGoDownFromTheBottom [

	| bars |
	bars := MRBarPlot positions: #( 0 ).
	bars
		addSeries: 'a' heightValues: #( 3 );
		addSeries: 'b' heightValues: #( -2 );
		addSeries: 'c' heightValues: #( -1 );
		addSeries: 'd' heightValues: #( 4 );
		barWidth: 1;
		beStacked.
	self assert: (bars patches collect: [ :each | each dataBounds top @ each dataBounds bottom ] as: Array) equals: {
		(0 @ 3).
		(-2 @ 0).
		(-3 @ -2).
		(3 @ 7) }
]

{ #category : 'tests' }
MRBarPlotTest >> testStackedSeriesStandOnThePreviousOnes [

	| bars |
	bars := self penguins
		        beStacked;
		        yourself.
	self assert: bars isStacked.
	self assert: bars patches first dataBounds equals: (-0.2 @ 0 corner: 0.2 @ 4).
	self assert: bars patches fourth dataBounds equals: (-0.2 @ 4 corner: 0.2 @ 7)
]

{ #category : 'tests' }
MRBarPlotTest >> testStackedSeriesStartOnTheBottom [

	| bars |
	bars := self penguins
		        beStacked;
		        bottom: 1;
		        yourself.
	self assert: bars patches first dataBounds origin y equals: 1.
	self assert: bars patches fourth dataBounds origin y equals: 5.
	self assert: (bars stickyValuesOn: #y) equals: #( 1 )
]

{ #category : 'tests - values' }
MRBarPlotTest >> testStackedValuesAreInsideTheSegments [

	| bars |
	bars := MRBarPlot basePenguinMasses.
	bars
		beStacked;
		showValues.
	self assert: (bars annotations collect: [ :each | each placement ] as: Set) asArray equals: #( #inside )
]

{ #category : 'tests - table' }
MRBarPlotTest >> testTableAcceptsComputedRows [

	| bars |
	bars := MRBarPlot table: {
		        { 'Fruit'. 'Supply' }.
		        {
			        'apple'.
			        (20 + 20) } }.
	self assert: bars series first heights asArray equals: #( 40 )
]

{ #category : 'tests - table' }
MRBarPlotTest >> testTableMakesOneCategoryPerRow [

	self assert: (MRBarPlot table: self penguinTable) categories equals: #( 'Adelie' 'Chinstrap' )
]

{ #category : 'tests - table' }
MRBarPlotTest >> testTableMakesOneSeriesPerColumn [

	| bars |
	bars := MRBarPlot table: self penguinTable.
	self assert: (bars series collect: [ :each | each label ] as: Array) equals: #( 'Bill Depth' 'Bill Length' ).
	self assert: (bars series collect: [ :each | each heights asArray ] as: Array) equals: #( #( 18.35 18.43 ) #( 38.79 48.83 ) )
]

{ #category : 'tests - table' }
MRBarPlotTest >> testTableOfATable [

	| table |
	table := (MRBarPlot table: self penguinTable) table.
	self assert: table allButFirst equals: self penguinTable allButFirst
]

{ #category : 'tests - table' }
MRBarPlotTest >> testTableOfAnExample [

	| table |
	table := MRBarPlot basePenguinAttributes table.
	self assert: table first equals: #( 'Category' 'Bill Depth' 'Bill Length' 'Flipper Length' ).
	self assert: table second equals: #( 'Adelie' 18.35 38.79 189.95 ).
	self assert: table size equals: 4
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testTableOfAnotherObjectRaisesError [

	self
		should: [ MRBarPlot table: 42 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A table is an array of rows, each an array' ]
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testTableRowOfAnotherSizeRaisesError [

	self
		should: [ MRBarPlot table: #( #( 'Species' 'Bill Depth' 'Bill Length' ) #( 'Adelie' 18.35 38.79 ) #( 'Gentoo' 14.98 ) ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Row 3 has 2 cells, the header has 3' ]
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testTableTextAmongValuesRaisesError [

	self
		should: [ MRBarPlot table: #( #( 'Species' 'Bill Depth' ) #( 'Adelie' 'deep' ) ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Row 2, column 2 is not a number' ]
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testTableWithoutDataRowsRaisesError [

	self
		should: [ MRBarPlot table: #( #( 'Species' 'Bill Depth' ) ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A table needs a header row and at least one data row' ]
]

{ #category : 'tests - errors' }
MRBarPlotTest >> testTableWithoutValueColumnRaisesError [

	self
		should: [ MRBarPlot table: #( #( 'Species' ) #( 'Adelie' ) ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A table needs a column of values after its categories' ]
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

{ #category : 'tests - values' }
MRBarPlotTest >> testValueFormatGivesTheTextOfEachValue [

	| bars |
	bars := MRBarPlot categories: #( 'a' 'b' ).
	bars
		addSeries: 's' heightValues: #( 20 14 );
		valueFormat: [ :value | '${1}K' format: { value } ];
		showValues.
	self assert: (self textsOf: bars) equals: #( '$20K' '$14K' )
]

{ #category : 'tests - values' }
MRBarPlotTest >> testValuesAreHiddenByDefault [

	self assertEmpty: MRBarPlot basePenguinAttributes annotations
]

{ #category : 'tests - bar width' }
MRBarPlotTest >> testWidthAfterBarWidthSetsTheGroupWidthAgain [

	| bars |
	bars := self twoSeriesAtZero.
	bars
		barWidth: 0.125;
		width: 1.
	self assert: bars patches first dataBounds equals: (-0.5 @ 0 corner: 0 @ 1)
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

{ #category : 'tests - errors' }
MRBarPlotTest >> testXValuesHeightValuesWithSeveralSeriesRaisesError [

	self should: [ self penguins xValues: #( 1 2 3 ) heightValues: #( 1 2 3 ) ] raise: Error
]

{ #category : 'tests - values' }
MRBarPlotTest >> textsOf: aBarPlot [

	^ aBarPlot annotations collect: [ :each | each text asString ] as: Array
]

{ #category : 'tests - bar width' }
MRBarPlotTest >> twoSeriesAtZero [

	| bars |
	bars := MRBarPlot positions: #( 0 ).
	bars
		addSeries: 'a' heightValues: #( 1 );
		addSeries: 'b' heightValues: #( 2 ).
	^ bars
]

{ #category : 'helpers' }
MRBarPlotTest >> twoSeriesBars [

	| bars |
	bars := MRBarPlot positions: #( 1 2 ).
	bars
		addSeries: 'a' heightValues: #( 3 4 );
		addSeries: 'b' heightValues: #( 5 6 ).
	^ bars
]
