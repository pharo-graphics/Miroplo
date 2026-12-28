"
I test `MRDotIntervalPlot` and `MRDotIntervalSeries`: placement of the dots and intervals, spreading of the series in a category, orientation, ticks, colors, legend entries and the size checks of a new series.

- The plots are not in a figure: the patches are checked in data coordinates, not in pixels.
"
Class {
	#name : 'MRDotIntervalPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> bandsOf: aPlot [

	^ aPlot patches select: [ :each | each isKindOf: MRBandPatch ]
]

{ #category : 'helpers' }
MRDotIntervalPlotTest >> dotsOf: aPlot [

	^ aPlot patches select: [ :each | each isKindOf: MRMarkerPatch ]
]

{ #category : 'helpers' }
MRDotIntervalPlotTest >> dotsOnly [

	| plot |
	plot := MRDotIntervalPlot categories: #( 'a' 'b' ).
	plot addSeries: 'first' values: #( 1 2 ).
	^ plot
]

{ #category : 'helpers' }
MRDotIntervalPlotTest >> intervalsOf: aPlot [

	^ aPlot patches select: [ :each | each isKindOf: MRPolygonPatch ]
]

{ #category : 'helpers' }
MRDotIntervalPlotTest >> plot [

	| plot |
	plot := MRDotIntervalPlot categories: #( 'a' 'b' ).
	plot
		addSeries: 'first'
		values: #( 1 2 )
		lows: #( 0 1 )
		highs: #( 3 4 ).
	^ plot
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testAddPlotterCoversTheIntervals [

	| chart |
	chart := MRChart new.
	chart addPlotter: self plot.
	self assert: chart xLimits first <= 0.
	self assert: chart xLimits last >= 4
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testBandColorColorsTheBands [

	| plot |
	plot := self threeCategories.
	plot
		showBands;
		bandColor: Color yellow.
	self assert: (self bandsOf: plot) first background paint color equals: Color yellow
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testBandsAreDrawnBehindTheIntervalsAndDots [

	| plot |
	plot := self threeCategories.
	plot showBands.
	self assert: (plot patches first: 2) equals: (self bandsOf: plot)
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testBandsAreHiddenByDefault [

	self assertEmpty: (self bandsOf: self threeCategories)
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testBandsAreOnThePositionAxis [

	| plot |
	plot := self threeCategories.
	plot
		showBands;
		beVertical.
	self assert: (self bandsOf: plot) first axis equals: #x
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testBandsDoNotWidenTheValueAxis [

	| plain banded |
	plain := MRChart new.
	plain addPlotter: self threeCategories.
	banded := MRChart new.
	banded addPlotter: (self threeCategories
		 showBands;
		 yourself).
	self assert: banded xLimits equals: plain xLimits
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testBeVerticalPutsTheCategoriesOnTheXAxis [

	| plot |
	plot := self plot.
	plot beVertical.
	self assert: (self dotsOf: plot) second dataPoint equals: 1 @ 2.
	self assert: (plot managedTicksOn: #x) equals: {
		(0 -> 'a').
		(1 -> 'b') }
]

{ #category : 'tests - ticks' }
MRDotIntervalPlotTest >> testCategoriesAreTheTicksOfThePositionAxis [

	self assert: (self plot managedTicksOn: #y) equals: {
		(0 -> 'a').
		(1 -> 'b') }
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testColorCountIsTheNumberOfSeries [

	self assert: self threeSeries colorCount equals: 3
]

{ #category : 'tests - points' }
MRDotIntervalPlotTest >> testConfidenceIntervalByDefault [

	| series |
	series := (MRDotIntervalPlot pointsOf: #( 1 2 3 4 ) by: #( #a #a #a #a )) series first.
	self assert: series lows first closeTo: 2.5 - (1.96 * (5 / 3) sqrt / 2) precision: 0.01.
	self assert: series highs first closeTo: 2.5 + (1.96 * (5 / 3) sqrt / 2) precision: 0.01
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testDefaultBandColorIsVisibleOnWhite [
	"Regression: at 5% black the bands could not be seen on many screens."

	self assert: MRDotIntervalPlot new bandColor alpha >= 0.1
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testDotsAreAtTheirValuesOnTheirCategories [

	self assert: ((self dotsOf: self plot) collect: [ :each | each dataPoint ]) asArray equals: {
		(1 @ 0).
		(2 @ 1) }
]

{ #category : 'tests - markers' }
MRDotIntervalPlotTest >> testDotsAreCirclesOutlinedInWhiteByDefault [

	| dot |
	dot := (self dotsOf: self dotsOnly) first.
	self assert: dot marker identicalTo: MRMarker circle.
	self assert: dot border paint color equals: Color white
]

{ #category : 'tests - dots only' }
MRDotIntervalPlotTest >> testDotsOnlyAndIntervalsCanBeMixed [

	| plot |
	plot := self plot.
	plot addSeries: 'second' values: #( 5 6 ).
	self assert: (self intervalsOf: plot) size equals: 2.
	self assert: (self dotsOf: plot) size equals: 4
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testHideBandsRemovesThem [

	| plot |
	plot := self threeCategories.
	plot
		showBands;
		hideBands.
	self assertEmpty: (self bandsOf: plot)
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testHighsOfWrongSizeRaiseError [

	self
		should: [
			(MRDotIntervalPlot categories: #( 'a' 'b' ))
				addSeries: 's'
				values: #( 1 2 )
				lows: #( 0 1 )
				highs: #( 2 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 highs for 2 categories' ]
]

{ #category : 'tests - instances' }
MRDotIntervalPlotTest >> testInstanceBenchmarksHasThreeSeries [

	self assert: MRDotIntervalPlot instanceBenchmarks series size equals: 3
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testIntervalGoesFromLowToHigh [

	self assert: (self intervalsOf: self plot) first dataVertices asArray equals: {
		(0 @ 0).
		(3 @ 0) }
]

{ #category : 'tests - points' }
MRDotIntervalPlotTest >> testJoinDotsDrawsOneLinePerSeries [

	| plot |
	plot := MRDotIntervalPlot pointsOf: #( 1 3 10 20 ) by: #( #a #a #b #b ).
	self assert: plot newJoins size equals: 1.
	plot separateDots.
	self assertEmpty: plot newJoins
]

{ #category : 'tests - texts' }
MRDotIntervalPlotTest >> testLabeledBenchmarksWriteTheValuesOfOneSeries [

	self
		assert: (MRDotIntervalPlot baseLabeledBenchmarks annotations collect: [ :each | each text asString ] as: Array)
		equals: #( '-2.3' '-0.8' '+3.0' '+7.0' )
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testLegendHasOneEntryPerSeries [

	self assert: (self threeSeries legendEntries collect: [ :each | each key ]) asArray equals: #( 'x' 'y' 'z' )
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testLowsOfWrongSizeRaiseError [

	self
		should: [
			(MRDotIntervalPlot categories: #( 'a' 'b' ))
				addSeries: 's'
				values: #( 1 2 )
				lows: #( 0 )
				highs: #( 2 3 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 lows for 2 categories' ]
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testNilValueDrawsNothingForItsCategory [

	| plot |
	plot := MRDotIntervalPlot categories: #( 'a' 'b' ).
	plot
		addSeries: 'first'
		values: { nil. 2 }
		lows: { nil. 1 }
		highs: { nil. 4 }.
	self assert: (self dotsOf: plot) size equals: 1.
	self assert: (self intervalsOf: plot) size equals: 1
]

{ #category : 'tests - texts' }
MRDotIntervalPlotTest >> testNoTextsByDefault [

	self assertEmpty: self dotsOnly annotations
]

{ #category : 'tests - points' }
MRDotIntervalPlotTest >> testPointsOfHueLeavesEmptyCategoriesWithoutValue [

	| plot |
	plot := MRDotIntervalPlot pointsOf: #( 1 3 10 ) by: #( #a #a #b ) hue: #( #x #y #x ).
	self assert: plot series size equals: 2.
	self assert: plot series last values equals: #( 3 nil )
]

{ #category : 'tests - points' }
MRDotIntervalPlotTest >> testPointsOfMeanPerCategory [

	| plot |
	plot := MRDotIntervalPlot pointsOf: #( 1 3 10 20 ) by: #( #a #a #b #b ).
	self assert: plot categories equals: #( #a #b ).
	self assert: plot series first values equals: #( 2 15 ).
	self assert: plot joinsDots
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testSeriesAreSpreadOverTheWidthOfTheirCategory [

	| ys |
	ys := (self dotsOf: self threeSeries) collect: [ :each | each dataPoint y ].
	self assert: (ys first closeTo: -0.2).
	self assert: (ys second closeTo: 0).
	self assert: (ys third closeTo: 0.2)
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testSeriesColorColorsItsDotAndItsInterval [

	| plot |
	plot := self plot.
	plot series first color: Color red.
	self assert: (self dotsOf: plot) first background paint color equals: Color red.
	self assert: (self intervalsOf: plot) first border paint color equals: Color red
]

{ #category : 'tests - markers' }
MRDotIntervalPlotTest >> testSeriesMarkerEdgeColorAndWidthOutlineItsDots [

	| plot dot |
	plot := self dotsOnly.
	plot series first
		markerEdgeColor: Color red;
		markerEdgeWidth: 2.
	dot := (self dotsOf: plot) first.
	self assert: dot border paint color equals: Color red.
	self assert: dot border width equals: 2 * MRPlotter pixelsPerPoint
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testSeriesMarkerGivenAsAStringRaisesError [

	self
		should: [ self dotsOnly series first marker: 'o' ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A marker must be an MRMarker, such as MRMarker circle' ]
]

{ #category : 'tests - markers' }
MRDotIntervalPlotTest >> testSeriesMarkerShapesItsDots [

	| plot |
	plot := self dotsOnly.
	plot series first marker: MRMarker diamond.
	self assertCollection: ((self dotsOf: plot) collect: [ :each | each marker ]) hasSameElements: { MRMarker diamond }
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testSeriesTakeTheColorsOfThePalette [

	| dots |
	dots := self dotsOf: self threeSeries.
	self assert: dots first background paint color equals: (MRPalette default colorAt: 1).
	self assert: dots second background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - texts' }
MRDotIntervalPlotTest >> testSeriesTextsAreWrittenAtTheirDots [

	| plot labels |
	plot := self dotsOnly.
	plot series first texts: #( '+1' '+2' ).
	plot textPosition: #middleRight.
	labels := plot annotations.
	self assert: (labels collect: [ :each | each text asString ] as: Array) equals: #( '+1' '+2' ).
	self
		assert: (labels collect: [ :each | each dataPoint ] as: Array)
		equals: ((self dotsOf: plot) collect: [ :each | each dataPoint ] as: Array).
	self assert: labels first textPosition equals: #middleRight
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testSeriesTextsOfWrongSizeRaiseError [

	self
		should: [ self dotsOnly series first texts: #( 'x' ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 texts for 2 categories' ]
]

{ #category : 'tests - dots only' }
MRDotIntervalPlotTest >> testSeriesWithoutIntervalsDrawOnlyDots [

	| plot |
	plot := self dotsOnly.
	self assertEmpty: (self intervalsOf: plot).
	self assert: ((self dotsOf: plot) collect: [ :each | each dataPoint x ] as: Array) equals: #( 1 2 )
]

{ #category : 'tests - dots only' }
MRDotIntervalPlotTest >> testSeriesWithoutIntervalsHaveNoIntervalInTheirSwatch [

	| swatch |
	swatch := self dotsOnly legendEntries first value.
	self assert: swatch children size equals: 1
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> testShowBandsShadesEveryOtherCategoryFromTheFirst [

	| plot |
	plot := self threeCategories.
	plot showBands.
	self assert: ((self bandsOf: plot) collect: [ :each | each from -> each to ] as: Array) equals: {
		(-0.5 -> 0.5).
		(1.5 -> 2.5) }
]

{ #category : 'tests - points' }
MRDotIntervalPlotTest >> testShowStandardDeviationsRecomputesTheIntervals [

	| plot |
	plot := MRDotIntervalPlot pointsOf: #( 1 2 3 4 ) by: #( #a #a #a #a ).
	plot showStandardDeviations.
	self assert: plot series first highs first closeTo: 2.5 + (5 / 3) sqrt
]

{ #category : 'tests - texts' }
MRDotIntervalPlotTest >> testTextPositionParameterMovesTheTexts [

	| parameter plot |
	parameter := MRDotIntervalPlot parameters detect: [ :each | each name = #textPosition ].
	self assert: parameter baseExample equals: MRDotIntervalPlot class >> #baseLabeledBenchmarks.
	plot := MRDotIntervalPlot baseLabeledBenchmarks.
	parameter applyValue: #bottomCenter to: plot.
	self assertCollection: (plot annotations collect: [ :each | each textPosition ]) hasSameElements: #( #bottomCenter )
]

{ #category : 'tests - texts' }
MRDotIntervalPlotTest >> testTextsOfEmptyCategoriesAreNotWritten [

	| plot |
	plot := MRDotIntervalPlot categories: #( 'a' 'b' ).
	(plot addSeries: 'first' values: #( nil 2 )) texts: #( 'x' 'y' ).
	self assert: (plot annotations collect: [ :each | each text asString ] as: Array) equals: #( 'y' )
]

{ #category : 'tests' }
MRDotIntervalPlotTest >> testUnderscoreLabelIsHiddenFromTheLegend [

	| plot |
	plot := self threeSeries.
	plot series second label: '_y'.
	self assert: (plot legendEntries collect: [ :each | each key ]) asArray equals: #( 'x' 'z' )
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testUnknownTextPositionRaisesError [

	self
		should: [ self dotsOnly textPosition: #above ]
		raise: Error
		withExceptionDo: [ :error | self assert: (error messageText beginsWith: 'Unknown text position #above') ]
]

{ #category : 'tests - ticks' }
MRDotIntervalPlotTest >> testValueAxisHasNoManagedTicks [

	self assert: (self plot managedTicksOn: #x) isNil
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testValuesOfWrongSizeRaiseError [

	self
		should: [
			(MRDotIntervalPlot categories: #( 'a' 'b' ))
				addSeries: 's'
				values: #( 1 )
				lows: #( 0 1 )
				highs: #( 2 3 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 values for 2 categories' ]
]

{ #category : 'tests - errors' }
MRDotIntervalPlotTest >> testValuesOfWrongSizeWithoutIntervalsRaiseError [

	self
		should: [ (MRDotIntervalPlot categories: #( 'a' 'b' )) addSeries: 'first' values: #( 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: '1 values for 2 categories' ]
]

{ #category : 'tests - bands' }
MRDotIntervalPlotTest >> threeCategories [

	| plot |
	plot := MRDotIntervalPlot categories: #( 'a' 'b' 'c' ).
	plot
		addSeries: 's'
		values: #( 1 2 3 )
		lows: #( 0 1 2 )
		highs: #( 2 3 4 ).
	^ plot
]

{ #category : 'helpers' }
MRDotIntervalPlotTest >> threeSeries [

	| plot |
	plot := MRDotIntervalPlot categories: #( 'a' ).
	plot width: 0.6.
	#( 'x' 'y' 'z' ) do: [ :each |
		plot
			addSeries: each
			values: #( 1 )
			lows: #( 0 )
			highs: #( 2 ) ].
	^ plot
]
