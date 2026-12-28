"
I test `MREcdfPlot` and `MREcdfStatistic`: the step curves (ties, statistics, complementary, orientation), the colors and the legend.
"
Class {
	#name : 'MREcdfPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - curves' }
MREcdfPlotTest >> testAsProportionsComesBackFromCounts [

	| plot |
	plot := MREcdfPlot values: #( 1 2 ).
	plot
		asCounts;
		asProportions.
	self assert: plot curves first last equals: 2 @ 1
]

{ #category : 'tests - style' }
MREcdfPlotTest >> testChartGivesThePaletteColors [

	| chart plot |
	chart := MRChart new.
	plot := chart addPlotter: (MREcdfPlot values: #( #( 1 ) #( 2 ) )).
	self assert: (plot patches collect: [ :each | each border paint color ] as: Array) equals: {
		(chart palette colorAt: 1).
		(chart palette colorAt: 2) }
]

{ #category : 'tests - style' }
MREcdfPlotTest >> testColorPerDataset [

	| plot |
	plot := (MREcdfPlot values: #( #( 1 ) #( 2 ) ))
		        color: {
			        Color red.
			        Color blue };
		        yourself.
	self assert: (plot patches collect: [ :each | each border paint color ] as: Array) equals: {
		Color red.
		Color blue }
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testComplementaryFallsFromOneToZero [

	| curve |
	curve := ((MREcdfPlot values: #( 1 2 ))
		          complementary;
		          yourself) curves first.
	self assert: curve first equals: 1 @ 1.
	self assert: curve last equals: 2 @ 0
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testCountsEndAtTheNumberOfValues [

	self
		assert: ((MREcdfPlot values: #( 1 2 3 4 ))
			 asCounts;
			 yourself) curves first last
		equals: 4 @ 4
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testCumulativeComesBackFromComplementary [

	| plot |
	plot := MREcdfPlot values: #( 1 2 ).
	plot
		complementary;
		cumulative.
	self assert: plot curves first first equals: 1 @ 0
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testCurveStepsAtEachValue [

	self assert: (MREcdfPlot values: #( 1 2 3 )) curves first equals: {
		(1 @ 0).
		(1 @ (1 / 3)).
		(2 @ (1 / 3)).
		(2 @ (2 / 3)).
		(3 @ (2 / 3)).
		(3 @ 1) }
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testEqualValuesMakeOneHigherStep [

	self assert: (MREcdfPlot values: #( 2 1 2 )) curves first equals: {
		(1 @ 0).
		(1 @ (1 / 3)).
		(2 @ (1 / 3)).
		(2 @ 1) }
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testHeightsAxisSticksToZero [

	self assert: ((MREcdfPlot values: #( 1 2 )) stickyValuesOn: #y) equals: #( 0 ).
	self assert: ((MREcdfPlot values: #( 1 2 )) stickyValuesOn: #x) equals: #(  )
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testHorizontalSwapsTheAxes [

	| plot |
	plot := (MREcdfPlot values: #( 1 2 ))
		        beHorizontal;
		        yourself.
	self assert: plot patches first dataVertices last equals: 1 @ 2
]

{ #category : 'tests - style' }
MREcdfPlotTest >> testLegendHasAnEntryPerLabel [

	self
		assert: (((MREcdfPlot values: #( #( 1 ) #( 2 ) ))
			  label: #( 'a' 'b' );
			  yourself) legendEntries collect: [ :each | each key ])
		equals: #( 'a' 'b' )
]

{ #category : 'tests - style' }
MREcdfPlotTest >> testLineStyleDashed [

	self
		assert: ((MREcdfPlot values: #( 1 2 ))
			 lineStyleDashed;
			 yourself) lineStyle
		equals: #dashed
]

{ #category : 'tests - style' }
MREcdfPlotTest >> testLineWidth [

	self
		assert: ((MREcdfPlot values: #( 1 2 ))
			 lineWidth: 3;
			 yourself) patches first border width
		equals: 3 * MRPlotter pixelsPerPoint
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testNoValuesNoCurve [

	self assertEmpty: (MREcdfPlot values: #(  )) curves first
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testOneCurvePerDataset [

	| plot |
	plot := MREcdfPlot values: #( #( 1 2 ) #( 3 4 5 ) ).
	self assert: plot curves size equals: 2.
	self assert: plot patches size equals: 2
]

{ #category : 'tests - curves' }
MREcdfPlotTest >> testPercentsEndAtAHundred [

	self
		assert: ((MREcdfPlot values: #( 1 2 3 4 ))
			 asPercents;
			 yourself) curves first last
		equals: 4 @ 100
]

{ #category : 'tests - statistic' }
MREcdfPlotTest >> testStatisticNames [

	self
		assert: ({
			 MREcdfStatistic proportion.
			 MREcdfStatistic count.
			 MREcdfStatistic percent } collect: [ :each | each name ])
		equals: #( 'Proportion' 'Count' 'Percent' )
]
