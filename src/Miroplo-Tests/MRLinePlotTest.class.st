"
I test `MRLinePlot`: its line and markers, the default widths, sizes and colors, the dashes of the line styles, hiding the line or the markers, the refused markers, and legend entries.
"
Class {
	#name : 'MRLinePlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRLinePlotTest >> line [

	^ MRLinePlot xValues: #( 0 1 2 ) yValues: #( 0 1 4 )
]

{ #category : 'tests' }
MRLinePlotTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests - style' }
MRLinePlotTest >> testAlphaKeepsATransparentColorTransparent [

	self assert: (self line
		 marker: MRMarker circle;
		 alpha: 0.5;
		 markerFaceColor: Color transparent;
		 yourself) markerPatches first background paint color isTransparent
]

{ #category : 'tests' }
MRLinePlotTest >> testAlphaMakesTheLineTransparent [

	self assert: ((self line
		  alpha: 0.5;
		  yourself) linePatch border paint color alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests - means' }
MRLinePlotTest >> testBandFromToDrawsABandBehindTheLine [

	| line patches |
	line := (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 ))
		        bandFrom: #( 0 1 ) to: #( 2 3 );
		        yourself.
	line compute.
	patches := line newPatches.
	self assert: patches size equals: 2.
	self assert: (patches first dataValuesOn: #y) equals: #( 0 3 )
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testBandOfAnotherSizeRaisesError [

	self
		should: [ (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 )) bandFrom: #( 0 ) to: #( 2 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 band lows for 2 points' ]
]

{ #category : 'tests' }
MRLinePlotTest >> testColorIsTheColorOfTheLine [

	self
		assert: (self line
			 color: Color red;
			 yourself) linePatch border paint color
		equals: Color red
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testColorNameRaisesError [

	self should: [ self line color: 'red' ] raise: Error
]

{ #category : 'tests' }
MRLinePlotTest >> testDashesGrowWithTheLineWidth [

	self
		assert: (self line
			 lineStyleDashed;
			 lineWidth: 2;
			 yourself) linePatch border style dashArray
		equals: {
			(3.7 * 2 * self ppp).
			(1.6 * 2 * self ppp) }
]

{ #category : 'tests' }
MRLinePlotTest >> testDefaultColorIsTheFirstColorOfTheCycle [

	self assert: self line linePatch border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRLinePlotTest >> testDefaultLineWidthIsOneAndAHalfPoints [

	self assert: (self line linePatch border width closeTo: 1.5 * self ppp)
]

{ #category : 'tests' }
MRLinePlotTest >> testDefaultMarkerEdgeWidthIsOnePoint [

	self assert: ((self line
		  marker: MRMarker circle;
		  yourself) markerPatches first border width closeTo: self ppp)
]

{ #category : 'tests' }
MRLinePlotTest >> testDefaultMarkerSizeIsSixPoints [

	self
		assert: (self line
			 marker: MRMarker circle;
			 yourself) markerPatches first area
		equals: 36
]

{ #category : 'tests - texts' }
MRLinePlotTest >> testDefaultTextPositionIsTopCenter [

	| line |
	line := self line.
	line texts: #( 'a' 'b' 'c' ).
	self assert: line annotations first textPosition equals: #topCenter
]

{ #category : 'tests - instances' }
MRLinePlotTest >> testFormatInstancesAreLabeledLines [

	self
		assert: ({
			 MRLinePlot instanceLinearDashed.
			 MRLinePlot instanceQuadraticSquares.
			 MRLinePlot instanceCubicTriangles } collect: [ :each | each legendEntries first key ])
		equals: #( 'linear' 'quadratic' 'cubic' )
]

{ #category : 'tests - means' }
MRLinePlotTest >> testHideBand [

	| line |
	line := (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 ))
		        bandFrom: #( 0 1 ) to: #( 2 3 );
		        hideBand;
		        yourself.
	line compute.
	self assert: line newPatches size equals: 1
]

{ #category : 'tests' }
MRLinePlotTest >> testHideLineDrawsOnlyTheMarkers [

	| line |
	line := self line
		        marker: MRMarker circle;
		        hideLine;
		        yourself.
	self assert: line linePatch isNil.
	self assert: line markerPatches size equals: 3
]

{ #category : 'tests' }
MRLinePlotTest >> testHideMarkersRemovesTheMarkers [

	| line |
	line := (MRLinePlot xValues: #( 1 2 3 ) yValues: #( 4 5 6 ))
		        marker: MRMarker circle;
		        hideMarkers;
		        yourself.
	line compute.
	self assertEmpty: line markerPatches.
	self assert: line patches size equals: 1
]

{ #category : 'tests - instances' }
MRLinePlotTest >> testInstanceQuadraticSquaresDrawsOnlySquares [

	| line |
	line := MRLinePlot instanceQuadraticSquares.
	self assert: line patches size equals: 25.
	self assert: line patches asArray equals: line markerPatches asArray
]

{ #category : 'tests' }
MRLinePlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self line
			  label: 'model';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'model' )
]

{ #category : 'tests' }
MRLinePlotTest >> testLinePatchGoesThroughThePoints [

	self assert: self line linePatch dataVertices equals: {
		(0 @ 0).
		(1 @ 1).
		(2 @ 4) }
]

{ #category : 'tests' }
MRLinePlotTest >> testLineStyleDottedDotsTheLine [

	self
		assert: (self line
			 lineStyleDotted;
			 lineWidth: 1;
			 yourself) linePatch border style dashArray
		equals: {
			(1 * self ppp).
			(1.65 * self ppp) }
]

{ #category : 'tests' }
MRLinePlotTest >> testLineStyleSolidAfterDashedDrawsAPlainLine [

	self assertEmpty: (self line
			 lineStyleDashed;
			 lineStyleSolid;
			 yourself) linePatch border style dashArray
]

{ #category : 'tests' }
MRLinePlotTest >> testLineWidthIsInPoints [

	self assert: ((self line
		  lineWidth: 2;
		  yourself) linePatch border width closeTo: 2 * self ppp)
]

{ #category : 'tests' }
MRLinePlotTest >> testMarkerAddsOnePatchPerPoint [

	self
		assert: ((self line
			  marker: MRMarker circle;
			  yourself) markerPatches collect: [ :each | each dataPoint ] as: Array)
		equals: {
			(0 @ 0).
			(1 @ 1).
			(2 @ 4) }
]

{ #category : 'tests' }
MRLinePlotTest >> testMarkerColorsCanBeGiven [

	| marker |
	marker := (self line
		           marker: MRMarker circle;
		           markerFaceColor: Color white;
		           markerEdgeColor: Color black;
		           yourself) markerPatches first.
	self assert: marker background paint color equals: Color white.
	self assert: marker border paint color equals: Color black
]

{ #category : 'tests' }
MRLinePlotTest >> testMarkerEdgeWidthIsInPoints [

	self assert: ((self line
		  marker: MRMarker cross;
		  markerEdgeWidth: 2;
		  yourself) markerPatches first border width closeTo: 2 * self ppp)
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testMarkerGivenAsAStringRaisesError [

	self should: [ (MRLinePlot xValues: #( 1 2 ) yValues: #( 3 4 )) marker: 'o' ] raise: Error withExceptionDo: [ :error |
		self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle: send hideMarkers to draw none' ]
]

{ #category : 'tests' }
MRLinePlotTest >> testMarkerSizeIsInPoints [

	self
		assert: (self line
			 marker: MRMarker circle;
			 markerSize: 10;
			 yourself) markerPatches first area
		equals: 100
]

{ #category : 'tests' }
MRLinePlotTest >> testMarkersTakeTheColorOfTheLine [

	| marker |
	marker := (self line color: Color green;
		           marker: MRMarker square;
		           yourself) markerPatches first.
	self assert: marker background paint color equals: Color green.
	self assert: marker border paint color equals: Color green
]

{ #category : 'tests - means' }
MRLinePlotTest >> testMeansOfAtOnePointPerDistinctX [

	| line |
	line := MRLinePlot meansOf: #( 1 3 10 20 5 ) at: #( 2 2 1 1 3 ).
	self assert: line xValues equals: #( 1 2 3 ).
	self assert: line yValues equals: #( 15 2 5 ).
	self assert: line hasBand
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testNilMarkerRaisesError [

	self should: [ (MRLinePlot xValues: #( 1 2 ) yValues: #( 3 4 )) marker: nil ] raise: Error withExceptionDo: [ :error |
		self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle: send hideMarkers to draw none' ]
]

{ #category : 'tests' }
MRLinePlotTest >> testNoMarkersByDefault [

	self assert: self line markerPatches isEmpty
]

{ #category : 'tests - texts' }
MRLinePlotTest >> testNoTextsByDefault [

	self assertEmpty: self line annotations
]

{ #category : 'tests' }
MRLinePlotTest >> testPatchesAreTheLineThenTheMarkers [

	| line |
	line := self line
		        marker: MRMarker circle;
		        yourself.
	self assert: line patches asArray equals: { line linePatch } , line markerPatches asArray
]

{ #category : 'tests - instances' }
MRLinePlotTest >> testPlotTypeInstancesAreOneLineEach [

	self
		assert: ({
			 MRLinePlot instancePlotTypeMarkers.
			 MRLinePlot instancePlotTypeLine.
			 MRLinePlot instancePlotTypeLineMarkers } collect: [ :each | each class ])
		equals: {
			MRLinePlot.
			MRLinePlot.
			MRLinePlot }
]

{ #category : 'tests' }
MRLinePlotTest >> testPointsGiveTheXAndYValues [

	| line |
	line := MRLinePlot points: {
		        (0 @ 1).
		        (2 @ 3) }.
	self assert: line points equals: {
		(0 @ 1).
		(2 @ 3) }
]

{ #category : 'tests' }
MRLinePlotTest >> testPointsOfNoPointDrawNothing [

	self assertEmpty: (MRLinePlot points: #(  )) patches
]

{ #category : 'tests - means' }
MRLinePlotTest >> testShowStandardDeviationsRecomputesTheBand [

	| line |
	line := MRLinePlot meansOf: #( 1 2 3 4 ) at: #( 0 0 0 0 ).
	line showStandardDeviations.
	self assert: line bandHighs first closeTo: 2.5 + (5 / 3) sqrt
]

{ #category : 'tests' }
MRLinePlotTest >> testSolidLineHasNoDashes [

	self assert: self line linePatch border style dashArray isEmpty
]

{ #category : 'tests - texts' }
MRLinePlotTest >> testTextPositionIsGivenToTheLabels [

	| line |
	line := self line.
	line
		texts: #( 'a' 'b' 'c' );
		textPosition: #bottomRight.
	self assert: (line annotations collect: [ :each | each textPosition ] as: Set) equals: #( #bottomRight ) asSet
]

{ #category : 'tests - texts' }
MRLinePlotTest >> testTextPositionParameterMovesTheYears [

	| parameter chart |
	parameter := MRLinePlot parameters detect: [ :each | each name = #textPosition ].
	self assert: parameter baseExample equals: MRLinePlotPlotlyExamples class >> #basePlotlyConnectedScatter.
	chart := MRLinePlotPlotlyExamples basePlotlyConnectedScatter.
	chart plotters do: [ :each | parameter applyValue: #topLeft to: each ].
	self
		assertCollection: (chart plotters flatCollect: [ :each | each annotations collect: [ :label | label textPosition ] ])
		hasSameElements: #( #topLeft )
]

{ #category : 'tests - texts' }
MRLinePlotTest >> testTextsArePlacedAtTheirPointInTheChart [

	| line chart label |
	line := self line.
	line
		texts: #( 'a' 'b' 'c' );
		textPosition: #bottomRight.
	chart := MRChart new.
	chart addPlotter: line.
	chart extent: 400 @ 300.
	chart forceLayout.
	label := chart plotArea annotations last.
	self assert: label bounds inParent asRectangle origin equals: (chart dataTransform pointFor: 2 @ 4) + label spacing
]

{ #category : 'tests - texts' }
MRLinePlotTest >> testTextsGiveOneLabelPerPoint [

	| line |
	line := self line.
	line texts: #( 'a' 'b' 'c' ).
	self assert: (line annotations collect: [ :each | each text asString ] as: Array) equals: #( 'a' 'b' 'c' ).
	self assert: (line annotations collect: [ :each | each dataPoint ] as: Array) equals: {
		(0 @ 0).
		(1 @ 1).
		(2 @ 4) }
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testTextsOfWrongSizeRaiseError [

	self
		should: [ self line texts: #( 'a' ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 texts for 3 points' ]
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testUnknownTextPositionRaisesError [

	self
		should: [ self line textPosition: #above ]
		raise: Error
		withExceptionDo: [ :error | self assert: (error messageText beginsWith: 'Unknown text position #above') ]
]

{ #category : 'tests - errors' }
MRLinePlotTest >> testXAndYOfDifferentSizesRaiseError [

	self should: [ MRLinePlot xValues: #( 1 2 ) yValues: #( 1 ) ] raise: Error
]
