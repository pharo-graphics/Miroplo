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

{ #category : 'tests' }
MRDotIntervalPlotTest >> testDotsAreAtTheirValuesOnTheirCategories [

	self assert: ((self dotsOf: self plot) collect: [ :each | each dataPoint ]) asArray equals: {
		(1 @ 0).
		(2 @ 1) }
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

{ #category : 'tests' }
MRDotIntervalPlotTest >> testSeriesTakeTheColorsOfThePalette [

	| dots |
	dots := self dotsOf: self threeSeries.
	self assert: dots first background paint color equals: (MRPalette default colorAt: 1).
	self assert: dots second background paint color equals: (MRPalette default colorAt: 2)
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

{ #category : 'tests' }
MRDotIntervalPlotTest >> testUnderscoreLabelIsHiddenFromTheLegend [

	| plot |
	plot := self threeSeries.
	plot series second label: '_y'.
	self assert: (plot legendEntries collect: [ :each | each key ]) asArray equals: #( 'x' 'z' )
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
