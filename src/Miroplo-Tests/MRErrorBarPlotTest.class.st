"
I check `MRErrorBarPlot`, as `MRLinePlot class>>xValues:yValues:` creates it and `xErr:` and `yErr:` give its errors: the bars for each way of giving errors, caps, limits and their arrows, `errorEvery:`, colors and widths, the drawing order, hiding the line and the markers, the legend swatch and handlers, and the sample instances.

## Implementation Notes

- My fixture draws three points with the y errors 1, 2 and 3. The bars are not in a figure: patches are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRErrorBarPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRErrorBarPlotTest >> barsOf: anErrorBar [

	^ anErrorBar barPatches collect: [ :each | each dataVertices asArray ]
]

{ #category : 'tests' }
MRErrorBarPlotTest >> capsOf: anErrorBar [

	^ anErrorBar capPatches collect: [ :each | each dataPoint ]
]

{ #category : 'tests' }
MRErrorBarPlotTest >> errorBar [
	"Three points (1, 10), (2, 20) and (3, 30) with the y errors 1, 2 and 3."

	^ (MRErrorBarPlot xValues: #( 1 2 3 ) yValues: #( 10 20 30 ))
		  yErrors: #( 1 2 3 );
		  yourself
]

{ #category : 'tests' }
MRErrorBarPlotTest >> errorBarWith: aBlock [

	^ self errorBar
		  in: aBlock;
		  yourself
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testAddPlotterGivesTheNextColorToAnErrorBar [

	| chart errorBar |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	errorBar := chart addPlotter: ((MRErrorBarPlot xValues: #( 1 2 ) yValues: #( 3 4 ))
		             yErrors: 0.5;
		             yourself).
	self assert: chart plotters last identicalTo: errorBar.
	self assert: errorBar barPatches first border paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testAsymmetricErrorsGiveTheLowerThenTheUpperErrors [

	self assert: (self barsOf: (self errorBarWith: [ :bars | bars yLowerErrors: 1 upperErrors: #( 4 5 6 ) ])) first equals: {
		(1 @ 9).
		(1 @ 14) }
]

{ #category : 'tests - errors' }
MRErrorBarPlotTest >> testAsymmetricErrorsOfAnotherSizeRaiseError [

	self should: [ self errorBar yLowerErrors: #( 1 1 1 ) upperErrors: #( 1 1 ) ] raise: Error
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testBarsAboveDrawsThemAfterTheLine [

	| errorBar |
	errorBar := self errorBarWith: [ :bars | bars barsAboveLine ].
	self assert: errorBar patches first identicalTo: errorBar linePatch.
	self assert: errorBar patches last identicalTo: errorBar barPatches last
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testBarsAreBelowTheLineByDefault [

	| errorBar |
	errorBar := self errorBar.
	self assert: errorBar patches first identicalTo: errorBar barPatches first.
	self assert: errorBar patches last identicalTo: errorBar linePatch
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testBarsBelowLineAfterAboveDrawsThemFirst [

	| errorBar |
	errorBar := self errorBarWith: [ :bars |
		            bars
			            barsAboveLine;
			            barsBelowLine ].
	self assert: errorBar patches first identicalTo: errorBar barPatches first
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testBothErrorsGiveTwoBarsPerPoint [

	self assert: (self errorBarWith: [ :bars | bars xErrors: 0.1 ]) barPatches size equals: 6
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testCapLineWidthSetsTheWidthOfTheCaps [

	| caps |
	caps := (self errorBarWith: [ :bars | bars capSize: 3 ]) capPatches.
	self assert: (caps first border width closeTo: MRPlotter pixelsPerPoint).
	caps := (self errorBarWith: [ :bars |
		         bars
			         capSize: 3;
			         capLineWidth: 2 ]) capPatches.
	self assert: (caps first border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testCapSizeDrawsACapAtBothEndsOfEachBar [

	| errorBar |
	errorBar := self errorBarWith: [ :bars | bars capSize: 3 ].
	self assert: (self capsOf: errorBar) asArray equals: {
		(1 @ 9).
		(2 @ 18).
		(3 @ 27).
		(1 @ 11).
		(2 @ 22).
		(3 @ 33) }.
	self assert: errorBar capPatches first area equals: 36.
	self assert: errorBar capPatches first marker vertices equals: MRMarker horizontalLine vertices
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testCaretsHaveTheirBaseOnThePoint [

	self assert: (MRErrorBarPlot caret: #up) vertices equals: {
		(-0.5 @ 0).
		(0 @ 0.75).
		(0.5 @ 0) }
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testDataLineJoinsThePoints [

	self assert: self errorBar linePatch dataVertices asArray equals: {
		(1 @ 10).
		(2 @ 20).
		(3 @ 30) }
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testErrorColorColorsTheBarsAndCaps [

	| errorBar |
	errorBar := self errorBarWith: [ :bars |
		            bars errorColor: Color black;
			            capSize: 2 ].
	self assert: errorBar barPatches first border paint color equals: Color black.
	self assert: errorBar capPatches first border paint color equals: Color black.
	self assert: errorBar linePatch border paint color equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testErrorColorIsTheLineColorByDefault [

	| errorBar |
	errorBar := self errorBarWith: [ :bars |
		            bars
			            color: Color red;
			            capSize: 2 ].
	self assert: errorBar barPatches first border paint color equals: Color red.
	self assert: errorBar capPatches first border paint color equals: Color red
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testErrorEveryDrawsEveryNthBar [

	| errorBar |
	errorBar := (MRErrorBarPlot xValues: (1 to: 5) yValues: (1 to: 5))
		            yErrors: 1;
		            errorEvery: 2;
		            yourself.
	self assert: ((self barsOf: errorBar) collect: [ :each | each first x ]) equals: #( 1 3 5 )
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testErrorEveryStartingAtShiftsTheFirstBar [

	| errorBar |
	errorBar := (MRErrorBarPlot xValues: (1 to: 7) yValues: (1 to: 7))
		            yErrors: 1;
		            errorEvery: 3 startingAt: 2;
		            yourself.
	self assert: ((self barsOf: errorBar) collect: [ :each | each first x ]) equals: #( 2 5 )
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testErrorLineWidthIsTheLineWidthByDefault [

	self assert: (self errorBar barPatches first border width closeTo: 1.5 * MRPlotter pixelsPerPoint).
	self assert:
		((self errorBarWith: [ :bars | bars lineWidth: 2 ]) barPatches first border width closeTo: 2 * MRPlotter pixelsPerPoint).
	self assert:
		((self errorBarWith: [ :bars | bars errorLineWidth: 3 ]) barPatches first border width closeTo: 3 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests - errors' }
MRErrorBarPlotTest >> testErrorsOfAnotherSizeRaiseError [

	self should: [ self errorBar yErrors: #( 1 2 ) ] raise: Error
]

{ #category : 'tests - instances' }
MRErrorBarPlotTest >> testEverySixthInstanceHasFewerBars [

	self assert: MRErrorBarPlot instanceFastDecayEverySixth barPatches size < MRErrorBarPlot instanceFastDecay barPatches size
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testHandlersAreKeptWhenTheBarsAreRebuilt [

	| errorBar clicked |
	errorBar := self errorBar.
	clicked := nil.
	errorBar whenPatch: BlClickEvent do: [ :event :patch | clicked := patch ].
	errorBar capSize: 4.
	BlEvent fireEvent: BlClickEvent new target: errorBar barPatches first.
	self assert: clicked identicalTo: errorBar barPatches first
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testHideLineAndMarkersDrawsOnlyTheBars [

	| errorBar |
	errorBar := self errorBarWith: [ :bars |
		            bars
			            hideLine;
			            hideMarkers ].
	self assert: errorBar linePatch isNil.
	self assertEmpty: errorBar markerPatches.
	self assert: errorBar patches size equals: 3
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testHideLineDrawsMarkersWithoutLine [

	| errorBar |
	errorBar := self errorBarWith: [ :bars |
		            bars
			            marker: MRMarker circle;
			            hideLine ].
	self assert: errorBar linePatch isNil.
	self assert: errorBar markerPatches size equals: 3
]

{ #category : 'tests - instances' }
MRErrorBarPlotTest >> testInstanceMeasuresHasOneBarPerMeasure [

	self assert: MRErrorBarPlot instanceMeasures barPatches size equals: 5
]

{ #category : 'tests - instances' }
MRErrorBarPlotTest >> testInstanceSameErrorsHasBarsOnBothAxes [

	self assert: MRErrorBarPlot instanceSameErrors barPatches size equals: 2 * MRErrorBarPlot decayX size
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self errorBarWith: [ :bars | bars label: 'measures' ]) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'measures' )
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testLegendSwatchIsCrossedByAVerticalBar [

	| bar |
	bar := (self errorBarWith: [ :bars | bars label: 'measures' ]) legendEntries first value children first.
	self assert: bar geometry from equals: MRLinePlot swatchExtent x / 2 @ 0.
	self assert: bar geometry to equals: MRLinePlot swatchExtent x / 2 @ MRLinePlot swatchExtent y
]

{ #category : 'tests - instances' }
MRErrorBarPlotTest >> testLimitInstancesAreLabeled [

	self
		assert: ({
			 MRErrorBarPlot instanceBothLimits.
			 MRErrorBarPlot instanceUpperLimits.
			 MRErrorBarPlot instanceUpperAndLowerLimits.
			 MRErrorBarPlot instanceAlternateLimits } collect: [ :each | each legendEntries first key ])
		equals:
		#( 'both limits (default)' 'upperLimits: true' 'upperLimits: true, lowerLimits: true' 'subsets of upperLimits and lowerLimits' )
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testLimitsCanBeGivenPerPoint [

	| errorBar |
	errorBar := self errorBarWith: [ :bars | bars upperLimits: #( true false true ) ].
	self assert: ((self barsOf: errorBar) collect: [ :each | each last y ]) equals: #( 10 22 30 ).
	self assert: (self capsOf: errorBar) asArray equals: {
		(1 @ 9).
		(3 @ 27) }
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testLimitsWithCapsAddACapAtThePoint [

	self
		assert: (self capsOf: (self errorBarWith: [ :bars |
			  bars
				  upperLimits: true;
				  capSize: 3 ])) asArray
		equals: {
			(1 @ 9).
			(2 @ 18).
			(3 @ 27).
			(1 @ 10).
			(2 @ 20).
			(3 @ 30) }
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testLowerLimitsDrawTheBarAboveWithAnUpArrow [

	| errorBar |
	errorBar := self errorBarWith: [ :bars | bars lowerLimits: true ].
	self assert: (self barsOf: errorBar) first equals: {
		(1 @ 10).
		(1 @ 11) }.
	self assert: (self capsOf: errorBar) first equals: 1 @ 11.
	self assert: errorBar capPatches first marker vertices equals: (MRErrorBarPlot caret: #up) vertices
]

{ #category : 'tests - errors' }
MRErrorBarPlotTest >> testNegativeErrorsRaiseError [

	self should: [ self errorBar xErrors: #( 1 -1 1 ) ] raise: Error
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testNoCapsByDefault [

	self assert: self errorBar capPatches isEmpty
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testNoYErrorsDrawsNoYBar [

	self assertEmpty: (self errorBarWith: [ :bars | bars noYErrors ]) barPatches
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testNumberErrorAppliesToEveryPoint [

	self
		assert: ((self barsOf: (self errorBarWith: [ :bars | bars yErrors: 5 ])) collect: [ :each | each first y ])
		equals: #( 5 15 25 )
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testSymmetricErrorsGiveABarAroundEachPoint [

	self assert: (self barsOf: self errorBar) equals: {
		{
			(1 @ 9).
			(1 @ 11) }.
		{
			(2 @ 18).
			(2 @ 22) }.
		{
			(3 @ 27).
			(3 @ 33) } }
]

{ #category : 'tests - errors' }
MRErrorBarPlotTest >> testUnknownCaretRaisesError [

	self should: [ MRErrorBarPlot caret: #diagonal ] raise: Error
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testUpperLimitsDrawTheBarBelowWithADownArrow [

	| errorBar |
	errorBar := self errorBarWith: [ :bars | bars upperLimits: true ].
	self assert: (self barsOf: errorBar) first equals: {
		(1 @ 9).
		(1 @ 10) }.
	self assert: (self capsOf: errorBar) asArray equals: {
		(1 @ 9).
		(2 @ 18).
		(3 @ 27) }.
	self assert: errorBar capPatches first marker vertices equals: (MRErrorBarPlot caret: #down) vertices
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testXCapsAreVertical [

	self
		assert: (self errorBarWith: [ :bars |
			 bars
				 noYErrors;
				 xErrors: 1;
				 capSize: 3 ]) capPatches first marker vertices
		equals: MRMarker verticalLine vertices
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testXErrorsAloneGivesOneBarPerPoint [

	| errorBar |
	errorBar := MRChart new addPlotter: ((MRErrorBarPlot xValues: #( 1 2 ) yValues: #( 3 4 ))
		             xErrors: 0.1;
		             yourself).
	self assert: errorBar barPatches size equals: 2.
	self assert: (self barsOf: errorBar) first first y equals: 3
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testXErrorsGiveHorizontalBars [

	self
		assert: (self barsOf: (self errorBarWith: [ :bars |
			  bars
				  noYErrors;
				  xErrors: 1 / 2 ])) first
		equals: {
			(1 / 2 @ 10).
			(3 / 2 @ 10) }
]

{ #category : 'tests' }
MRErrorBarPlotTest >> testXLimitsDrawSidewaysArrows [

	| errorBar |
	errorBar := self errorBarWith: [ :bars |
		            bars
			            noYErrors;
			            xErrors: 1;
			            xLowerLimits: true ].
	self assert: (self barsOf: errorBar) first equals: {
		(1 @ 10).
		(2 @ 10) }.
	self assert: errorBar capPatches first marker vertices equals: (MRErrorBarPlot caret: #right) vertices
]
