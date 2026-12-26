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
MRBoxPlotTest >> testBoxPropertiesStyleTheBox [

	| box |
	box := ((self boxPlot
		         fillBoxes: true;
		         boxProperties: {
			         (#faceColor -> (MRPalette default colorAt: 2)).
			         (#edgeColor -> Color white).
			         (#lineWidth -> 0.5) } asDictionary;
		         yourself) parts at: #boxes) first.
	self assert: box background paint color equals: (MRPalette default colorAt: 2).
	self assert: box border paint color equals: Color white.
	self assert: (box border width closeTo: 0.5 * self ppp)
]

{ #category : 'tests' }
MRBoxPlotTest >> testCapsAreHalfAsWideAsTheBox [

	self assert: (self boxPlot parts at: #caps) first dataVertices equals: {
		(0.875 @ 1).
		(1.125 @ 1) }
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
	boxPlot := (chart addPlotter: (MRBoxPlot new
	  values: #( #( 1 2 3 4 5 ) );
	  yourself))
		           fillBoxes: true;
		           showMeans: true;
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
MRBoxPlotTest >> testFillBoxesFillsTheBoxWithTheFirstColorOfTheCycle [

	| box |
	box := ((self boxPlot
		         fillBoxes: true;
		         yourself) parts at: #boxes) first.
	self assert: box background paint color equals: (MRPalette default colorAt: 1)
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
MRBoxPlotTest >> testFlierMarkerKeepsTheColorsOfTheFlierProperties [

	self
		assert: ((self boxPlot
			  flierProperties: { (#markerFaceColor -> Color green) } asDictionary;
			  flierMarker: MRMarker diamond;
			  yourself) parts at: #fliers) first background paint color
		equals: Color green
]

{ #category : 'tests' }
MRBoxPlotTest >> testFliersAreMarkersAtTheirValues [

	self assert: (self boxPlot parts at: #fliers) first dataPoint equals: 1 @ 100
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

{ #category : 'tests' }
MRBoxPlotTest >> testMeanLineCrossesTheBoxDashed [

	| mean |
	mean := ((self boxPlot
		          showMeans: true;
		          meanLine: true;
		          yourself) parts at: #means) first.
	self assert: mean dataVertices equals: {
		(0.75 @ (145 / 10)).
		(1.25 @ (145 / 10)) }.
	self deny: mean border style dashArray isEmpty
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
MRBoxPlotTest >> testMedianPropertiesStyleTheMedian [

	| median |
	median := ((self boxPlot
		            medianProperties: {
			            (#color -> Color white).
			            (#lineWidth -> 0.5) } asDictionary;
		            yourself) parts at: #medians) first.
	self assert: median border paint color equals: Color white.
	self assert: (median border width closeTo: 0.5 * self ppp)
]

{ #category : 'tests' }
MRBoxPlotTest >> testNotchNarrowsTheBoxAtTheMedian [

	| boxPlot box |
	boxPlot := self boxPlot
		           notch: true;
		           yourself.
	box := (boxPlot parts at: #boxes) first.
	self assert: box dataVertices size equals: 10.
	self assert: (box dataVertices includes: 1.125 @ (11 / 2)).
	self assert: (boxPlot parts at: #medians) first dataVertices equals: {
		(0.875 @ (11 / 2)).
		(1.125 @ (11 / 2)) }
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

{ #category : 'tests' }
MRBoxPlotTest >> testShowCapsAndShowBoxFalse [

	| parts |
	parts := (self boxPlot
		          showCaps: false;
		          showBox: false;
		          yourself) parts.
	self assert: (parts at: #caps) isEmpty.
	self assert: (parts at: #boxes) isEmpty
]

{ #category : 'tests' }
MRBoxPlotTest >> testShowFliersFalseHidesThem [

	self assert: ((self boxPlot
		  showFliers: false;
		  yourself) parts at: #fliers) isEmpty
]

{ #category : 'tests' }
MRBoxPlotTest >> testShowMeansAddsAGreenTriangle [

	| mean |
	mean := ((self boxPlot
		          showMeans: true;
		          yourself) parts at: #means) first.
	self assert: mean dataPoint equals: 1 @ (145 / 10).
	self assert: mean background paint color equals: (MRPalette default colorAt: 3)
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
MRBoxPlotTest >> testWhiskerAndCapPropertiesStyleThem [

	| parts |
	parts := (self boxPlot
		          whiskerProperties: { (#color -> (MRPalette default colorAt: 1)) } asDictionary;
		          capProperties: { (#lineWidth -> 2) } asDictionary;
		          yourself) parts.
	self assert: (parts at: #whiskers) first border paint color equals: (MRPalette default colorAt: 1).
	self assert: ((parts at: #caps) first border width closeTo: 2 * self ppp)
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

{ #category : 'tests' }
MRBoxPlotTest >> testWhiskersSetting [

	self assert: ((self boxPlot
		  whiskers: #( 0 100 );
		  yourself) parts at: #fliers) isEmpty
]
