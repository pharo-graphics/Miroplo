"
I check `MRStemPlot`: the stems from the bottom to the heads, the markers on the heads, the baseline across the locations, the default colors and widths, the styles of the stems, markers and baseline, horizontal stems, the legend entry and the colors of the palette.

## Implementation Notes

- My fixture has three stems at 1, 2 and 3, with heads 4, -1 and 2.
- The stem plot is not in a figure: the parts are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRStemPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRStemPlotTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRStemPlotTest >> stems [
	"Three stems at 1, 2 and 3, with heads 4, -1 and 2."

	^ MRStemPlot new
		  setXValues: #( 1 2 3 ) yValues: #( 4 -1 2 );
		  yourself
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testAddPlotterAddsAStemPlotToTheChart [

	| chart stems |
	chart := MRChart new.
	stems := chart addPlotter: (MRStemPlot yValues: #( 4 -1 2 )).
	self assert: chart plotters asArray equals: { stems }
]

{ #category : 'tests' }
MRStemPlotTest >> testAddPlotterGivesTheChartToAStemPlotAtItsLocations [

	| chart stems |
	chart := MRChart new.
	stems := chart addPlotter: (MRStemPlot xValues: #( 1 2 ) yValues: #( 3 4 )).
	self assert: stems chart identicalTo: chart.
	self assert: (chart plotters includes: stems).
	self assert: stems markerLine size equals: 2
]

{ #category : 'tests' }
MRStemPlotTest >> testBaseLineStyleAndColorStyleTheBaseline [

	| baseline |
	baseline := (self stems
		             baseLineStyleDotted;
		             baseColor: Color black;
		             yourself) baseLine.
	self assert: baseline border paint color equals: Color black.
	self denyEmpty: baseline border style dashArray
]

{ #category : 'tests' }
MRStemPlotTest >> testBaselineJoinsTheFirstAndTheLastLocations [

	self assert: self stems baseLine dataVertices equals: {
		(1 @ 0).
		(3 @ 0) }
]

{ #category : 'tests' }
MRStemPlotTest >> testBeVerticalAfterBeHorizontalStandsTheStemsUp [

	self deny: (self stems
		 beHorizontal;
		 beVertical;
		 isHorizontal)
]

{ #category : 'tests' }
MRStemPlotTest >> testBottomMovesTheStemsAndTheBaseline [

	| stems |
	stems := self stems
		         bottom: 1;
		         yourself.
	self assert: stems stemLines first dataVertices equals: {
		(1 @ 1).
		(1 @ 4) }.
	self assert: stems baseLine dataVertices equals: {
		(1 @ 1).
		(3 @ 1) }
]

{ #category : 'tests' }
MRStemPlotTest >> testColorColorsTheStemsAndTheMarkers [

	| stems |
	stems := self stems
		         color: Color red;
		         yourself.
	self assert: stems stemLines first border paint color equals: Color red.
	self assert: stems markerLine first background paint color equals: Color red
]

{ #category : 'tests - palette' }
MRStemPlotTest >> testDefaultBaselineIsTheFourthColorOfThePalette [

	self assert: self stems baseLine border paint color equals: (MRQualitativePalette tab10 colorAt: 4)
]

{ #category : 'tests' }
MRStemPlotTest >> testDefaultSizes [

	| stems |
	stems := self stems.
	self assert: (stems stemLines first border width closeTo: 1.5 * self ppp).
	self assert: (stems baseLine border width closeTo: 1.5 * self ppp).
	self assert: stems markerLine first area equals: 36
]

{ #category : 'tests' }
MRStemPlotTest >> testDefaultStemsAndMarkersAreCirclesOfTheFirstColor [

	| stems marker |
	stems := self stems.
	marker := stems markerLine first.
	self assert: stems stemLines first border paint color equals: (MRPalette default colorAt: 1).
	self assert: marker background paint color equals: (MRPalette default colorAt: 1).
	self assert: marker marker isCircle
]

{ #category : 'tests - palette' }
MRStemPlotTest >> testDefaultStyleTakesTheColorsOfThePalette [

	| chart palette stems |
	palette := MRQualitativePalette set1.
	chart := MRChart new.
	chart palette: palette.
	stems := chart addPlotter: (MRStemPlot yValues: #( 1 2 )).
	self assert: stems stemLines first border paint color equals: (palette colorAt: 1).
	self assert: stems baseLine border paint color equals: (palette colorAt: 4)
]

{ #category : 'tests' }
MRStemPlotTest >> testHandlersAreKeptWhenTheStemsAreRebuilt [

	| stems clicked |
	stems := self stems.
	clicked := nil.
	stems whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	stems lineStyleDashed.
	BlEvent fireEvent: BlClickEvent new target: stems markerLine second.
	self assert: clicked identicalTo: stems markerLine second
]

{ #category : 'tests' }
MRStemPlotTest >> testHideBaseLineHidesTheBaseline [

	| stems |
	stems := self stems
		         hideBaseLine;
		         yourself.
	self assert: stems baseLine isNil.
	self assert: stems patches size equals: 6
]

{ #category : 'tests' }
MRStemPlotTest >> testHorizontalSwapsTheCoordinates [

	| stems |
	stems := self stems
		         beHorizontal;
		         yourself.
	self assert: stems stemLines first dataVertices equals: {
		(0 @ 1).
		(4 @ 1) }.
	self assert: stems baseLine dataVertices equals: {
		(0 @ 1).
		(0 @ 3) }
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testInstanceExpSineHas41Stems [

	self assert: MRStemPlot instanceExpSine stemLines size equals: 41
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testInstanceExpSineStyledStandsOnABaselineAt1Point1 [

	self assert: (MRStemPlot instanceExpSineStyled stemLines first dataVertices first y closeTo: 1.1)
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testInstancePlotTypeHasEightStems [

	self assert: MRStemPlot instancePlotType stemLines size equals: 8
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testInstanceStemsHasFiveStems [

	self assert: MRStemPlot instanceStems stemLines size equals: 5
]

{ #category : 'tests' }
MRStemPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self stems
			  label: 'data';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'data' )
]

{ #category : 'tests' }
MRStemPlotTest >> testLineStyleStylesTheStems [

	self denyEmpty: (self stems
		 lineStyleDashed;
		 yourself) stemLines first border style dashArray
]

{ #category : 'tests' }
MRStemPlotTest >> testLineWidthSetsTheWidthOfTheStems [

	| chart stems |
	chart := MRChart new.
	stems := chart addPlotter: ((MRStemPlot yValues: #( 1 2 )) lineWidth: 4; yourself).
	self assert: stems stemLines first border width equals: 4 * MRPlotter pixelsPerPoint.
	self assert: stems baseLine border width equals: MRLinePlot defaultLineWidth * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRStemPlotTest >> testMarkerEdgeColorColorsOnlyTheMarkers [

	| stems |
	stems := self stems
		         markerEdgeColor: Color red;
		         yourself.
	self assert: stems markerLine first background paint color equals: Color red.
	self assert: stems stemLines first border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRStemPlotTest >> testMarkerFaceColorTransparentMakesHollowMarkers [

	| marker |
	marker := (self stems
		           markerFaceColor: Color transparent;
		           yourself) markerLine first.
	self assert: marker background paint color equals: Color transparent.
	self assert: marker border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests - errors' }
MRStemPlotTest >> testMarkerGivenAsAStringRaisesError [

	self
		should: [ self stems marker: 'D' ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle' ]
]

{ #category : 'tests' }
MRStemPlotTest >> testMarkerGivesTheMarker [

	self
		assert: (self stems
			 marker: MRMarker diamond;
			 yourself) markerLine first marker
		identicalTo: MRMarker diamond
]

{ #category : 'tests' }
MRStemPlotTest >> testMarkersAreOnTheHeads [

	self assert: (self stems markerLine collect: [ :each | each dataPoint ] as: Array) equals: {
		(1 @ 4).
		(2 @ -1).
		(3 @ 2) }
]

{ #category : 'tests' }
MRStemPlotTest >> testNoLabelGivesNoLegendEntry [

	self assert: self stems legendEntries isEmpty
]

{ #category : 'tests' }
MRStemPlotTest >> testOneStemAndOneMarkerPerHead [

	| stems |
	stems := self stems.
	self assert: stems stemLines size equals: 3.
	self assert: stems markerLine size equals: 3
]

{ #category : 'tests' }
MRStemPlotTest >> testPartsAreDrawnStemsMarkersThenBaseline [

	| stems |
	stems := self stems.
	self assert: stems patches asArray equals: stems stemLines asArray , stems markerLine asArray , { stems baseLine }
]

{ #category : 'tests' }
MRStemPlotTest >> testStemGoesFromTheBottomToItsHead [

	self assert: self stems stemLines second dataVertices equals: {
		(2 @ 0).
		(2 @ -1) }
]

{ #category : 'tests' }
MRStemPlotTest >> testStemsTakeTheNextColorOfTheCycle [

	| chart stems |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 )).
	stems := chart addPlotter: (MRStemPlot yValues: #( 1 2 )).
	self assert: stems stemLines first border paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - errors' }
MRStemPlotTest >> testXAndYOfDifferentSizesRaiseError [

	self should: [ MRStemPlot new setXValues: #( 1 2 3 ) yValues: #( 1 2 ) ] raise: Error
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testXValuesYValuesAnswersAStemPlotWithoutChart [

	| stems |
	stems := MRStemPlot xValues: #( 1 2 3 ) yValues: #( 4 -1 2 ).
	self assert: stems yValues equals: #( 4 -1 2 ).
	self assert: stems markerLine size equals: 3
]

{ #category : 'tests' }
MRStemPlotTest >> testYValuesAloneAreLocatedFromZero [

	self
		assert: ((MRStemPlot new
			  setXValues: nil yValues: #( 5 6 );
			  yourself) markerLine collect: [ :each | each dataPoint ] as: Array)
		equals: {
			(0 @ 5).
			(1 @ 6) }
]

{ #category : 'tests - instances' }
MRStemPlotTest >> testYValuesLocatesTheHeadsFromZero [

	self assert: (MRStemPlot yValues: #( 4 -1 2 )) xValues asArray equals: #( 0 1 2 )
]
