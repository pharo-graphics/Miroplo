"
I test the histograms of `MRHistogramPlotlyExamples`: each test checks what makes its Plotly section, on the plot the example draws.
"
Class {
	#name : 'MRHistogramPlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> chartOf: aFigure [

	^ aFigure chartAtRow: 1 column: 1
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> histogramOf: aFigure [

	^ (self chartOf: aFigure) plotters first
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testAspectUsesALogScaleAndIndianRed [

	| figure histogram |
	figure := MRHistogramPlotlyExamples exampleAspect.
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
MRHistogramPlotlyExamplesTest >> testBasicCountsFiveHundredValues [

	self assert: (self histogramOf: MRHistogramPlotlyExamples exampleBasic) counts sum equals: 500
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testBySexStacksTheBillsOfWomenAndMen [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleBySex.
	self assert: histogram isStacked.
	self assert: (histogram datasets collect: [ :each | each size ]) equals: #( 87 157 )
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testCountsDrawsTheBinsAsBars [

	| bars |
	bars := self histogramOf: MRHistogramPlotlyExamples exampleCounts.
	self assert: (bars isKindOf: MRBarPlot).
	self assert: (bars patches collect: [ :each | each dataBounds height ]) sum equals: 244
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testCumulativeEndsWithAllTheValues [

	self assert: (self histogramOf: MRHistogramPlotlyExamples exampleCumulative) counts last equals: 500
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testHorizontalLaysTheBarsDown [

	self assert: (self histogramOf: MRHistogramPlotlyExamples exampleHorizontal) isHorizontal
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testNormalizationHasAnAreaOfOne [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleNormalization.
	self assert: (histogram counts with: histogram binWidths collect: [ :count :width | count * width ]) sum closeTo: 1
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testNumberOfBinsCutsTheBillsInTwenty [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleNumberOfBins.
	self assert: histogram counts size equals: 20.
	self assert: histogram counts sum equals: 244
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testOverlaidPutsTheTwoTracesOverEachOther [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleOverlaid.
	self assert: histogram arrangement equals: #overlaid.
	self assert: histogram alpha equals: 0.75
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testProbabilityBinsSumToOne [

	self assert: (self histogramOf: MRHistogramPlotlyExamples exampleProbability) counts sum closeTo: 1
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testSharedBinsGivesBothTracesTheSameIntegerBins [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleSharedBins.
	self assert: histogram binEdges size equals: 8.
	self assert: (histogram counts collect: [ :each | each sum ]) equals: #( 100 20 )
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testSharedBinsNamesItsTracesInTheLegend [

	self
		assert: (MRHistogramPlotlyExamples basePlotlySharedBins legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'trace 0' 'trace 1' )
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testStackedStacksTwoTracesOfTwoThousand [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleStacked.
	self assert: histogram isStacked.
	self assert: histogram counts last sum equals: 4000
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testStyledLeavesGapsBetweenAndWithinBins [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleStyled.
	self assert: histogram width equals: 0.8.
	self assert: histogram barGap equals: 0.1.
	self assert: histogram binEdges first equals: -4.
	self assert: histogram binEdges last equals: 4
]

{ #category : 'tests' }
MRHistogramPlotlyExamplesTest >> testStyledShowsPercents [

	| histogram |
	histogram := self histogramOf: MRHistogramPlotlyExamples exampleStyled.
	self assert: histogram normalization equals: #percents.
	self assert: histogram counts first sum closeTo: 100
]
