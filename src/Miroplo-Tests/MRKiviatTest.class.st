"
I test `MRKiviat`, its rows and its axes: the scales shared by the axes or their own, the labels, the rings and frame, the legend, the rendering and the interaction of the rows, and the errors for rows that do not match the axes.
"
Class {
	#name : 'MRKiviatTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRKiviatTest >> assertRadiiOf: aRow are: aCollection [

	(self radiiOf: aRow) with: aCollection do: [ :found :expected | self assert: found closeTo: expected ].
	self assert: aRow polygonPatch dataVertices size equals: aCollection size
]

{ #category : 'tests' }
MRKiviatTest >> namesOf: aKiviat [

	^ (aKiviat ticks select: [ :each | each axis = #x ] thenCollect: [ :each | each label text asString ]) asArray
]

{ #category : 'tests' }
MRKiviatTest >> newKiviat [
	"Answer a kiviat of four axes: up, left, down and right."

	^ MRKiviat new
		  extent: 400 @ 400;
		  axisNames: #( 'a' 'b' 'c' 'd' );
		  yourself
]

{ #category : 'tests' }
MRKiviatTest >> radiiOf: aRow [
	"Answer the fractions of the radius at which aRow shows its values."

	^ aRow polygonPatch dataVertices collect: [ :each | each y ]
]

{ #category : 'tests' }
MRKiviatTest >> ringLabelsOf: aKiviat at: anIndex [
	"Answer the labels along the axis at anIndex, from the center to the edge."

	| angle |
	angle := aKiviat angleAt: anIndex.
	^ (aKiviat ticks select: [ :each | each axis = #y and: [ each angle = angle ] ] thenCollect: [ :each | each label text asString ])
		  asArray
]

{ #category : 'tests' }
MRKiviatTest >> testAKiviatHasOnePlotHoldingItsRows [

	| kiviat rows |
	kiviat := MRKiviat new.
	rows := kiviat addRows: #( #( 1 2 3 ) #( 3 2 1 ) ).
	self assert: kiviat plotters size equals: 1.
	self assert: kiviat plotters first rows asArray equals: rows asArray
]

{ #category : 'tests' }
MRKiviatTest >> testAddRowAnswersARowOfTheKiviat [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 4 ).
	self assert: row plot chart identicalTo: kiviat.
	self assert: kiviat rows asArray equals: { row }.
	self assert: row values equals: #( 1 2 3 4 )
]

{ #category : 'tests' }
MRKiviatTest >> testAddRowsAnswersTheRows [

	| kiviat |
	kiviat := self newKiviat.
	self assert: (kiviat addRows: #( #( 1 2 3 4 ) #( 4 3 2 1 ) )) asArray equals: kiviat rows asArray
]

{ #category : 'tests' }
MRKiviatTest >> testAxesAreEvenlySpaced [

	self assert: (self newKiviat angleAt: 2) closeTo: Float halfPi
]

{ #category : 'tests' }
MRKiviatTest >> testAxesAreNumberedWithoutNames [

	| kiviat |
	kiviat := MRKiviat new.
	kiviat addRow: #( 5 6 7 ).
	self assert: (self namesOf: kiviat) equals: #( '1' '2' '3' )
]

{ #category : 'tests' }
MRKiviatTest >> testAxesShareTheirScaleByDefault [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 5 ).
	self assertRadiiOf: row are: #( 0.2 0.4 0.6 1 )
]

{ #category : 'tests' }
MRKiviatTest >> testAxisLimitsMoveTheRowsAlreadyAdded [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	row := kiviat addRow: #( 1 2 3 5 ).
	(kiviat axisAt: 4) limits: #( 0 5 ).
	self assertRadiiOf: row are: #( 0.1 0.2 0.3 1 )
]

{ #category : 'tests' }
MRKiviatTest >> testAxisLimitsWinOverTheOnesOfTheKiviat [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	(kiviat axisAt: 2) limits: #( 0 4 ).
	row := kiviat addRow: #( 1 2 3 5 ).
	self assertRadiiOf: row are: #( 0.1 0.5 0.3 0.5 )
]

{ #category : 'tests' }
MRKiviatTest >> testAxisNamedAnswersTheAxis [

	| kiviat |
	kiviat := self newKiviat.
	self assert: (kiviat axisNamed: 'b') identicalTo: (kiviat axisAt: 2)
]

{ #category : 'tests' }
MRKiviatTest >> testAxisNamesLabelTheAxes [

	self assert: (self namesOf: self newKiviat) equals: #( 'a' 'b' 'c' 'd' )
]

{ #category : 'tests - errors' }
MRKiviatTest >> testAxisNamesOfAnotherSizeThanTheRowsRaiseError [

	| kiviat |
	kiviat := self newKiviat.
	kiviat addRow: #( 1 2 3 4 ).
	self
		should: [ kiviat axisNames: #( 'a' 'b' ) ]
		raise: Error
		whoseDescriptionIncludes: '4 values for 2 axes'
		description: 'the sizes differ'
]

{ #category : 'tests' }
MRKiviatTest >> testAxisWithItsOwnLimitsDoesNotCountInTheSharedScale [

	| kiviat row |
	kiviat := self newKiviat.
	(kiviat axisAt: 4) limits: #( 0 1000 ).
	row := kiviat addRow: #( 1 2 5 500 ).
	self assertRadiiOf: row are: #( 0.2 0.4 1 0.5 )
]

{ #category : 'tests' }
MRKiviatTest >> testBeCircularMakesTheRingsCircles [

	| kiviat |
	kiviat := self newKiviat.
	kiviat beCircular.
	self deny: kiviat isPolygonal.
	self assert:
		((kiviat plotArea gridLines select: [ :each | each axis = #y ]) allSatisfy: [ :each | each geometry isKindOf: BlCircleGeometry ]).
	self assert: (kiviat plotArea geometry isKindOf: BlCircleGeometry)
]

{ #category : 'tests' }
MRKiviatTest >> testChangingTheValuesMovesTheRow [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	row := kiviat addRow: #( 1 2 3 5 ).
	row values: #( 5 5 5 5 ).
	self assertRadiiOf: row are: #( 0.5 0.5 0.5 0.5 )
]

{ #category : 'tests' }
MRKiviatTest >> testClickInsideTheRowReachesIt [

	| kiviat row clicked |
	clicked := nil.
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	row := kiviat addRow: #( 5 5 5 5 ).
	kiviat kiviatPlot whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	kiviat inNewHeadlessSpaceDo: [ :space |
		space settle.
		kiviat eventSimulator clickAt: kiviat plotBounds center + (10 @ 10) ].
	self assert: clicked identicalTo: row polygonPatch
]

{ #category : 'tests' }
MRKiviatTest >> testDifferentScalesAreLabeledOnEachAxis [

	| kiviat |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	(kiviat axisAt: 2) limits: #( 50 0 ).
	self assert: (self ringLabelsOf: kiviat at: 1) equals: #( '2' '4' '6' '8' '10' ).
	self assert: (self ringLabelsOf: kiviat at: 2) equals: #( '40' '30' '20' '10' '0' )
]

{ #category : 'tests' }
MRKiviatTest >> testDisplayedAsOutlinesLeavesTheOutline [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 4 ).
	row displayedAsOutlines.
	self assert: row polygonPatch background paint color isTransparent.
	self deny: row polygonPatch border paint color isTransparent
]

{ #category : 'tests' }
MRKiviatTest >> testEachAxisHasALine [

	| kiviat |
	kiviat := self newKiviat.
	self assert: (kiviat plotArea gridLines count: [ :each | each axis = #x ]) equals: 4
]

{ #category : 'tests' }
MRKiviatTest >> testEqualZeroValuesAreAtTheCenter [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 0 0 0 0 ).
	self assertRadiiOf: row are: #( 0 0 0 0 )
]

{ #category : 'tests' }
MRKiviatTest >> testFirstAxisIsAtTheTop [

	| kiviat |
	kiviat := self newKiviat.
	self assert: kiviat startAngle equals: 90.
	self assert: (kiviat angleAt: 1) equals: 0
]

{ #category : 'tests' }
MRKiviatTest >> testGridFalseRemovesTheRings [

	| kiviat |
	kiviat := self newKiviat.
	kiviat grid: false.
	self assert: kiviat plotArea gridLines isEmpty
]

{ #category : 'tests' }
MRKiviatTest >> testInvertedLimitsPutTheLowValuesOutside [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	(kiviat axisAt: 1) limits: #( 10 0 ).
	row := kiviat addRow: #( 2 2 2 2 ).
	self assertRadiiOf: row are: #( 0.8 0.2 0.2 0.2 )
]

{ #category : 'tests' }
MRKiviatTest >> testLabelsStayInTheKiviat [

	| kiviat |
	kiviat := self newKiviat.
	kiviat
		axisNames: #( 'mechanical properties' 'chemical stability' 'thermal stability' 'device integration' 'cost' );
		title: 'A title'.
	kiviat inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: (kiviat ticks allSatisfy: [ :each |
			 ((0 @ 0 extent: kiviat extent) expandBy: 0.01) containsRect: each label bounds inParent asRectangle ]) ]
]

{ #category : 'tests' }
MRKiviatTest >> testLegendShowsTheLabelsOfTheRows [

	| kiviat |
	kiviat := self newKiviat.
	(kiviat addRow: #( 1 2 3 4 )) label: 'first'.
	kiviat addRow: #( 1 1 1 1 ).
	(kiviat addRow: #( 4 3 2 1 )) label: 'third'.
	kiviat legend.
	self assert: kiviat legendElement labels asArray equals: #( 'first' 'third' )
]

{ #category : 'tests' }
MRKiviatTest >> testLimitsAreGivenToAllAxes [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	row := kiviat addRow: #( 1 2 3 5 ).
	self assertRadiiOf: row are: #( 0.1 0.2 0.3 0.5 )
]

{ #category : 'tests' }
MRKiviatTest >> testLiveElementOfAPlotAloneIsAKiviat [

	| plot |
	plot := MRKiviatPlot new.
	plot addRow: #( 1 2 3 ).
	self assert: (plot liveElement isKindOf: MRFigure).
	self assert: plot liveElement charts first class equals: MRKiviat
]

{ #category : 'tests' }
MRKiviatTest >> testLogAxis [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	(kiviat axisAt: 1)
		logScale;
		limits: #( 1 10000 ).
	row := kiviat addRow: #( 100 2 2 2 ).
	self assertRadiiOf: row are: #( 0.5 0.2 0.2 0.2 )
]

{ #category : 'tests' }
MRKiviatTest >> testLogAxisCoversWholeDecades [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat shareScale: false.
	(kiviat axisAt: 1) logScale.
	row := kiviat addRow: #( 10 5 5 5 ).
	kiviat addRow: #( 300 5 5 5 ).
	self assert: (kiviat axisAt: 1) shownLimits equals: #( 10 1000 ).
	self assertRadiiOf: row are: #( 0 1 1 1 )
]

{ #category : 'tests' }
MRKiviatTest >> testLogAxisIgnoresLimitsIncludingZero [

	| kiviat |
	kiviat := self newKiviat.
	kiviat limits: #( 0 10 ).
	(kiviat axisAt: 1) logScale.
	kiviat addRow: #( 20 2 2 2 ).
	self assert: (kiviat axisAt: 1) shownLimits equals: #( 10 100 ).
	self assert: (kiviat axisAt: 2) shownLimits equals: #( 0 10 )
]

{ #category : 'tests' }
MRKiviatTest >> testLogAxisLabels [

	| kiviat |
	kiviat := self newKiviat.
	kiviat ringCount: 4.
	(kiviat axisAt: 1)
		logScale;
		limits: #( 1 10000 ).
	self assert: (self ringLabelsOf: kiviat at: 1) equals: #( '10' '100' '1000' '10000' )
]

{ #category : 'tests' }
MRKiviatTest >> testLogScaleOfValuesBelowTheLimitIsAtTheCenter [

	| kiviat row points |
	kiviat := self newKiviat.
	(kiviat axisAt: 1)
		logScale;
		limits: #( 10 1000 ).
	row := kiviat addRow: #( 1 5 5 5 ).
	kiviat plotBounds: (0 @ 0 corner: 100 @ 100).
	points := row polygonPatch dataVertices collect: [ :each | kiviat dataTransform pointFor: each ].
	self assert: points first equals: 50 @ 50
]

{ #category : 'tests' }
MRKiviatTest >> testMarkersAreOnTheValues [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 5 ).
	row showMarkers.
	self assert: (row markerPatches collect: [ :each | each dataPoint ] as: Array) equals: row polygonPatch dataVertices
]

{ #category : 'tests' }
MRKiviatTest >> testMarkersFollowTheScale [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 5 ).
	row showMarkers.
	kiviat limits: #( 0 10 ).
	self assert: row markerPatches last dataPoint y equals: 1 / 2
]

{ #category : 'tests' }
MRKiviatTest >> testNegativeValuesMoveTheCenter [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( -5 0 5 10 ).
	self assert: (kiviat axisAt: 1) shownLimits equals: #( -5 20 ).
	self assertRadiiOf: row are: #( 0 0.2 0.4 0.6 )
]

{ #category : 'tests' }
MRKiviatTest >> testNoMarkerByDefault [

	self assert: (self newKiviat addRow: #( 1 2 3 4 )) markerPatches isEmpty
]

{ #category : 'tests' }
MRKiviatTest >> testPolygonalFrameHasACornerPerAxis [

	| kiviat |
	kiviat := self newKiviat.
	kiviat inNewHeadlessSpaceDo: [ :space |
		| side |
		space settle.
		side := kiviat plotArea width.
		self assert: kiviat plotArea geometry vertices size equals: 4.
		self assert: (kiviat plotArea geometry vertices first x closeTo: side / 2).
		self assert: (kiviat plotArea geometry vertices first y closeTo: 0 precision: 0.001) ]
]

{ #category : 'tests' }
MRKiviatTest >> testRingCountSetsTheRings [

	| kiviat |
	kiviat := self newKiviat.
	kiviat
		limits: #( 0 8 );
		ringCount: 4.
	self
		assert: (kiviat plotArea gridLines select: [ :each | each axis = #y ] thenCollect: [ :each | each location ]) asArray
		equals: {
			(1 / 4).
			(1 / 2).
			(3 / 4) }
]

{ #category : 'tests' }
MRKiviatTest >> testRingLabelsAreRounded [

	| kiviat |
	kiviat := self newKiviat.
	kiviat
		limits: #( 0 10 );
		ringCount: 3.
	self assert: (self ringLabelsOf: kiviat at: 1) equals: #( '3.3' '6.7' '10.0' )
]

{ #category : 'tests' }
MRKiviatTest >> testRingsArePolygonsByDefault [

	| kiviat rings |
	kiviat := self newKiviat.
	rings := kiviat plotArea gridLines select: [ :each | each axis = #y ].
	self assert: rings size equals: 4.
	self assert: (rings allSatisfy: [ :each | each geometry isKindOf: BlPolygonGeometry ]).
	self assert: kiviat isPolygonal
]

{ #category : 'tests' }
MRKiviatTest >> testRowIsFilledWithItsTransparentColor [

	| kiviat row color |
	color := MRQualitativePalette set1 colorAt: 3.
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 4 ).
	row
		color: color;
		alpha: 0.5.
	self assert: row polygonPatch background paint color equals: (color alpha: 0.5).
	self assert: row polygonPatch border paint color equals: color
]

{ #category : 'tests' }
MRKiviatTest >> testRowIsPaintedOnItsValues [
	"The row is a square of half the radius."

	| kiviat color form center radius |
	color := MRQualitativePalette set1 colorAt: 1.
	kiviat := self newKiviat.
	kiviat
		limits: #( 0 10 );
		grid: false.
	(kiviat addRow: #( 5 5 5 5 ))
		color: color;
		alpha: 1.
	form := kiviat asForm.
	center := kiviat plotBounds center.
	radius := kiviat plotBounds width / 2.
	self assert: (form colorAt: (center + (0 @ (radius * 0.4))) rounded) equals: color.
	self assert: (form colorAt: (center + (0 @ (radius * 0.6))) rounded) equals: Color white.
	self assert: (form colorAt: (center + (radius * 0.4) asPoint) rounded) equals: Color white
]

{ #category : 'tests - errors' }
MRKiviatTest >> testRowOfAnotherSizeRaisesError [

	| kiviat |
	kiviat := self newKiviat.
	self
		should: [ kiviat addRow: #( 1 2 3 ) ]
		raise: Error
		whoseDescriptionIncludes: '3 values for 4 axes'
		description: 'the sizes differ'
]

{ #category : 'tests' }
MRKiviatTest >> testRowsTakeTheColorsOfThePalette [

	| kiviat second |
	kiviat := self newKiviat.
	kiviat palette: MRQualitativePalette set1.
	kiviat addRow: #( 1 2 3 4 ).
	second := kiviat addRow: #( 4 3 2 1 ).
	self assert: second polygonPatch border paint color equals: (MRQualitativePalette set1 colorAt: 2)
]

{ #category : 'tests' }
MRKiviatTest >> testShareScaleFalseScalesEachAxisOnItsValues [

	| kiviat row |
	kiviat := self newKiviat.
	kiviat shareScale: false.
	row := kiviat addRow: #( 1 20 50 100 ).
	kiviat addRow: #( 5 100 25 1000 ).
	self assertRadiiOf: row are: #( 0.2 0.2 1 0.1 )
]

{ #category : 'tests' }
MRKiviatTest >> testSharedScaleCoversAllRows [

	| kiviat row |
	kiviat := self newKiviat.
	row := kiviat addRow: #( 1 2 3 5 ).
	kiviat addRow: #( 10 10 10 10 ).
	self assertRadiiOf: row are: #( 0.1 0.2 0.3 0.5 )
]

{ #category : 'tests' }
MRKiviatTest >> testSharedScaleIsLabeledOnTheFirstAxisOnly [

	| kiviat |
	kiviat := self newKiviat.
	kiviat addRow: #( 1 2 3 5 ).
	self assert: (self ringLabelsOf: kiviat at: 1) equals: #( '1' '2' '3' '4' '5' ).
	self assert: (self ringLabelsOf: kiviat at: 2) isEmpty
]

{ #category : 'tests' }
MRKiviatTest >> testTickFormatterLabelsTheAxis [

	| kiviat |
	kiviat := self newKiviat.
	kiviat limits: #( 0 100 ).
	(kiviat axisAt: 1) tickFormatter: [ :each | each printString , ' %' ].
	self assert: (self ringLabelsOf: kiviat at: 1) first equals: '20 %'
]

{ #category : 'tests' }
MRKiviatTest >> testTwoAxesHaveACircularFrame [

	| kiviat |
	kiviat := MRKiviat new.
	kiviat addRow: #( 1 2 ).
	self deny: kiviat isPolygonal
]

{ #category : 'tests - errors' }
MRKiviatTest >> testUnknownAxisRaisesError [

	self should: [ self newKiviat axisNamed: 'z' ] raise: NotFound
]

{ #category : 'tests' }
MRKiviatTest >> testValueLabelsStayInsideTheFrame [
	"The label of the edge would overlap the name of the axis."

	| kiviat bounds |
	kiviat := self newKiviat.
	(kiviat axisAt: 2) limits: #( 0 100000 ).
	kiviat inNewHeadlessSpaceDo: [ :space |
		space settle.
		bounds := kiviat ticks select: [ :each | each axis = #y ] thenCollect: [ :each | each label bounds inParent asRectangle ].
		self assert: (bounds allSatisfy: [ :each | (kiviat plotBounds expandBy: 0.01) containsRect: each ]) ]
]

{ #category : 'tests - errors' }
MRKiviatTest >> testValuesOfAnotherSizeRaiseError [

	| row |
	row := self newKiviat addRow: #( 1 2 3 4 ).
	self
		should: [ row values: #( 1 2 ) ]
		raise: Error
		whoseDescriptionIncludes: '2 values for 4 axes'
		description: 'the sizes differ'
]
