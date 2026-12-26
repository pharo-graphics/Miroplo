"
I test `MRPolarChart`: its limits, ticks, grid, round plot area, legend and title, and the rendering and interaction of its bars.
"
Class {
	#name : 'MRPolarChartTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRPolarChartTest >> clickedPatchOf: aChart at: aDataPoint [
	"Answer the bar of aChart a click at aDataPoint (an angle @ a radius) reaches, nil when it reaches none."

	| clicked |
	clicked := nil.
	aChart plotters first whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	aChart inNewHeadlessSpaceDo: [ :space |
		space settle.
		aChart eventSimulator clickAt: aChart plotBounds origin + (aChart dataTransform pointFor: aDataPoint) ].
	^ clicked
]

{ #category : 'tests' }
MRPolarChartTest >> labelsOn: anAxis of: aChart [

	^ (aChart ticks select: [ :each | each axis = anAxis ] thenCollect: [ :each | each label text asString ]) asArray
]

{ #category : 'tests' }
MRPolarChartTest >> newChart [

	^ MRPolarChart new
		  extent: 400 @ 300;
		  yourself
]

{ #category : 'tests' }
MRPolarChartTest >> newChartOfTwoBars [
	"Answer a chart with a bar on the right and one on the left, each a quarter turn wide."

	| chart |
	chart := self newChart.
	(chart
		 barXValues: {
			 0.
			 Float pi }
		 heightValues: #( 10 10 )) width: Float halfPi.
	^ chart
]

{ #category : 'tests' }
MRPolarChartTest >> testAnglesAreLabeledInDegrees [

	self
		assert: (self labelsOn: #x of: self newChart)
		equals: (#( 0 45 90 135 180 225 270 315 ) collect: [ :each | each printString , '°' ])
]

{ #category : 'tests' }
MRPolarChartTest >> testBarIsPaintedInItsSector [
	"A bar centered on the top, one eighth of a turn wide on each side."

	| chart color bars form center radius |
	color := MRQualitativePalette set1 colorAt: 1.
	chart := self newChart.
	chart grid: false.
	bars := chart barXValues: { Float halfPi } heightValues: #( 10 ).
	bars width: Float halfPi.
	bars series first color: color.
	chart yLimits: #( 0 10 ).
	chart yTicks: #(  ).
	form := chart asForm.
	center := chart plotBounds center.
	radius := chart plotBounds width / 2.
	self assert: (form colorAt: (center - (0 @ (radius * 0.9))) rounded) equals: color.
	self assert: (form colorAt: (center + (0 @ (radius * 0.9))) rounded) equals: Color white.
	self assert: (form colorAt: (center + (radius * 0.9 @ 0)) rounded) equals: Color white
]

{ #category : 'tests' }
MRPolarChartTest >> testBarsStandOnTheirBottom [

	| chart color bars form center radius |
	color := MRQualitativePalette set1 colorAt: 1.
	chart := self newChart.
	chart grid: false.
	bars := chart barXValues: { Float halfPi } heightValues: #( 5 ).
	bars
		width: Float halfPi;
		bottom: 5.
	bars series first color: color.
	chart yLimits: #( 0 10 ).
	chart yTicks: #(  ).
	form := chart asForm.
	center := chart plotBounds center.
	radius := chart plotBounds width / 2.
	self assert: (form colorAt: (center - (0 @ (radius * 0.75))) rounded) equals: color.
	self assert: (form colorAt: (center - (0 @ (radius * 0.25))) rounded) equals: Color white
]

{ #category : 'tests' }
MRPolarChartTest >> testCirclesOfTheGridAreCentered [

	| chart circle |
	chart := self newChart.
	chart yLimits: #( 0 10 ).
	chart yTicks: #( 5 ).
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		circle := chart plotArea gridLines detect: [ :each | each axis = #y ].
		self assert: circle bounds inParent center equals: chart plotArea extent / 2.
		self assert: circle width closeTo: chart plotArea width / 2 ]
]

{ #category : 'tests' }
MRPolarChartTest >> testClickBetweenTheSectorsReachesNoBar [

	self assert: (self clickedPatchOf: self newChartOfTwoBars at: Float halfPi @ 5) isNil
]

{ #category : 'tests' }
MRPolarChartTest >> testClickInTheSectorReachesTheBar [

	| chart |
	chart := self newChartOfTwoBars.
	self assert: (self clickedPatchOf: chart at: Float pi @ 5) identicalTo: chart patches second
]

{ #category : 'tests' }
MRPolarChartTest >> testCounterClockFalseTurnsClockwise [

	| chart |
	chart := self newChart.
	chart counterClock: false.
	self deny: chart dataTransform counterClock
]

{ #category : 'tests' }
MRPolarChartTest >> testEmptyChartHasRadiiFromZeroToOne [

	self assert: self newChart yLimits equals: #( 0 1 )
]

{ #category : 'tests' }
MRPolarChartTest >> testGridFalseRemovesTheLines [

	| chart |
	chart := self newChart.
	chart grid: false.
	self assert: chart plotArea gridLines isEmpty
]

{ #category : 'tests' }
MRPolarChartTest >> testGridIsShownByDefault [

	| chart |
	chart := self newChart.
	chart barXValues: #( 0 1 ) heightValues: #( 5 8.5 ).
	self assert: (chart plotArea gridLines count: [ :each | each axis = #x ]) equals: 8.
	self assert: (chart plotArea gridLines count: [ :each | each axis = #y ]) equals: 4
]

{ #category : 'tests' }
MRPolarChartTest >> testHistogramsAreRoses [

	| chart histogram |
	chart := self newChart.
	histogram := (chart addPlotter: (MRHistogramPlot xValues: #( 1 1 2 )))
		             binEdges: #( 0 1.5 3 );
		             yourself.
	self assert: (histogram patches allSatisfy: [ :each | each geometry isKindOf: BlAnnulusSectorGeometry ])
]

{ #category : 'tests' }
MRPolarChartTest >> testLabelsStayInTheChart [

	| chart |
	chart := self newChart.
	chart
		title: 'A title';
		xTickFormatter: [ :each | 'a rather long label' ].
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: (chart ticks allSatisfy: [ :each |
			 ((0 @ 0 extent: chart extent) expandBy: 0.01) containsRect: each label bounds inParent asRectangle ]) ]
]

{ #category : 'tests' }
MRPolarChartTest >> testLegendIsInTheUpperRightCorner [

	| chart |
	chart := self newChart.
	(chart barXValues: #( 0 1 ) heightValues: #( 5 10 )) series first label: 'bars'.
	chart legend.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: chart legendElement bounds inParent right closeTo: chart width - 6.
		self assert: chart legendElement position y closeTo: 6 ]
]

{ #category : 'tests' }
MRPolarChartTest >> testLegendIsOutsideThePlotArea [

	| chart |
	chart := self newChart.
	(chart barXValues: #( 0 1 ) heightValues: #( 5 10 )) series first label: 'bars'.
	chart legend.
	self assert: chart legendElement labels asArray equals: #( 'bars' ).
	self assert: chart legendElement parent identicalTo: chart
]

{ #category : 'tests' }
MRPolarChartTest >> testLegendIsReplacedAtEachRebuild [

	| chart bars |
	chart := self newChart.
	bars := chart barXValues: #( 0 1 ) heightValues: #( 5 10 ).
	bars series first label: 'bars'.
	chart legend.
	bars series first label: 'others'.
	self assert: (chart children asArray count: [ :each | each isKindOf: MRLegend ]) equals: 1.
	self assert: chart legendElement labels asArray equals: #( 'others' )
]

{ #category : 'tests' }
MRPolarChartTest >> testNegativeRadiiMoveTheCenter [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( -5 10 )).
	self assert: chart yLimits first equals: -5
]

{ #category : 'tests' }
MRPolarChartTest >> testNoLegendByDefault [

	| chart |
	chart := self newChart.
	(chart barXValues: #( 0 1 ) heightValues: #( 5 10 )) series first label: 'bars'.
	self assert: chart legendElement isNil
]

{ #category : 'tests' }
MRPolarChartTest >> testPlotAreaIsSquare [

	| chart |
	chart := self newChart.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		self assert: chart plotArea width equals: chart plotArea height.
		self assert: chart plotArea width > 200 ]
]

{ #category : 'tests' }
MRPolarChartTest >> testRadiiHaveAMarginAtTheEdge [

	| chart |
	chart := self newChart.
	chart barXValues: #( 0 1 ) heightValues: #( 5 10 ).
	self assert: chart yLimits last closeTo: 10.5
]

{ #category : 'tests' }
MRPolarChartTest >> testRadiiStartAtZero [

	| chart |
	chart := self newChart.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 5 10 )).
	self assert: chart yLimits first equals: 0
]

{ #category : 'tests' }
MRPolarChartTest >> testStartAngleTurnsTheChart [

	| chart |
	chart := self newChart.
	chart startAngle: 90.
	self assert: chart dataTransform startAngle equals: 90.
	self assert: chart startAngle equals: 90
]

{ #category : 'tests' }
MRPolarChartTest >> testTheCenterHasNoTick [

	| chart |
	chart := self newChart.
	chart barXValues: #( 0 1 ) heightValues: #( 5 8.5 ).
	self assert: (self labelsOn: #y of: chart) equals: #( '2' '4' '6' '8' )
]

{ #category : 'tests' }
MRPolarChartTest >> testTitleIsAboveTheLabels [

	| chart top |
	chart := self newChart.
	chart title: 'A title'.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		top := (chart ticks collect: [ :each | each label position y ]) min.
		self assert: chart titleElement bounds inParent bottom <= top.
		self assert: chart titleElement position y >= 0 ]
]

{ #category : 'tests' }
MRPolarChartTest >> testXTickFormatterLabelsTheAngles [

	| chart |
	chart := self newChart.
	chart
		xTicks: #( 0 1 );
		xTickFormatter: [ :each | 'a' , each printString ].
	self assert: (self labelsOn: #x of: chart) equals: #( 'a0' 'a1' )
]

{ #category : 'tests' }
MRPolarChartTest >> testXTicksAreAngles [

	| chart |
	chart := self newChart.
	chart xTicks: {
		0.
		Float pi }.
	self assert: (self labelsOn: #x of: chart) equals: #( '0°' '180°' )
]

{ #category : 'tests' }
MRPolarChartTest >> testYLimitsReplaceTheRadii [

	| chart |
	chart := self newChart.
	chart barXValues: #( 0 1 ) heightValues: #( 5 10 ).
	chart yLimits: #( 0 20 ).
	self assert: chart yLimits equals: #( 0 20 )
]
