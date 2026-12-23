"
I test that the examples of `MRBarPlotPlotlyExamples` draw what the Plotly sections show, as far as Miroplo can: bars, widths, gaps, colors.
"
Class {
	#name : 'MRBarPlotPlotlyExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests-Bar',
	#package : 'Miroplo-Tests',
	#tag : 'Bar'
}

{ #category : 'helpers' }
MRBarPlotPlotlyExamplesTest >> barsOf: aFigure [
	"Answer the bars of the chart of aFigure, series after series."

	^ (self chartOf: aFigure) plotters flatCollect: [ :each | each patches ]
]

{ #category : 'helpers' }
MRBarPlotPlotlyExamplesTest >> barsOf: aFigure series: anIndex [

	^ (self barsOf: aFigure) select: [ :each | each dataset = anIndex ]
]

{ #category : 'helpers' }
MRBarPlotPlotlyExamplesTest >> chartOf: aFigure [

	^ aFigure chartAtRow: 1 column: 1
]

{ #category : 'helpers' }
MRBarPlotPlotlyExamplesTest >> colorOf: aBar [

	^ aBar background paint color
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testBasicHasOneBarPerAnimal [

	| bars |
	bars := self barsOf: MRBarPlotPlotlyExamples exampleBasic.
	self assert: (bars collect: [ :each | each amount ] as: Array) equals: #( 20 14 23 )
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testColoredAndStyledLeavesGapsBetweenAndWithinGroups [

	| figure first second |
	figure := MRBarPlotPlotlyExamples exampleColoredAndStyled.
	first := (self barsOf: figure series: 1) first dataBounds.
	second := (self barsOf: figure series: 2) first dataBounds.
	self assert: (self barsOf: figure) size equals: 36.
	self assert: second left - first right > 0
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testColoredAndStyledShowsItsLegendInTheUpperLeftCorner [

	self assert: (self chartOf: MRBarPlotPlotlyExamples exampleColoredAndStyled) legendLocation equals: #upperLeft
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testColoredAndStyledTitlesItsYAxis [

	self assert: (self chartOf: MRBarPlotPlotlyExamples exampleColoredAndStyled) yLabel equals: 'USD (millions)'
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testColoredAndStyledWritesItsTickLabelsInGray [

	| chart |
	chart := self chartOf: MRBarPlotPlotlyExamples exampleColoredAndStyled.
	self assert: chart tickLabelFontSize equals: 14.
	self assert: chart tickLabelColor equals: (Color
		 r: 107
		 g: 107
		 b: 107
		 range: 255)
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testDirectLabelsOutlinesTheBars [

	| bar |
	bar := (self barsOf: MRBarPlotPlotlyExamples exampleDirectLabels) first.
	self assert: (bar border paint color alpha: 1) equals: (Color
		 r: 8
		 g: 48
		 b: 107
		 range: 255)
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testGroupedDirectLabelsGivesEachTraceItsOpacity [

	| bars |
	bars := MRBarPlotPlotlyExamples basePlotlyGroupedDirectLabels.
	self assert: (bars series collect: [ :each | each alpha ] as: Array) equals: #( 0.5 0.5 )
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testGroupedDirectLabelsHasTwoTranslucentSeries [

	| figure |
	figure := MRBarPlotPlotlyExamples exampleGroupedDirectLabels.
	self assert: ((self colorOf: (self barsOf: figure series: 1) first) alpha closeTo: 0.5 precision: 0.01).
	self assert: ((self colorOf: (self barsOf: figure series: 2) first) alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testGroupedPutsTheTwoZoosSideBySide [

	| figure |
	figure := MRBarPlotPlotlyExamples exampleGrouped.
	self assert: (self barsOf: figure series: 1) first dataBounds right equals: (self barsOf: figure series: 2) first dataBounds left
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testHoverTextLeavesAGapOfAFiftiethBetweenBars [

	| bars |
	bars := self barsOf: MRBarPlotPlotlyExamples exampleHoverText.
	self assert: (bars first dataBounds width closeTo: 0.95).
	self assert: (bars allSatisfy: [ :each |
		 (self colorOf: each) = (Color
			  r: 142
			  g: 124
			  b: 195
			  range: 255) ])
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testHoverTextTurnsItsNames [

	self assert: (self chartOf: MRBarPlotPlotlyExamples exampleHoverText) xTickLabelAngle equals: 45
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testIndividualColorsHighlightsTheSecondBar [

	| bars |
	bars := self barsOf: MRBarPlotPlotlyExamples exampleIndividualColors.
	self assert: (bars collect: [ :each | self colorOf: each ] as: Set) size equals: 2.
	self deny: (self colorOf: bars second) equals: (self colorOf: bars first)
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testIndividualWidthsGivesEachBarItsWidth [

	| bars |
	bars := self barsOf: MRBarPlotPlotlyExamples exampleIndividualWidths.
	bars with: #( 0.8 0.8 0.8 3.5 4 ) do: [ :bar :width | self assert: (bar dataBounds width closeTo: width) ].
	self assert: bars last dataBounds center x equals: 10
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testRelativePutsNegativeValuesBelowZero [

	| figure trace2 |
	figure := MRBarPlotPlotlyExamples exampleRelative.
	trace2 := (self barsOf: figure series: 2) second dataBounds.
	self assert: trace2 top equals: -8.
	self assert: trace2 bottom equals: 0
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testRelativeShowsTheZeroLine [

	| chart |
	chart := self chartOf: MRBarPlotPlotlyExamples exampleRelative.
	self assert: chart plotArea zeroLines size equals: 1
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testRelativeStacksTheFourTraces [

	self assert: (self barsOf: MRBarPlotPlotlyExamples exampleRelative) size equals: 16
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testRelativeTitlesItsAxes [

	| chart |
	chart := self chartOf: MRBarPlotPlotlyExamples exampleRelative.
	self assert: chart xLabel equals: 'X axis'.
	self assert: chart yLabel equals: 'Y axis'
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testRotatedLabelsHasAGroupPerMonth [

	self assert: (self barsOf: MRBarPlotPlotlyExamples exampleRotatedLabels) size equals: 24
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testRotatedLabelsTurnsItsMonths [

	self assert: (self chartOf: MRBarPlotPlotlyExamples exampleRotatedLabels) xTickLabelAngle equals: 45
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testStackedPutsTheLAZooOnTheSFZoo [

	| figure |
	figure := MRBarPlotPlotlyExamples exampleStacked.
	self assert: (self barsOf: figure series: 2) first dataBounds equals: (-0.4 @ 20 corner: 0.4 @ 32)
]

{ #category : 'tests' }
MRBarPlotPlotlyExamplesTest >> testWaterfallHidesItsBaseSeries [

	| figure |
	figure := MRBarPlotPlotlyExamples exampleWaterfall.
	self assert: ((self barsOf: figure series: 1) allSatisfy: [ :each | (self colorOf: each) isTransparent ]).
	self assert: (self barsOf: figure series: 3) fourth dataBounds bottom equals: 690
]
