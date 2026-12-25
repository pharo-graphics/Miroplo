"
I test `MRLine`: its line and markers, the default widths, sizes and colors, the dashes of the line styles, format strings and their errors, and legend entries.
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
		 format: 'o';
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
			 lineStyle: #dashed;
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

{ #category : 'tests - format' }
MRLineTest >> testFormatDashedLine [

	self
		assert: (self line
			 format: '--';
			 yourself) linePatch border style dashArray size
		equals: 2
]

{ #category : 'tests - format' }
MRLineTest >> testFormatInAnyOrder [

	| line |
	line := self line
		        format: ':^';
		        yourself.
	self assert: line markerPatches first marker vertices size equals: 3.
	self deny: line linePatch border style dashArray isEmpty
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

{ #category : 'tests - format' }
MRLineTest >> testFormatKeepsTheColor [

	self
		assert: (self line
			 color: Color black;
			 format: 'o--';
			 yourself) linePatch border paint color
		equals: Color black
]

{ #category : 'tests - format' }
MRLineTest >> testFormatReadsDashDotBeforeDash [

	self
		assert: (self line
			 format: '-.';
			 yourself) linePatch border style dashArray size
		equals: 4
]

{ #category : 'tests - errors' }
MRLineTest >> testFormatWithAColorLetterRaisesError [

	self should: [ self line format: 'r--' ] raise: Error
]

{ #category : 'tests - errors' }
MRLineTest >> testFormatWithACycleNameRaisesError [

	self should: [ self line format: 'C1' ] raise: Error
]

{ #category : 'tests - format' }
MRLineTest >> testFormatWithAMarkerOnlyDrawsNoLine [

	| line |
	line := self line
		        format: 'o';
		        yourself.
	self assert: line linePatch isNil.
	self assert: line markerPatches size equals: 3
]

{ #category : 'tests - format' }
MRLineTest >> testFormatWithMarkerAndLine [

	| line |
	line := self line
		        format: 'o-';
		        yourself.
	self assert: line linePatch isNotNil.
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
MRLineTest >> testLineStyleAcceptsStrings [

	| dashed |
	dashed := self line
		          lineStyle: '--';
		          yourself.
	self assert: dashed linePatch border style dashArray equals: (self line
		 lineStyle: #dashed;
		 yourself) linePatch border style dashArray
]

{ #category : 'tests' }
MRLineTest >> testLineStyleNoneDrawsOnlyTheMarkers [

	| line |
	line := self line
		        marker: MRMarker circle;
		        lineStyle: #none;
		        yourself.
	self assert: line linePatch isNil.
	self assert: line markerPatches size equals: 3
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
MRLineTest >> testSolidLineHasNoDashes [

	self assert: self line linePatch border style dashArray isEmpty
]

{ #category : 'tests - errors' }
MRLineTest >> testUnknownFormatCharacterRaisesError [

	self should: [ self line format: '-z' ] raise: Error
]

{ #category : 'tests - errors' }
MRLineTest >> testUnknownLineStyleRaisesError [

	self should: [ self line lineStyle: #wavy ] raise: Error
]

{ #category : 'tests - errors' }
MRLineTest >> testXAndYOfDifferentSizesRaiseError [

	self should: [ MRLine xValues: #( 1 2 ) yValues: #( 1 ) ] raise: Error
]
