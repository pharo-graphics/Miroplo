"
I test `MRRugPlot` and `MRRugPatch`: one tick per value, its place and length in the plot area whatever the other axis, the autoscaling of the value axis only, and the colors.
"
Class {
	#name : 'MRRugPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'helpers' }
MRRugPlotTest >> drawnChartOf: someRugPlots [

	| chart |
	chart := MRChart new.
	chart extent: 400 @ 300.
	chart addPlotter: (MRLinePlot xValues: #( 0 10 ) yValues: #( 0 100 )).
	someRugPlots do: [ :each | chart addPlotter: each ].
	chart asForm.
	^ chart
]

{ #category : 'tests' }
MRRugPlotTest >> testAlphaMakesTheTicksTransparent [

	| rug |
	rug := (MRRugPlot values: #( 1 ))
		       color: Color red;
		       alpha: 0.5;
		       yourself.
	self assert: rug patches first background paint color alpha closeTo: 0.5 precision: 0.01
]

{ #category : 'tests' }
MRRugPlotTest >> testColorPerDataset [

	| rug |
	rug := (MRRugPlot values: #( #( 1 ) #( 2 ) ))
		       color: {
			       Color red.
			       Color blue };
		       yourself.
	self assert: (rug patches collect: [ :each | each background paint color ] as: Array) equals: {
		Color red.
		Color blue }
]

{ #category : 'tests' }
MRRugPlotTest >> testHeightIsAFractionOfThePlotArea [

	| rug chart |
	rug := (MRRugPlot values: #( 5 ))
		       height: 0.1;
		       yourself.
	chart := self drawnChartOf: { rug }.
	self assert: rug patches first pixelBounds height closeTo: chart plotArea height * 0.1
]

{ #category : 'tests' }
MRRugPlotTest >> testHorizontalScalesTheYAxis [

	| rug |
	rug := (MRRugPlot values: #( 3 ))
		       beHorizontal;
		       yourself.
	self assert: (rug patches first dataValuesOn: #y) equals: #( 3 ).
	self assertEmpty: (rug patches first dataValuesOn: #x)
]

{ #category : 'tests' }
MRRugPlotTest >> testHorizontalTicksLieOnTheLeftSide [

	| rug chart tick |
	rug := (MRRugPlot values: #( 50 ))
		       beHorizontal;
		       yourself.
	chart := self drawnChartOf: { rug }.
	tick := rug patches first.
	self assert: tick pixelBounds left equals: 0.
	self assert: tick pixelBounds width closeTo: chart plotArea width * 0.025.
	self assert: tick pixelBounds center y closeTo: chart plotArea height / 2 precision: 1
]

{ #category : 'tests' }
MRRugPlotTest >> testLineWidthIsTheThicknessOfTheTicks [

	| rug |
	rug := (MRRugPlot values: #( 5 ))
		       lineWidth: 2;
		       yourself.
	self drawnChartOf: { rug }.
	self assert: rug patches first pixelBounds width closeTo: 2 * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRRugPlotTest >> testOneTickPerValue [

	self assert: (MRRugPlot values: #( #( 1 2 3 ) #( 4 ) )) patches size equals: 4
]

{ #category : 'tests' }
MRRugPlotTest >> testOnlyTheValueAxisIsScaled [

	| rug |
	rug := MRRugPlot values: #( 3 7 ).
	self assert: (rug patches flatCollect: [ :each | each dataValuesOn: #x ] as: Array) equals: #( 3 7 ).
	self assertEmpty: (rug patches flatCollect: [ :each | each dataValuesOn: #y ])
]

{ #category : 'tests' }
MRRugPlotTest >> testTicksStandOnTheBottomOfThePlotArea [

	| rug chart tick |
	rug := MRRugPlot values: #( 5 ).
	chart := self drawnChartOf: { rug }.
	tick := rug patches first.
	self assert: tick pixelBounds bottom closeTo: chart plotArea height.
	self assert: tick pixelBounds height closeTo: chart plotArea height * 0.025.
	self assert: tick pixelBounds center x closeTo: chart plotArea width / 2 precision: 1
]
