"
I test `MRLine`: its line and markers, the default widths, sizes and colors, the dashes of the line styles, hiding the line or the markers, the refused markers, and legend entries.
"
Class {
	#name : 'MRLineTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRLineTest >> line [

	^ MRLine xValues: #( 0 1 2 ) yValues: #( 0 1 4 )
]

{ #category : 'tests' }
MRLineTest >> ppp [

	^ MRPlotter pixelsPerPoint
]

{ #category : 'tests - style' }
MRLineTest >> testAlphaKeepsATransparentColorTransparent [

	self assert: (self line
		 marker: MRMarker circle;
		 alpha: 0.5;
		 markerFaceColor: Color transparent;
		 yourself) markerPatches first background paint color isTransparent
]

{ #category : 'tests' }
MRLineTest >> testAlphaMakesTheLineTransparent [

	self assert: ((self line
		  alpha: 0.5;
		  yourself) linePatch border paint color alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests' }
MRLineTest >> testColorIsTheColorOfTheLine [

	self
		assert: (self line
			 color: Color red;
			 yourself) linePatch border paint color
		equals: Color red
]

{ #category : 'tests - errors' }
MRLineTest >> testColorNameRaisesError [

	self should: [ self line color: 'red' ] raise: Error
]

{ #category : 'tests' }
MRLineTest >> testDashesGrowWithTheLineWidth [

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
MRLineTest >> testDefaultColorIsTheFirstColorOfTheCycle [

	self assert: self line linePatch border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRLineTest >> testDefaultLineWidthIsOneAndAHalfPoints [

	self assert: (self line linePatch border width closeTo: 1.5 * self ppp)
]

{ #category : 'tests' }
MRLineTest >> testDefaultMarkerEdgeWidthIsOnePoint [

	self assert: ((self line
		  marker: MRMarker circle;
		  yourself) markerPatches first border width closeTo: self ppp)
]

{ #category : 'tests' }
MRLineTest >> testDefaultMarkerSizeIsSixPoints [

	self
		assert: (self line
			 marker: MRMarker circle;
			 yourself) markerPatches first area
		equals: 36
]

{ #category : 'tests - texts' }
MRLineTest >> testDefaultTextPositionIsTopCenter [

	| line |
	line := self line.
	line texts: #( 'a' 'b' 'c' ).
	self assert: line annotations first textPosition equals: #topCenter
]

{ #category : 'tests - instances' }
MRLineTest >> testFormatInstancesAreLabeledLines [

	self
		assert: ({
			 MRLine instanceLinearDashed.
			 MRLine instanceQuadraticSquares.
			 MRLine instanceCubicTriangles } collect: [ :each | each legendEntries first key ])
		equals: #( 'linear' 'quadratic' 'cubic' )
]

{ #category : 'tests' }
MRLineTest >> testHideLineDrawsOnlyTheMarkers [

	| line |
	line := self line
		        marker: MRMarker circle;
		        hideLine;
		        yourself.
	self assert: line linePatch isNil.
	self assert: line markerPatches size equals: 3
]

{ #category : 'tests' }
MRLineTest >> testHideMarkersRemovesTheMarkers [

	| line |
	line := (MRLine xValues: #( 1 2 3 ) yValues: #( 4 5 6 ))
		        marker: MRMarker circle;
		        hideMarkers;
		        yourself.
	line compute.
	self assertEmpty: line markerPatches.
	self assert: line patches size equals: 1
]

{ #category : 'tests - instances' }
MRLineTest >> testInstanceQuadraticSquaresDrawsOnlySquares [

	| line |
	line := MRLine instanceQuadraticSquares.
	self assert: line patches size equals: 25.
	self assert: line patches asArray equals: line markerPatches asArray
]

{ #category : 'tests' }
MRLineTest >> testLabelGivesALegendEntry [

	self
		assert: ((self line
			  label: 'model';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'model' )
]

{ #category : 'tests' }
MRLineTest >> testLinePatchGoesThroughThePoints [

	self assert: self line linePatch dataVertices equals: {
		(0 @ 0).
		(1 @ 1).
		(2 @ 4) }
]

{ #category : 'tests' }
MRLineTest >> testLineStyleDottedDotsTheLine [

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
MRLineTest >> testLineStyleSolidAfterDashedDrawsAPlainLine [

	self assertEmpty: (self line
			 lineStyleDashed;
			 lineStyleSolid;
			 yourself) linePatch border style dashArray
]

{ #category : 'tests' }
MRLineTest >> testLineWidthIsInPoints [

	self assert: ((self line
		  lineWidth: 2;
		  yourself) linePatch border width closeTo: 2 * self ppp)
]

{ #category : 'tests' }
MRLineTest >> testMarkerAddsOnePatchPerPoint [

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
MRLineTest >> testMarkerColorsCanBeGiven [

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
MRLineTest >> testMarkerEdgeWidthIsInPoints [

	self assert: ((self line
		  marker: MRMarker cross;
		  markerEdgeWidth: 2;
		  yourself) markerPatches first border width closeTo: 2 * self ppp)
]

{ #category : 'tests - errors' }
MRLineTest >> testMarkerGivenAsAStringRaisesError [

	self should: [ (MRLine xValues: #( 1 2 ) yValues: #( 3 4 )) marker: 'o' ] raise: Error withExceptionDo: [ :error |
		self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle: send hideMarkers to draw none' ]
]

{ #category : 'tests' }
MRLineTest >> testMarkerSizeIsInPoints [

	self
		assert: (self line
			 marker: MRMarker circle;
			 markerSize: 10;
			 yourself) markerPatches first area
		equals: 100
]

{ #category : 'tests' }
MRLineTest >> testMarkersTakeTheColorOfTheLine [

	| marker |
	marker := (self line color: Color green;
		           marker: MRMarker square;
		           yourself) markerPatches first.
	self assert: marker background paint color equals: Color green.
	self assert: marker border paint color equals: Color green
]

{ #category : 'tests - errors' }
MRLineTest >> testNilMarkerRaisesError [

	self should: [ (MRLine xValues: #( 1 2 ) yValues: #( 3 4 )) marker: nil ] raise: Error withExceptionDo: [ :error |
		self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle: send hideMarkers to draw none' ]
]

{ #category : 'tests' }
MRLineTest >> testNoMarkersByDefault [

	self assert: self line markerPatches isEmpty
]

{ #category : 'tests - texts' }
MRLineTest >> testNoTextsByDefault [

	self assertEmpty: self line annotations
]

{ #category : 'tests' }
MRLineTest >> testPatchesAreTheLineThenTheMarkers [

	| line |
	line := self line
		        marker: MRMarker circle;
		        yourself.
	self assert: line patches asArray equals: { line linePatch } , line markerPatches asArray
]

{ #category : 'tests - instances' }
MRLineTest >> testPlotTypeInstancesAreOneLineEach [

	self
		assert: ({
			 MRLine instancePlotTypeMarkers.
			 MRLine instancePlotTypeLine.
			 MRLine instancePlotTypeLineMarkers } collect: [ :each | each class ])
		equals: {
			MRLine.
			MRLine.
			MRLine }
]

{ #category : 'tests' }
MRLineTest >> testPointsGiveTheXAndYValues [

	| line |
	line := MRLine points: {
		        (0 @ 1).
		        (2 @ 3) }.
	self assert: line points equals: {
		(0 @ 1).
		(2 @ 3) }
]

{ #category : 'tests' }
MRLineTest >> testPointsOfNoPointDrawNothing [

	self assertEmpty: (MRLine points: #(  )) patches
]

{ #category : 'tests' }
MRLineTest >> testSolidLineHasNoDashes [

	self assert: self line linePatch border style dashArray isEmpty
]

{ #category : 'tests - texts' }
MRLineTest >> testTextPositionIsGivenToTheLabels [

	| line |
	line := self line.
	line
		texts: #( 'a' 'b' 'c' );
		textPosition: #bottomRight.
	self assert: (line annotations collect: [ :each | each textPosition ] as: Set) equals: #( #bottomRight ) asSet
]

{ #category : 'tests - texts' }
MRLineTest >> testTextPositionParameterMovesTheYears [

	| parameter chart |
	parameter := MRLine parameters detect: [ :each | each name = #textPosition ].
	self assert: parameter baseExample equals: MRLinePlotlyExamples class >> #basePlotlyConnectedScatter.
	chart := MRLinePlotlyExamples basePlotlyConnectedScatter.
	chart plotters do: [ :each | parameter applyValue: #topLeft to: each ].
	self
		assertCollection: (chart plotters flatCollect: [ :each | each annotations collect: [ :label | label textPosition ] ])
		hasSameElements: #( #topLeft )
]

{ #category : 'tests - texts' }
MRLineTest >> testTextsArePlacedAtTheirPointInTheChart [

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
MRLineTest >> testTextsGiveOneLabelPerPoint [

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
MRLineTest >> testTextsOfWrongSizeRaiseError [

	self
		should: [ self line texts: #( 'a' ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 texts for 3 points' ]
]

{ #category : 'tests - errors' }
MRLineTest >> testUnknownTextPositionRaisesError [

	self
		should: [ self line textPosition: #above ]
		raise: Error
		withExceptionDo: [ :error | self assert: (error messageText beginsWith: 'Unknown text position #above') ]
]

{ #category : 'tests - errors' }
MRLineTest >> testXAndYOfDifferentSizesRaiseError [

	self should: [ MRLine xValues: #( 1 2 ) yValues: #( 1 ) ] raise: Error
]
