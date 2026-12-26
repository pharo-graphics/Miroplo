"
I test the histograms of `MRHistogramPlotPlotlyExamples`: each test checks what makes its Plotly section, on the plot the example draws.
"
Class {
	#name : 'MRHistogramPlotPlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> chartOf: aFigure [

	^ aFigure chartAtRow: 1 column: 1
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> histogramOf: aFigure [

	^ (self chartOf: aFigure) plotters first
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testAspectUsesALogScaleAndIndianRed [

	| figure histogram |
	figure := MRHistogramPlotPlotlyExamples exampleAspect.
	histogram := self histogramOf: figure.
	self assert: histogram log.
	self assert: histogram alpha equals: 0.8.
	self assert: histogram faceColor equals: (Color
		 r: 205
		 g: 92
		 b: 92
		 range: 255).
	self assert: (self chartOf: figure) title equals: 'Histogram of bills'
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testBasicCountsFiveHundredValues [

	self assert: (self histogramOf: MRHistogramPlotPlotlyExamples exampleBasic) counts sum equals: 500
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testBySexStacksTheBillsOfWomenAndMen [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleBySex.
	self assert: histogram isStacked.
	self assert: (histogram datasets collect: [ :each | each size ]) equals: #( 87 157 )
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testCountsDrawsTheBinsAsBars [

	| bars |
	bars := self histogramOf: MRHistogramPlotPlotlyExamples exampleCounts.
	self assert: (bars isKindOf: MRBarPlot).
	self assert: (bars patches collect: [ :each | each dataBounds height ]) sum equals: 244
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testCumulativeEndsWithAllTheValues [

	self assert: (self histogramOf: MRHistogramPlotPlotlyExamples exampleCumulative) counts last equals: 500
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testHorizontalLaysTheBarsDown [

	self assert: (self histogramOf: MRHistogramPlotPlotlyExamples exampleHorizontal) isHorizontal
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testNormalizationHasAnAreaOfOne [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleNormalization.
	self assert: (histogram counts with: histogram binWidths collect: [ :count :width | count * width ]) sum closeTo: 1
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testNumberOfBinsCutsTheBillsInTwenty [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleNumberOfBins.
	self assert: histogram counts size equals: 20.
	self assert: histogram counts sum equals: 244
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testOverlaidPutsTheTwoTracesOverEachOther [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleOverlaid.
	self assert: histogram arrangement equals: #overlaid.
	self assert: histogram alpha equals: 0.75
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testProbabilityBinsSumToOne [

	self assert: (self histogramOf: MRHistogramPlotPlotlyExamples exampleProbability) counts sum closeTo: 1
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testSharedBinsGivesBothTracesTheSameIntegerBins [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleSharedBins.
	self assert: histogram binEdges size equals: 8.
	self assert: (histogram counts collect: [ :each | each sum ]) equals: #( 100 20 )
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testSharedBinsNamesItsTracesInTheLegend [

	self
		assert: (MRHistogramPlotPlotlyExamples basePlotlySharedBins legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'trace 0' 'trace 1' )
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testStackedStacksTwoTracesOfTwoThousand [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleStacked.
	self assert: histogram isStacked.
	self assert: histogram counts last sum equals: 4000
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testStyledLeavesGapsBetweenAndWithinBins [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleStyled.
	self assert: histogram width equals: 0.8.
	self assert: histogram barGap equals: 0.1.
	self assert: histogram binEdges first equals: -4.
	self assert: histogram binEdges last equals: 4
]

{ #category : 'tests' }
MRHistogramPlotPlotlyExamplesTest >> testStyledShowsPercents [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotPlotlyExamples exampleStyled.
	self assert: histogram normalization equals: #percents.
	self assert: histogram counts first sum closeTo: 100
]
