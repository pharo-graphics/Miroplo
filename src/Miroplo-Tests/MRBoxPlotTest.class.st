"
I check `MRBoxPlot`: the parts built for each dataset and their geometry (box between the quartiles, median, whiskers, caps, notch, fliers, means), their default and given styles, horizontal boxes, positions and widths, and the legend entry.

## Implementation Notes

- My fixture `#(1 2 3 4 5 6 7 8 9 100)` has one flier, 100, so every part exists.
- The box plot is not in a figure: the patches are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRBoxPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRBoxPlotTest >> boxPlot [
	"One box half a unit wide of 1 to 9 and the flier 100: quartiles 13/4, 11/2 and 31/4, whiskers 1 and 9, mean 14.5."

	^ MRBoxPlot new
		  values: #( 1 2 3 4 5 6 7 8 9 100 );
		  widths: 0.5;
		  yourself
]

{ #category : 'tests' }
MRBoxPlotTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRBoxPlotTest >> testASingleCollectionOfNumbersIsOneDataset [

	self assert: self boxPlot statistics size equals: 1
]

{ #category : 'tests - letter values' }
MRBoxPlotTest >> testAutomaticLetterValueDepthFollowsTukey [

	self
		assert: (MRBoxStatistics of: (1 to: 16) asArray whiskers: MRBoxStatistics defaultWhiskers) automaticLetterValueDepth
		equals: 1.
	self
		assert: (MRBoxStatistics of: (1 to: 256) asArray whiskers: MRBoxStatistics defaultWhiskers) automaticLetterValueDepth
		equals: 5
]

{ #category : 'tests' }
MRBoxPlotTest >> testBeVerticalAfterBeHorizontalStandsTheBoxesUp [

	self deny: (self boxPlot
		 beHorizontal;
		 beVertical;
		 isHorizontal)
]

{ #category : 'tests' }
MRBoxPlotTest >> testBoxGoesFromTheFirstToTheThirdQuartileAtItsPosition [

	self assert: (self boxPlot parts at: #boxes) first dataBounds equals: (0.75 @ (13 / 4) corner: 1.25 @ (31 / 4))
]

{ #category : 'tests' }
MRBoxPlotTest >> testBoxIsABlackOutlineByDefault [

	| box |
	box := (self boxPlot parts at: #boxes) first.
	self assert: box border paint color equals: Color black.
	self assert: (box border width closeTo: self ppp).
	self assert: box background paint color equals: Color transparent
]

{ #category : 'tests' }
MRBoxPlotTest >> testCapsAreHalfAsWideAsTheBox [

	self assert: (self boxPlot parts at: #caps) first dataVertices equals: {
		(0.875 @ 1).
		(1.125 @ 1) }
]

{ #category : 'tests' }
MRBoxPlotTest >> testColorSetsTheFaceAndTheEdge [

	| boxPlot |
	boxPlot := self boxPlot
		           displayedAsAreas;
		           color: Color red;
		           yourself.
	self assert: (boxPlot parts at: #boxes) first background paint color equals: Color red.
	self assert: (boxPlot parts at: #whiskers) first border paint color equals: Color red
]

{ #category : 'tests' }
MRBoxPlotTest >> testDefaultFliersAreUnfilledBlackCircles [

	| flier |
	flier := (self boxPlot parts at: #fliers) first.
	self assert: flier marker isCircle.
	self assert: flier background paint color equals: Color transparent.
	self assert: flier border paint color equals: Color black.
	self assert: flier area equals: 36
]

{ #category : 'tests' }
MRBoxPlotTest >> testDefaultPositionsCountFromOne [

	self
		assert: (MRBoxPlot new
			 values: #( #( 1 2 ) #( 3 4 ) #( 5 6 ) );
			 yourself) positions asArray
		equals: #( 1 2 3 )
]

{ #category : 'tests - palette' }
MRBoxPlotTest >> testDefaultStyleTakesTheColorsOfThePalette [

	| chart palette boxPlot |
	palette := MRQualitativePalette set1.
	chart := MRChart new.
	chart palette: palette.
	boxPlot := (chart addPlotter: (MRBoxPlot values: #( #( 1 2 3 4 5 ) )))
		           displayedAsAreas;
		           showMeans;
		           yourself.
	self assert: (boxPlot parts at: #boxes) first background paint color equals: (palette colorAt: 1).
	self assert: (boxPlot parts at: #medians) first border paint color equals: (palette colorAt: 2).
	self assert: (boxPlot parts at: #means) first background paint color equals: (palette colorAt: 3)
]

{ #category : 'tests' }
MRBoxPlotTest >> testDefaultWidthIsHalfAUnit [

	self
		assert: (MRBoxPlot new
			 values: #( #( 1 2 ) #( 3 4 ) #( 5 6 ) #( 7 8 ) #( 9 10 ) );
			 yourself) widths
		equals: #( 0.5 0.5 0.5 0.5 0.5 )
]

{ #category : 'tests' }
MRBoxPlotTest >> testDefaultWidthOfASingleBoxIsNarrow [

	self assert: ((MRBoxPlot new
		  values: #( 1 2 3 );
		  yourself) widths first closeTo: 0.15)
]

{ #category : 'tests' }
MRBoxPlotTest >> testDefaultWidthShrinksWithCloserPositions [

	self assert: ((MRBoxPlot new
		  values: #( #( 1 2 ) #( 3 4 ) );
		  positions: #( 1 2 );
		  yourself) widths first closeTo: 0.15).
	self assert: ((MRBoxPlot new
		  values: #( #( 1 2 ) #( 3 4 ) );
		  positions: #( 0 2 );
		  yourself) widths first closeTo: 0.3)
]

{ #category : 'tests - instances' }
MRBoxPlotTest >> testDemoInstancesShareTheirData [

	self assert: MRBoxPlot instanceNotched statistics first median equals: MRBoxPlot instanceBasic statistics first median
]

{ #category : 'tests' }
MRBoxPlotTest >> testDisplayedAsAreasFillsTheBoxWithTheFirstColorOfThePalette [

	| box |
	box := ((self boxPlot
		         displayedAsAreas;
		         yourself) parts at: #boxes) first.
	self assert: box background paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRBoxPlotTest >> testDisplayedAsOutlinesAfterAreasLeavesTheBoxEmpty [

	| box |
	box := ((self boxPlot
		         displayedAsAreas;
		         displayedAsOutlines;
		         yourself) parts at: #boxes) first.
	self assert: box background paint color equals: Color transparent
]

{ #category : 'tests' }
MRBoxPlotTest >> testDodgedBoxesShareThePosition [

	| boxPlot |
	boxPlot := self boxPlot
		           widths: 0.8;
		           dodgedAt: 2 among: 2;
		           yourself.
	self assert: (boxPlot parts at: #medians) first dataVertices equals: {
		(1 @ (11 / 2)).
		(1.4 @ (11 / 2)) }
]

{ #category : 'tests' }
MRBoxPlotTest >> testFaceAndEdgeColorStyleTheBox [

	| box |
	box := ((self boxPlot
		         displayedAsAreas;
		         faceColor: (MRPalette default colorAt: 2);
		         edgeColor: Color white;
		         lineWidth: 0.5;
		         yourself) parts at: #boxes) first.
	self assert: box background paint color equals: (MRPalette default colorAt: 2).
	self assert: box border paint color equals: Color white.
	self assert: (box border width closeTo: 0.5 * self ppp)
]

{ #category : 'tests' }
MRBoxPlotTest >> testFlierColorsStyleTheFliers [

	| flier |
	flier := ((self boxPlot
		           flierFaceColor: Color green;
		           flierColor: Color red;
		           flierMarker: MRMarker diamond;
		           yourself) parts at: #fliers) first.
	self assert: flier background paint color equals: Color green.
	self assert: flier border paint color equals: Color red
]

{ #category : 'tests - errors' }
MRBoxPlotTest >> testFlierMarkerGivenAsAStringRaisesError [

	self
		should: [ self boxPlot flierMarker: 'D' ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle' ]
]

{ #category : 'tests' }
MRBoxPlotTest >> testFlierMarkerGivesTheMarker [

	self
		assert: ((self boxPlot
			  flierMarker: MRMarker diamond;
			  yourself) parts at: #fliers) first marker
		identicalTo: MRMarker diamond
]

{ #category : 'tests' }
MRBoxPlotTest >> testFliersAreMarkersAtTheirValues [

	self assert: (self boxPlot parts at: #fliers) first dataPoint equals: 1 @ 100
]

{ #category : 'tests' }
MRBoxPlotTest >> testGroupsGiveOneDodgedBoxPlotPerGroup [

	| chart boxPlots |
	chart := MRChart new.
	boxPlots := MRBoxPlot groups: #( #( #( 1 2 3 ) #( 4 5 6 ) ) #( #( 2 3 4 ) #( 5 6 7 ) ) ) labels: #( 'a' 'b' ).
	boxPlots do: [ :each | chart addPlotter: each ].
	self assert: (boxPlots collect: [ :each | each dodgeIndex ] as: Array) equals: #( 1 2 ).
	self assert: boxPlots first isFilled.
	self
		deny: (boxPlots first parts at: #boxes) first background paint color
		equals: (boxPlots last parts at: #boxes) first background paint color
]

{ #category : 'tests' }
MRBoxPlotTest >> testHideCapsAndHideBoxes [

	| parts |
	parts := (self boxPlot
		          hideCaps;
		          hideBoxes;
		          yourself) parts.
	self assertEmpty: (parts at: #caps).
	self assertEmpty: (parts at: #boxes)
]

{ #category : 'tests' }
MRBoxPlotTest >> testHideFliersHidesThem [

	self assertEmpty: ((self boxPlot
		  hideFliers;
		  yourself) parts at: #fliers)
]

{ #category : 'tests' }
MRBoxPlotTest >> testHideMeansAfterShowMeansDrawsNoMean [

	self assertEmpty: ((self boxPlot
		  showMeans;
		  hideMeans;
		  yourself) parts at: #means)
]

{ #category : 'tests' }
MRBoxPlotTest >> testHorizontalSwapsTheCoordinates [

	self
		assert: ((self boxPlot
			  beHorizontal;
			  yourself) parts at: #boxes) first dataBounds
		equals: (13 / 4 @ 0.75 corner: 31 / 4 @ 1.25)
]

{ #category : 'tests - instances' }
MRBoxPlotTest >> testInstanceBasicHasFliers [

	self assert: (MRBoxPlot instanceBasic parts at: #fliers) isNotEmpty
]

{ #category : 'tests - instances' }
MRBoxPlotTest >> testInstanceFilledBoxesIsAtTwoFourAndSix [

	self assert: (MRBoxPlot instanceFilledBoxes managedTicksOn: #x) equals: {
		(2 -> '2').
		(4 -> '4').
		(6 -> '6') }
]

{ #category : 'tests - instances' }
MRBoxPlotTest >> testInstanceLabeledBoxesHasThreeBoxesWithTheirMeans [

	| boxPlot |
	boxPlot := MRBoxPlot instanceLabeledBoxes.
	self assert: boxPlot statistics size equals: 3.
	self assert: (boxPlot parts at: #means) size equals: 3
]

{ #category : 'tests - instances' }
MRBoxPlotTest >> testInstanceShortWhiskersMakesMoreFliers [

	self assert: (MRBoxPlot instanceShortWhiskers parts at: #fliers) size > (MRBoxPlot instanceHorizontal parts at: #fliers) size
]

{ #category : 'tests - instances' }
MRBoxPlotTest >> testInstanceWithoutFliersShowsNoFlier [

	self assert: (MRBoxPlot instanceWithoutFliers parts at: #fliers) isEmpty
]

{ #category : 'tests' }
MRBoxPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self boxPlot
			  label: 'data';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'data' )
]

{ #category : 'tests - letter values' }
MRBoxPlotTest >> testLetterValueFliersAreBeyondTheLastBox [
	"The eighths of 1 to 100 are 13.375 and 87.625: 13 values lie beyond each."

	| plot |
	plot := (MRBoxPlot values: { (1 to: 100) asArray })
		        showLetterValues;
		        letterValueDepth: 2;
		        yourself.
	plot
		compute;
		newPatches.
	self assert: (plot parts at: #fliers) size equals: 26
]

{ #category : 'tests - letter values' }
MRBoxPlotTest >> testLetterValuesAreTheFourthsThenTheEighths [

	| stats values |
	stats := MRBoxStatistics of: (1 to: 17) asArray whiskers: MRBoxStatistics defaultWhiskers.
	values := stats letterValuesTo: 2.
	self assert: values first equals: {
		stats q1.
		stats q3 }.
	self assert: values last equals: {
		(stats percentile: 12.5).
		(stats percentile: 87.5) }
]

{ #category : 'tests' }
MRBoxPlotTest >> testLineStyleDashesTheBox [

	self deny: ((self boxPlot
		  lineStyleDashed;
		  yourself) parts at: #boxes) first border style dashArray isEmpty
]

{ #category : 'tests' }
MRBoxPlotTest >> testMeansAsLinesCrossTheBoxDashed [

	| mean |
	mean := ((self boxPlot
		          showMeans;
		          meansAsLines;
		          yourself) parts at: #means) first.
	self assert: mean dataVertices equals: {
		(0.75 @ (145 / 10)).
		(1.25 @ (145 / 10)) }.
	self deny: mean border style dashArray isEmpty
]

{ #category : 'tests' }
MRBoxPlotTest >> testMedianColorStyleTheMedian [

	| median |
	median := ((self boxPlot
		            medianColor: Color white;
		            lineWidth: 0.5;
		            yourself) parts at: #medians) first.
	self assert: median border paint color equals: Color white.
	self assert: (median border width closeTo: 0.5 * self ppp)
]

{ #category : 'tests' }
MRBoxPlotTest >> testMedianCrossesTheBox [

	self assert: (self boxPlot parts at: #medians) first dataVertices equals: {
		(0.75 @ (11 / 2)).
		(1.25 @ (11 / 2)) }
]

{ #category : 'tests' }
MRBoxPlotTest >> testMedianIsOrangeByDefault [

	self assert: (self boxPlot parts at: #medians) first border paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests' }
MRBoxPlotTest >> testOneBoxHasABoxAMedianTwoWhiskersTwoCapsAndItsFliers [

	| parts |
	parts := self boxPlot parts.
	self assert: (parts at: #boxes) size equals: 1.
	self assert: (parts at: #medians) size equals: 1.
	self assert: (parts at: #whiskers) size equals: 2.
	self assert: (parts at: #caps) size equals: 2.
	self assert: (parts at: #fliers) size equals: 1.
	self assert: (parts at: #means) isEmpty
]

{ #category : 'tests' }
MRBoxPlotTest >> testPositionsAndWidths [

	self
		assert: ((self boxPlot
			  positions: #( 4 );
			  widths: 2;
			  yourself) parts at: #boxes) first dataBounds
		equals: (3 @ (13 / 4) corner: 5 @ (31 / 4))
]

{ #category : 'tests - errors' }
MRBoxPlotTest >> testPositionsOfAnotherSizeRaiseError [

	self should: [ self boxPlot positions: #( 1 2 ) ] raise: Error
]

{ #category : 'tests - letter values' }
MRBoxPlotTest >> testShowLetterValuesDrawsOneBoxPerLetterValue [

	| plot |
	plot := (MRBoxPlot values: { (1 to: 100) asArray })
		        showLetterValues;
		        letterValueDepth: 3;
		        yourself.
	plot
		compute;
		newPatches.
	self assert: (plot parts at: #boxes) size equals: 3.
	self assertEmpty: (plot parts at: #whiskers)
]

{ #category : 'tests' }
MRBoxPlotTest >> testShowMeansAddsAGreenTriangle [

	| mean |
	mean := ((self boxPlot
		          showMeans;
		          yourself) parts at: #means) first.
	self assert: mean dataPoint equals: 1 @ (145 / 10).
	self assert: mean background paint color equals: (MRPalette default colorAt: 3)
]

{ #category : 'tests' }
MRBoxPlotTest >> testShowNotchesNarrowsTheBoxAtTheMedian [

	| boxPlot box |
	boxPlot := self boxPlot
		           showNotches;
		           yourself.
	box := (boxPlot parts at: #boxes) first.
	self assert: box dataVertices size equals: 10.
	self assert: (box dataVertices includes: 1.125 @ (11 / 2)).
	self assert: (boxPlot parts at: #medians) first dataVertices equals: {
		(0.875 @ (11 / 2)).
		(1.125 @ (11 / 2)) }
]

{ #category : 'tests - letter values' }
MRBoxPlotTest >> testShowWhiskersBackToTheDefault [

	| plot |
	plot := (MRBoxPlot values: { (1 to: 100) asArray })
		        showLetterValues;
		        showWhiskers;
		        yourself.
	plot
		compute;
		newPatches.
	self deny: plot showsLetterValues.
	self assert: (plot parts at: #whiskers) size equals: 2
]

{ #category : 'tests' }
MRBoxPlotTest >> testStatisticsOfEachDataset [

	| boxPlot |
	boxPlot := MRBoxPlot new
		           values: #( #( 1 2 3 ) #( 10 20 30 ) );
		           yourself.
	self assert: (boxPlot statistics collect: [ :each | each median ] as: Array) equals: #( 2 20 )
]

{ #category : 'tests - data' }
MRBoxPlotTest >> testValuesOfCollectionsGiveOneBoxEach [

	| box |
	box := MRBoxPlot new.
	box values: #( #( 1 2 3 ) #( 4 5 6 ) ).
	self assert: box statistics size equals: 2
]

{ #category : 'tests - data' }
MRBoxPlotTest >> testValuesOfNumbersGiveOneBox [

	| box |
	box := MRBoxPlot new.
	box values: #( 1 2 3 4 5 ).
	self assert: box statistics size equals: 1
]

{ #category : 'tests' }
MRBoxPlotTest >> testWhiskerLineWidthStylesTheWhiskersAndCaps [

	| parts |
	parts := (self boxPlot
		          edgeColor: (MRPalette default colorAt: 1);
		          whiskerLineWidth: 2;
		          yourself) parts.
	self assert: (parts at: #whiskers) first border paint color equals: (MRPalette default colorAt: 1).
	self assert: ((parts at: #caps) first border width closeTo: 2 * self ppp).
	self assert: ((parts at: #boxes) first border width closeTo: 1 * self ppp)
]

{ #category : 'tests' }
MRBoxPlotTest >> testWhiskersAtExtremaLeaveNoFlier [

	self assertEmpty: ((self boxPlot
		  whiskersAtExtrema;
		  yourself) parts at: #fliers)
]

{ #category : 'tests' }
MRBoxPlotTest >> testWhiskersAtInterquartileRanges [

	| boxPlot |
	boxPlot := self boxPlot
		           whiskersAtInterquartileRanges: 0;
		           yourself.
	self assert: boxPlot statistics first whiskerHigh equals: 31 / 4
]

{ #category : 'tests' }
MRBoxPlotTest >> testWhiskersAtPercentilesEndOnThem [

	| boxPlot |
	boxPlot := self boxPlot
		           whiskersAtPercentiles: 0 to: 100;
		           yourself.
	self assert: boxPlot statistics first whiskerHigh equals: 100.
	self assert: boxPlot whiskers class equals: MRPercentileWhiskers
]

{ #category : 'tests' }
MRBoxPlotTest >> testWhiskersGoFromTheBoxToTheExtremeData [

	| whiskers |
	whiskers := self boxPlot parts at: #whiskers.
	self assert: whiskers first dataVertices equals: {
		(1 @ (13 / 4)).
		(1 @ 1) }.
	self assert: whiskers second dataVertices equals: {
		(1 @ (31 / 4)).
		(1 @ 9) }
]
