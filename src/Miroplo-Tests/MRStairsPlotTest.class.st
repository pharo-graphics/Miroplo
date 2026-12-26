"
I check `MRStairsPlot`, as `MRStairsPlot class>>values:` and `MRStairsPlot class>>values:edges:` create it: the vertices of the outline for each kind of baseline and for horizontal steps, the default edges, filled and unfilled styles, colors, line widths and styles, sticky baselines, the legend entry and handlers, and the sample instances.

## Implementation Notes

- My fixture draws the steps 1, 3 and 2 between the edges 0, 1, 2 and 3. Fractions keep the expected vertices exact.
- The stairs are not in a figure: the polygon is checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRStairsPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRStairsPlotTest >> stairs [
	"Three steps of heights 1, 3 and 2 between the edges 0, 1, 2 and 3."

	^ MRStairsPlot new
		  values: #( 1 3 2 );
		  yourself
]

{ #category : 'tests' }
MRStairsPlotTest >> stairsWith: aBlock [

	^ self stairs
		  in: aBlock;
		  yourself
]

{ #category : 'tests' }
MRStairsPlotTest >> testAddPlotterAddsStairsWithTheirEdges [

	| chart stairs |
	chart := MRChart new.
	stairs := chart addPlotter: (MRStairsPlot values: #( 1 3 2 ) binEdges: #( 0 1 3 6 )).
	self assert: chart plotters last identicalTo: stairs.
	self assert: stairs binEdges asArray equals: #( 0 1 3 6 )
]

{ #category : 'tests' }
MRStairsPlotTest >> testAlphaMakesTheOutlineTransparent [

	self assert:
		((self stairsWith: [ :stairs | stairs alpha: 0.3 ]) patches first border paint color alpha closeTo: 0.3 precision: 0.01)
]

{ #category : 'tests' }
MRStairsPlotTest >> testBeVerticalAfterBeHorizontalPutsTheEdgesBackOnX [

	self deny: (self stairs
		 beHorizontal;
		 beVertical;
		 isHorizontal)
]

{ #category : 'tests' }
MRStairsPlotTest >> testBottomCollectionIsFollowedUnderTheSteps [

	self
		assert: (self verticesOf: (self stairsWith: [ :stairs |
			  stairs bottom: {
				  0.
				  1.
				  (1 / 2) } ]))
		equals: {
			(0 @ 0).
			(0 @ 1).
			(1 @ 1).
			(1 @ 3).
			(2 @ 3).
			(2 @ 2).
			(3 @ 2).
			(3 @ (1 / 2)).
			(3 @ (1 / 2)).
			(3 @ (1 / 2)).
			(2 @ (1 / 2)).
			(2 @ 1).
			(1 @ 1).
			(1 @ 0).
			(0 @ 0).
			(0 @ 0) }
]

{ #category : 'tests' }
MRStairsPlotTest >> testBottomIsStickyOnTheValueAxis [

	self assert: ((self stairsWith: [ :stairs | stairs bottom: #( 2 1 3 ) ]) stickyValuesOn: #y) equals: #( 1 ).
	self assert: (self stairs stickyValuesOn: #x) isEmpty
]

{ #category : 'tests' }
MRStairsPlotTest >> testBottomNumberShiftsTheEnds [

	| vertices |
	vertices := self verticesOf: (self stairsWith: [ :stairs | stairs bottom: 1 / 2 ]).
	self assert: vertices first equals: 0 @ (1 / 2).
	self assert: vertices last equals: 3 @ (1 / 2)
]

{ #category : 'tests - errors' }
MRStairsPlotTest >> testBottomOfAnotherSizeRaisesError [

	self should: [ self stairs bottom: #( 0 1 ) ] raise: Error
]

{ #category : 'tests' }
MRStairsPlotTest >> testColorSetsTheFillWhenFilled [

	| patch |
	patch := (self stairsWith: [ :stairs |
		          stairs
			          displayedAsAreas;
			          color: Color red ]) patches first.
	self assert: patch background paint color equals: Color red.
	self assert: patch border width isZero
]

{ #category : 'tests' }
MRStairsPlotTest >> testColorSetsTheOutlineWhenUnfilled [

	self assert: (self stairsWith: [ :stairs | stairs color: Color red ]) patches first border paint color equals: Color red
]

{ #category : 'tests - instances' }
MRStairsPlotTest >> testCurveInstancesAreNamedByTheirLegendEntry [

	self
		assert: ({
			 MRStairsPlot instanceSineSteps.
			 MRStairsPlot instanceCosineSteps.
			 MRStairsPlot instanceHalfSineSteps } collect: [ :each | each legendEntries first key ])
		equals: #( 'sin' 'cos' 'half sin' )
]

{ #category : 'tests' }
MRStairsPlotTest >> testDefaultEdgesAreTheIndices [

	self assert: self stairs binEdges asArray equals: #( 0 1 2 3 )
]

{ #category : 'tests - errors' }
MRStairsPlotTest >> testEdgesOfAnotherSizeRaiseError [

	self should: [ self stairs binEdges: #( 0 1 2 ) ] raise: Error
]

{ #category : 'tests' }
MRStairsPlotTest >> testEdgesPlaceTheSteps [

	self assert: (self verticesOf: (self stairsWith: [ :stairs | stairs binEdges: #( 0 1 3 6 ) ])) asArray equals: {
		(0 @ 0).
		(0 @ 1).
		(1 @ 1).
		(1 @ 3).
		(3 @ 3).
		(3 @ 2).
		(6 @ 2).
		(6 @ 0) }
]

{ #category : 'tests' }
MRStairsPlotTest >> testFillFillsWithTheCycleColorWithoutOutline [

	| patch |
	patch := (self stairsWith: [ :stairs | stairs displayedAsAreas ]) patches first.
	self assert: patch isClosed.
	self assert: patch background paint color equals: (MRPalette default colorAt: 1).
	self assert: patch border width isZero
]

{ #category : 'tests' }
MRStairsPlotTest >> testHandlersAreKeptWhenTheStairsAreRebuilt [

	| stairs clicked |
	stairs := self stairs.
	clicked := nil.
	stairs whenPatch: BlClickEvent do: [ :event :polygon | clicked := polygon ].
	stairs displayedAsAreas.
	BlEvent fireEvent: BlClickEvent new target: stairs patches first.
	self assert: clicked identicalTo: stairs patches first
]

{ #category : 'tests' }
MRStairsPlotTest >> testHorizontalBottomIsStickyOnX [

	self assert: ((self stairsWith: [ :stairs | stairs beHorizontal ]) stickyValuesOn: #x) equals: #( 0 )
]

{ #category : 'tests' }
MRStairsPlotTest >> testHorizontalSwapsTheCoordinates [

	| vertices |
	vertices := self verticesOf: (self stairsWith: [ :stairs | stairs beHorizontal ]).
	self assert: (vertices first: 3) equals: {
		(0 @ 0).
		(1 @ 0).
		(1 @ 1) }
]

{ #category : 'tests - instances' }
MRStairsPlotTest >> testInstanceEightStepsHasNineEdges [

	self assert: MRStairsPlot instanceEightSteps binEdges size equals: 9
]

{ #category : 'tests' }
MRStairsPlotTest >> testLabelGivesALegendEntry [

	self
		assert: ((self stairsWith: [ :stairs | stairs label: 'steps' ]) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'steps' )
]

{ #category : 'tests' }
MRStairsPlotTest >> testLineStyleDashesTheOutline [

	self deny: (self stairsWith: [ :stairs | stairs lineStyleDashed ]) patches first border style dashArray isEmpty
]

{ #category : 'tests' }
MRStairsPlotTest >> testLineWidthOutlinesTheFill [

	| patch |
	patch := (self stairsWith: [ :stairs |
		          stairs
			          displayedAsAreas;
			          faceColor: Color yellow;
			          edgeColor: Color black;
			          lineWidth: 2 ]) patches first.
	self assert: patch background paint color equals: Color yellow.
	self assert: patch border paint color equals: Color black.
	self assert: (patch border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRStairsPlotTest >> testNoBottomIsNotSticky [

	self assert: ((self stairsWith: [ :stairs | stairs bottom: nil ]) stickyValuesOn: #y) isEmpty
]

{ #category : 'tests' }
MRStairsPlotTest >> testNoBottomLeavesTheEndsOpen [

	self assert: (self verticesOf: (self stairsWith: [ :stairs | stairs bottom: nil ])) equals: {
		(0 @ 1).
		(0 @ 1).
		(1 @ 1).
		(1 @ 3).
		(2 @ 3).
		(2 @ 2).
		(3 @ 2).
		(3 @ 2) }
]

{ #category : 'tests' }
MRStairsPlotTest >> testNoLabelGivesNoLegendEntry [

	self assert: self stairs legendEntries isEmpty
]

{ #category : 'tests' }
MRStairsPlotTest >> testOutlineGoesUpAndDownTheStepsFromTheBottom [

	self assert: (self verticesOf: self stairs) equals: {
		(0 @ 0).
		(0 @ 1).
		(1 @ 1).
		(1 @ 3).
		(2 @ 3).
		(2 @ 2).
		(3 @ 2).
		(3 @ 0) }
]

{ #category : 'tests' }
MRStairsPlotTest >> testStairsTakeTheNextColorOfTheCycle [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLinePlot xValues: #( 0 1 ) yValues: #( 0 1 )).
	self assert: (chart addPlotter: (MRStairsPlot values: #( 1 2 ))) patches first border paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - instances' }
MRStairsPlotTest >> testStepHistogramOnABottomIsShiftedByFive [

	| simple shifted |
	simple := MRStairsPlot instanceStepHistogram.
	shifted := MRStairsPlot instanceStepHistogramOnABottom.
	self assert: shifted binEdges size equals: simple binEdges size.
	self assert: shifted binEdges first equals: simple binEdges first + 5
]

{ #category : 'tests' }
MRStairsPlotTest >> testUnfilledIsAnOpenOutlineInTheCycleColor [

	| patch |
	patch := self stairs patches first.
	self deny: patch isClosed.
	self assert: patch background paint color equals: Color transparent.
	self assert: patch border paint color equals: (MRPalette default colorAt: 1).
	self assert: (patch border width closeTo: MRPlotter pixelsPerPoint)
]

{ #category : 'tests - instances' }
MRStairsPlotTest >> testValuesCreatesStepsOnTheDefaultEdges [

	self assert: (MRStairsPlot values: #( 1 3 2 )) binEdges asArray equals: #( 0 1 2 3 )
]

{ #category : 'tests' }
MRStairsPlotTest >> verticesOf: aStairs [

	^ aStairs patches first dataVertices asArray
]
