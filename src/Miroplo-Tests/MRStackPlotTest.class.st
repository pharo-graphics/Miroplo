"
I check `MRStackPlot`, as `MRStackPlot class>>xValues:layers:` creates it: the stacks and the vertices of each layer, the four baselines, the colors of the cycle and given colors, outlines, transparency, legend entries and handlers, and the sample instances.

## Implementation Notes

- My fixture stacks 1, 2, 3 and 2, 2, 2 over x = 1, 2, 3. Its baselines were computed by hand with fractions, so the expected values are exact.
- The stack is not in a figure: the polygons are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRStackPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRStackPlotTest >> stack [
	"Two layers over x = 1, 2, 3: 1, 2, 3 and then 2, 2, 2."

	^ MRStackPlot new
		  xValues: #( 1 2 3 ) layers: #( #( 1 2 3 ) #( 2 2 2 ) );
		  yourself
]

{ #category : 'tests' }
MRStackPlotTest >> stackWithBaseline: aSelector [

	^ self stack
		  perform: aSelector;
		  yourself
]

{ #category : 'tests' }
MRStackPlotTest >> testAddPlotterAddsTheStack [

	| chart stack |
	chart := MRChart new.
	stack := chart addPlotter: (MRStackPlot xValues: #( 1 2 3 ) layers: #( #( 1 2 3 ) #( 2 2 2 ) )).
	self assert: chart plotters last identicalTo: stack.
	self assert: stack stacks equals: #( #( 1 2 3 ) #( 3 4 5 ) )
]

{ #category : 'tests' }
MRStackPlotTest >> testAlphaMakesTheLayersTransparent [

	self assert: ((self stack
		  alpha: 0.3;
		  yourself) patches second background paint color alpha closeTo: 0.3 precision: 0.01)
]

{ #category : 'tests - instances' }
MRStackPlotTest >> testBaselineInstancesShareTheirLayers [

	self assert: MRStackPlot instanceZeroBaseline stacks first equals: MRStackPlot streamLayers first
]

{ #category : 'tests' }
MRStackPlotTest >> testBaselineShiftsTheStacks [

	self assert: (self stackWithBaseline: #wiggled) stacks first equals: {
		(-1 / 4).
		0.
		(1 / 4) }
]

{ #category : 'tests' }
MRStackPlotTest >> testBeHorizontalPutsTheXValuesOnY [

	| stack |
	stack := (MRStackPlot xValues: #( 1 2 ) layers: #( #( 3 4 ) ))
		         beHorizontal;
		         yourself.
	self assert: (stack patches first dataVertices first: 4) equals: {
		(0 @ 1).
		(3 @ 1).
		(4 @ 2).
		(0 @ 2) }
]

{ #category : 'tests' }
MRStackPlotTest >> testColorsAreRepeatedWhenTooFew [

	self
		assert: ((self stack colors: { Color red };
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			Color red.
			Color red }
]

{ #category : 'tests' }
MRStackPlotTest >> testColorsGiveOneColorPerLayer [

	self
		assert: ((self stack colors: {
	Color red.
	Color black };
			  yourself) patches collect: [ :each | each background paint color ] as: Array)
		equals: {
			Color red.
			Color black }
]

{ #category : 'tests' }
MRStackPlotTest >> testDisplayedAsOutlinesOutlinesEachLayerInItsColor [

	| chart stack polygon |
	chart := MRChart new.
	stack := chart addPlotter: ((MRStackPlot xValues: #( 1 2 ) layers: #( #( 1 2 ) #( 2 1 ) ))
		          displayedAsOutlines;
		          lineStyleDashed;
		          yourself).
	polygon := stack patches second.
	self assert: polygon background paint color isTransparent.
	self assert: polygon border paint color equals: (MRPalette default colorAt: 2).
	self deny: polygon border style dashArray isEmpty
]

{ #category : 'tests' }
MRStackPlotTest >> testEachBaselineMessageChoosesItsBaseline [

	{
		(#stackedOnZero -> MRZeroBaseline).
		(#centered -> MRCenteredBaseline).
		(#wiggled -> MRWiggleBaseline).
		(#weightedWiggled -> MRWeightedWiggleBaseline) } do: [ :each |
			| stack |
			stack := self stack
				         perform: each key;
				         yourself.
			self assert: (stack instVarNamed: #baseline) class equals: each value ]
]

{ #category : 'tests' }
MRStackPlotTest >> testEachLayerGoesFromThePreviousStackToItsTop [

	self assert: self stack patches second dataVertices asArray equals: {
		(1 @ 1).
		(1 @ 3).
		(2 @ 4).
		(3 @ 5).
		(3 @ 3).
		(3 @ 3).
		(2 @ 2).
		(1 @ 1) }
]

{ #category : 'tests' }
MRStackPlotTest >> testEachLayerTakesTheNextColorOfTheCycle [

	| chart stack |
	chart := MRChart new.
	stack := chart addPlotter: (MRStackPlot xValues: #( 1 2 3 ) layers: #( #( 1 2 3 ) #( 2 2 2 ) )).
	self assert: (stack patches collect: [ :each | each background paint color ] as: Array) equals: (MRPalette default colors first: 2).
	self assert: (chart addPlotter: (MRLinePlot xValues: #( 1 2 ) yValues: #( 1 2 ))) linePatch border paint color equals: (MRPalette default colorAt: 3)
]

{ #category : 'tests' }
MRStackPlotTest >> testEdgeColorOutlinesTheLayers [

	| polygon |
	polygon := (self stack edgeColor: Color black;
		            lineWidth: 2;
		            yourself) patches second.
	self assert: polygon border paint color equals: Color black.
	self assert: (polygon border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRStackPlotTest >> testFirstLayerGoesFromTheBaselineToTheFirstCurve [

	self assert: self stack patches first dataVertices asArray equals: {
		(1 @ 0).
		(1 @ 1).
		(2 @ 2).
		(3 @ 3).
		(3 @ 0).
		(3 @ 0).
		(2 @ 0).
		(1 @ 0) }
]

{ #category : 'tests' }
MRStackPlotTest >> testHandlersAreKeptWhenTheStackIsRebuilt [

	| stack clicked |
	stack := self stack.
	clicked := nil.
	stack whenPatch: BlClickEvent do: [ :event :polygon | clicked := polygon ].
	stack centered.
	BlEvent fireEvent: BlClickEvent new target: stack patches second.
	self assert: clicked identicalTo: stack patches second
]

{ #category : 'tests - instances' }
MRStackPlotTest >> testInstanceWorldPopulationHasOneLayerPerContinent [

	self assert: MRStackPlot instanceWorldPopulation stacks size equals: 5
]

{ #category : 'tests' }
MRStackPlotTest >> testLabelsGiveOneLegendEntryPerLabeledLayer [

	self
		assert: ((self stack
			  label: #( 'below' nil );
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'below' )
]

{ #category : 'tests - errors' }
MRStackPlotTest >> testLayerOfAnotherSizeRaisesError [

	self should: [ MRStackPlot new xValues: #( 1 2 3 ) layers: #( #( 1 2 3 ) #( 1 2 ) ) ] raise: Error
]

{ #category : 'tests' }
MRStackPlotTest >> testLayersHaveNoOutlineByDefault [

	self assert: (self stack patches allSatisfy: [ :each | each border width isZero ])
]

{ #category : 'tests' }
MRStackPlotTest >> testNoLabelGivesNoLegendEntry [

	self assert: self stack legendEntries isEmpty
]

{ #category : 'tests' }
MRStackPlotTest >> testNormalizedAsPercentsStacksEachXUpTo100 [

	| stack |
	stack := (MRStackPlot xValues: #( 1 2 3 ) layers: #( #( 1 2 0 ) #( 3 2 0 ) ))
		         normalizedAsPercents;
		         yourself.
	stack patches.
	self assert: stack isNormalized.
	self assert: stack stacks first equals: #( 25 50 0 ).
	self assert: stack stacks last equals: #( 100 100 0 )
]

{ #category : 'tests' }
MRStackPlotTest >> testOneCollectionOfNumbersIsOneLayer [

	self
		assert: (MRStackPlot new
			 xValues: #( 1 2 ) layers: #( 3 4 );
			 yourself) stacks
		equals: #( #( 3 4 ) )
]

{ #category : 'tests' }
MRStackPlotTest >> testOnePolygonPerLayer [

	| stack |
	stack := self stack.
	self assert: stack patches size equals: 2.
	self assert: (stack patches allSatisfy: [ :each | each isClosed ]).
	self assert: (stack patches collect: [ :each | each dataset ] as: Array) equals: #( 1 2 )
]

{ #category : 'tests' }
MRStackPlotTest >> testStacksAreRunningSums [

	self assert: self stack stacks equals: #( #( 1 2 3 ) #( 3 4 5 ) )
]

{ #category : 'tests' }
MRStackPlotTest >> testSymBaselineCentersTheStackOnZero [

	| stack |
	stack := self stackWithBaseline: #centered.
	self assert: stack baselineValues equals: {
		(-3 / 2).
		-2.
		(-5 / 2) }.
	self assert: stack stacks last equals: {
		(3 / 2).
		2.
		(5 / 2) }
]

{ #category : 'tests' }
MRStackPlotTest >> testWeightedWiggleBaselineFollowsTheGrowthOfTheLayers [

	self assert: (self stackWithBaseline: #weightedWiggled) baselineValues equals: {
		(-3 / 2).
		(-7 / 4).
		(-41 / 20) }
]

{ #category : 'tests' }
MRStackPlotTest >> testWiggleBaselineWeighsTheLowerLayersMore [

	self assert: (self stackWithBaseline: #wiggled) baselineValues equals: {
		(-5 / 4).
		-2.
		(-11 / 4) }
]

{ #category : 'tests - data' }
MRStackPlotTest >> testXValuesLayersStacksTheLayers [

	| stack |
	stack := MRStackPlot xValues: #( 1 2 ) layers: #( #( 1 1 ) #( 2 2 ) ).
	self assert: stack patches size equals: 2
]

{ #category : 'tests - instances' }
MRStackPlotTest >> testXYsCreatesTheStack [

	self assert: (MRStackPlot xValues: #( 1 2 ) layers: #( #( 1 1 ) #( 2 3 ) )) stacks equals: #( #( 1 1 ) #( 3 4 ) )
]

{ #category : 'tests' }
MRStackPlotTest >> testZeroBaselineStartsAtZero [

	self assert: self stack baselineValues equals: #( 0 0 0 )
]
