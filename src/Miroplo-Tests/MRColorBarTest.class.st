"
I test `MRColorBar`: its ticks, its colors, its label, and its place in charts and alone.
"
Class {
	#name : 'MRColorBarTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRColorBarTest >> labelsOf: aColorBar [

	^ aColorBar ticks collect: [ :each | each label text asString ] as: Array
]

{ #category : 'tests' }
MRColorBarTest >> newBar [

	| heatmap |
	heatmap := self newHeatmap.
	^ heatmap chart addColorBarFor: heatmap
]

{ #category : 'tests' }
MRColorBarTest >> newChart [

	^ MRChart new
		  extent: 400 @ 300;
		  yourself
]

{ #category : 'tests' }
MRColorBarTest >> newHeatmap [
	"Answer a heatmap of numbers from 0 to 50, in shades of grey."

	^ (self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 0 10 ) #( 20 50 ) )))
		  colorMap: [ :fraction | Color gray: fraction ];
		  yourself
]

{ #category : 'tests' }
MRColorBarTest >> testAddColorBarForAnswersAColorBarOfTheChart [

	| heatmap bar |
	heatmap := self newHeatmap.
	bar := heatmap chart addColorBarFor: heatmap.
	self assert: bar class equals: MRColorBar.
	self assert: bar parent identicalTo: heatmap chart.
	self assert: heatmap chart colorBars asArray equals: { bar }
]

{ #category : 'tests' }
MRColorBarTest >> testAlphaOfThePlotterIsShown [

	| heatmap bar |
	heatmap := self newHeatmap.
	heatmap alpha: 0.5.
	bar := heatmap chart addColorBarFor: heatmap.
	self assert: (bar strip background paint stops first value alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests' }
MRColorBarTest >> testBarIsBesideThePlotArea [

	| bar bounds plot |
	bar := self newBar.
	bar parent asForm.
	plot := bar parent plotBounds.
	bounds := bar bounds inParent.
	self assert: bounds left > plot right.
	self assert: bounds right <= 400.
	self assert: bounds top equals: plot top.
	self assert: bounds height equals: plot height
]

{ #category : 'tests' }
MRColorBarTest >> testBarLeavesRoomInAPolarChart [

	| chart scatter bar |
	chart := MRPolarChart new
		         extent: 300 @ 300;
		         yourself.
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 0 1 ) yValues: #( 1 2 )).
	scatter colorValues: #( 1 2 ).
	bar := chart addColorBarFor: scatter.
	chart asForm.
	self assert: bar bounds inParent left > chart plotBounds right
]

{ #category : 'tests' }
MRColorBarTest >> testFixedTicksInTheLimitsAreShown [

	| bar |
	bar := self newBar.
	bar tickLocations: #( -5 0 25 60 ).
	self assert: (self labelsOf: bar) equals: #( '0' '25' )
]

{ #category : 'tests' }
MRColorBarTest >> testFollowsTheChangesOfItsPlotter [

	| heatmap bar |
	heatmap := self newHeatmap.
	bar := heatmap chart addColorBarFor: heatmap.
	heatmap vMax: 20.
	self assert: bar ticks last location equals: 20
]

{ #category : 'tests' }
MRColorBarTest >> testHexbinHasAColorBar [

	| chart hexbin |
	chart := self newChart.
	hexbin := chart addPlotter: (MRHexbinPlot xValues: #( 1 1 2 ) yValues: #( 1 1 2 )).
	hexbin gridSize: 2.
	self assert: (chart addColorBarFor: hexbin) ticks last location equals: 2
]

{ #category : 'tests' }
MRColorBarTest >> testHighestNumberIsPaintedAtTheTop [

	| bar form strip colorAt |
	bar := self newBar.
	form := bar parent asForm.
	strip := bar position + bar strip position extent: bar strip extent.
	colorAt := [ :fraction | (form colorAt: (strip center x @ (strip bottom - (strip height * fraction))) rounded) red ].
	self assert: ((colorAt value: 0.02) closeTo: 0 precision: 0.05).
	self assert: ((colorAt value: 0.5) closeTo: 0.5 precision: 0.05).
	self assert: ((colorAt value: 0.98) closeTo: 1 precision: 0.05)
]

{ #category : 'tests' }
MRColorBarTest >> testLabel [

	| bar |
	bar := self newBar.
	bar label: 'density'.
	self assert: bar label equals: 'density'
]

{ #category : 'tests' }
MRColorBarTest >> testLabelMakesTheBarWider [

	| bar width |
	bar := self newBar.
	bar parent asForm.
	width := bar measuredExtent x.
	bar label: 'density'.
	bar parent asForm.
	self assert: bar measuredExtent x > width
]

{ #category : 'tests' }
MRColorBarTest >> testLabelOfTheLowestTickIsNotCut [

	| bar form label left bottom |
	bar := self newBar.
	form := bar parent asForm.
	label := bar ticks first label.
	left := (bar position x + label position x) rounded.
	bottom := (bar position y + bar strip extent y) rounded.
	self assert: ((left to: left + label extent x rounded) anySatisfy: [ :x |
		 (bottom + 2 to: bottom + 5) anySatisfy: [ :y | (form colorAt: x @ y) luminance < 0.5 ] ])
]

{ #category : 'tests' }
MRColorBarTest >> testLogScaleHasPowersOfTen [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap vMin: 1.
	heatmap vMax: 100.
	heatmap scale: #log.
	self assert: ((heatmap chart addColorBarFor: heatmap) ticks collect: [ :each | each location ] as: Array) equals: #( 1 10 100 )
]

{ #category : 'tests' }
MRColorBarTest >> testNoColorBarByDefault [

	self assert: self newHeatmap chart colorBars isEmpty
]

{ #category : 'tests' }
MRColorBarTest >> testNoLabelByDefault [

	self assert: self newBar label equals: ''
]

{ #category : 'tests' }
MRColorBarTest >> testOneNumberHasOneTick [

	| chart heatmap |
	chart := self newChart.
	heatmap := chart addPlotter: (MRHeatmapPlot matrix: #( #( 5 5 ) )).
	self assert: (self labelsOf: (chart addColorBarFor: heatmap)) equals: #( '5' )
]

{ #category : 'tests - errors' }
MRColorBarTest >> testPlotterWithoutNumbersRaisesError [

	| chart line |
	chart := self newChart.
	line := chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 )).
	self
		should: [ chart addColorBarFor: line ]
		raise: Error
		whoseDescriptionIncludes: 'shows no numbers by colors'
		description: 'a line has no color scale'
]

{ #category : 'tests' }
MRColorBarTest >> testScatterOfNumbersHasAColorBar [

	| chart scatter |
	chart := self newChart.
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 )).
	scatter colorValues: #( 0 100 ).
	self assert: (chart addColorBarFor: scatter) ticks last location equals: 100
]

{ #category : 'tests - errors' }
MRColorBarTest >> testScatterOfOneColorRaisesError [

	| chart scatter |
	chart := self newChart.
	scatter := chart addPlotter: (MRScatterPlot xValues: #( 1 2 ) yValues: #( 1 2 )).
	self
		should: [ chart addColorBarFor: scatter ]
		raise: Error
		whoseDescriptionIncludes: 'shows no numbers by colors'
		description: 'the points have one color'
]

{ #category : 'tests' }
MRColorBarTest >> testStandsAlone [

	| bar |
	bar := MRColorBar on: self newHeatmap.
	bar asForm.
	self assert: bar extent y equals: 200.
	self assert: bar extent x > bar strip extent x
]

{ #category : 'tests' }
MRColorBarTest >> testThickness [

	| bar |
	bar := self newBar.
	bar thickness: 30.
	bar parent asForm.
	self assert: bar strip extent x equals: 30
]

{ #category : 'tests' }
MRColorBarTest >> testTickCount [

	| bar |
	bar := self newBar.
	bar tickCount: 3.
	self assert: (self labelsOf: bar) equals: #( '0' '20' '40' )
]

{ #category : 'tests' }
MRColorBarTest >> testTickFormatterGivesTheLabels [

	| bar |
	bar := self newBar.
	bar
		tickCount: 3;
		tickFormatter: [ :value | value printString , '%' ].
	self assert: (self labelsOf: bar) equals: #( '0%' '20%' '40%' )
]

{ #category : 'tests' }
MRColorBarTest >> testTickIsBesideItsColor [

	| bar tick |
	bar := self newBar.
	bar parent asForm.
	tick := bar ticks detect: [ :each | each location = 10 ].
	self assert: (tick mark bounds inParent center y closeTo: bar strip extent y * 0.8 precision: 1).
	self assert: tick mark bounds inParent left >= bar strip bounds inParent right
]

{ #category : 'tests' }
MRColorBarTest >> testTicksAreNiceNumbersInTheLimits [

	self assert: (self labelsOf: self newBar) equals: #( '0' '10' '20' '30' '40' '50' )
]

{ #category : 'tests' }
MRColorBarTest >> testTwoBarsAreSideBySide [

	| heatmap first second |
	heatmap := self newHeatmap.
	first := heatmap chart addColorBarFor: heatmap.
	second := heatmap chart addColorBarFor: heatmap.
	heatmap chart asForm.
	self assert: second bounds inParent left > first bounds inParent right.
	self assert: second bounds inParent right <= 400
]
