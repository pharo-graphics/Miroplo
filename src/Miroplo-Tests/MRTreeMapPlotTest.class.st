"
I test `MRTreeMapPlot` in a `MRTreeMapChart`, with its `MRTreeMapPatch`es and `MRTreeMapLabel`s: the tree, the places, the labels, the colors and the interaction.
newMap and newTree put the plot in a chart of 400 @ 300; the places are computed when the chart is drawn (asForm).
"
Class {
	#name : 'MRTreeMapPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'helpers' }
MRTreeMapPlotTest >> boxLabeled: aString in: aPlot [

	^ aPlot boxes detect: [ :each | each label text asString = aString ]
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> chartOf: aPlot [

	^ MRTreeMapChart new
		  extent: 400 @ 300;
		  addPlotter: aPlot;
		  yourself
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> childrenOf: anObject [

	^ anObject isNumber
		  ifTrue: [ #(  ) ]
		  ifFalse: [ anObject allButFirst ]
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> draw: aPlot [
	"Draw the chart of aPlot, which places its patches."

	aPlot chart asForm
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> is: aColor within: anInteger of: anotherColor [
	"Answer whether the levels of both colors, between 0 and 255, differ by anInteger at most."

	^ (#( #red #green #blue ) collect: [ :each | ((aColor perform: each) - (anotherColor perform: each)) abs * 255 ]) max
	  < (anInteger + 0.5)
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> nameOf: anObject [

	^ anObject isNumber
		  ifTrue: [ anObject printString ]
		  ifFalse: [ anObject first ]
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> newMap [

	| plot |
	plot := MRTreeMapPlot values: #( 6 3 1 ) labels: #( 'six' 'three' 'one' ).
	self chartOf: plot.
	^ plot
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> newTree [
	"Answer a map of the tree a(b(1 2) 3)."

	| plot |
	plot := (MRTreeMapPlot roots: #( #( 'a' #( 'b' 1 2 ) 3 ) ) children: [ :each | self childrenOf: each ] values: [ :each | each ])
		        labelsBy: [ :each | self nameOf: each ];
		        yourself.
	self chartOf: plot.
	^ plot
]

{ #category : 'helpers' }
MRTreeMapPlotTest >> plotAreaExtent: aPlot [

	^ aPlot chart plotArea extent
]

{ #category : 'tests - tree' }
MRTreeMapPlotTest >> testAmountOfANodeIsTheSumOfItsLeaves [

	| map |
	map := self newTree.
	self assert: (self boxLabeled: 'a' in: map) amount equals: 6.
	self assert: (self boxLabeled: 'b' in: map) amount equals: 3
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testAreasAreProportionalToTheValues [

	| map extent |
	map := self newMap.
	self draw: map.
	extent := self plotAreaExtent: map.
	map boxes do: [ :each | self assert: each extent x * each extent y closeTo: extent x * extent y * each amount / 10 precision: 1 ]
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testBoxIsPaintedAtItsPlace [

	| map form origin |
	map := self newMap.
	form := map chart asForm.
	origin := map chart plotBounds origin.
	map boxes do: [ :each |
		self assert: (self is: (form colorAt: (origin + each placement origin + 6) rounded) within: 3 of: each background paint color) ]
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testBoxesFillThePlotArea [

	| map extent |
	map := self newMap.
	self draw: map.
	extent := (Rectangle merging: (map boxes collect: [ :each | each placement ])) extent.
	self assert: (extent closeTo: (self plotAreaExtent: map))
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testBoxesFollowTheSizeOfTheChart [

	| map extent |
	map := self newMap.
	self draw: map.
	map chart extent: 200 @ 150.
	self draw: map.
	extent := (Rectangle merging: (map boxes collect: [ :each | each placement ])) extent.
	self assert: (extent closeTo: (self plotAreaExtent: map))
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testBoxesWithoutRoomAreHidden [

	| map |
	map := self newTree.
	map padding: 200.
	self draw: map.
	self assert: map boxes first isVisible.
	self assert: (map boxes allButFirst noneSatisfy: [ :each | each isVisible ])
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testChildrenAreBelowTheLabelOfTheirParent [

	| map parent |
	map := self newTree.
	self draw: map.
	parent := self boxLabeled: 'a' in: map.
	self assert: (self boxLabeled: 'b' in: map) placement top >= (parent placement top + parent label measuredExtent y)
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testChildrenAreInsideTheirParent [

	| map parent |
	map := self newTree.
	self draw: map.
	parent := (self boxLabeled: 'b' in: map) placement.
	self assert: (parent containsRect: (self boxLabeled: '1' in: map) placement).
	self assert: (parent containsRect: (self boxLabeled: '2' in: map) placement)
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testChildrenUseThePlaceOfHiddenLabels [

	| map |
	map := self newTree.
	map
		hideLabels;
		padding: 5.
	self draw: map.
	self assert: map boxes second placement top equals: 5
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testColorBarOfAMapColoredByNumbers [

	| map |
	map := self newTree.
	map colorValuesBy: [ :each | each ].
	self assert: (map chart addColorBarFor: map) ticks last location equals: 3
]

{ #category : 'tests - errors' }
MRTreeMapPlotTest >> testColorBarOfAMapWithoutNumbersRaisesError [

	self
		should: [ MRColorBar on: self newMap ]
		raise: Error
		whoseDescriptionIncludes: 'shows no numbers by colors'
		description: 'the colors are the ones of the palette'
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testColorValuesByMapsNumbersToColors [

	| map |
	map := self newTree.
	map
		colorMap: [ :fraction | Color gray: fraction ];
		colorValuesBy: [ :each | each ].
	self assert: (map leaves collect: [ :each | each background paint color ] as: Array) equals: {
		(Color gray: 0).
		(Color gray: 1 / 2).
		(Color gray: 1) }
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testColorsByGivesTheColors [

	| map |
	map := self newMap.
	map colorsBy: [ :each | MRQualitativePalette set1 colorAt: each value ].
	self assert: map boxes last background paint color equals: (MRQualitativePalette set1 colorAt: 1)
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testColorsGiveTheColorsOfTheBranches [

	| map |
	map := self newMap.
	map colors: {
		Color red.
		Color blue }.
	self assert: (map boxes collect: [ :each | each background paint color ] as: Array) equals: {
		Color red.
		Color blue.
		Color red }
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testDataBoundsAreFractionsOfThePlotArea [

	| map bounds |
	map := self newMap.
	self draw: map.
	bounds := Rectangle merging: (map boxes collect: [ :each | each dataBounds ]).
	self assert: (bounds origin closeTo: 0 @ 0).
	self assert: (bounds corner closeTo: 1 @ 1)
]

{ #category : 'tests - tree' }
MRTreeMapPlotTest >> testDepth [

	self assert: (self newTree boxes collect: [ :each | each depth ] as: Array) equals: #( 0 1 2 2 1 )
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testEdgeColorAndLineWidth [

	| map border |
	map := self newMap.
	map
		edgeColor: (MRQualitativePalette set1 colorAt: 1);
		lineWidth: 3.
	border := map boxes first border.
	self assert: border paint color equals: (MRQualitativePalette set1 colorAt: 1).
	self assert: border width equals: 3 * MRPlotter pixelsPerPoint
]

{ #category : 'tests - labels' }
MRTreeMapPlotTest >> testHideLabelsRemovesThemFromThePlotArea [

	| map |
	map := self newTree.
	map hideLabels.
	self assertEmpty: map annotations.
	map showLabels.
	self assert: map annotations size equals: 5
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testInnerBoxesAreLighterThanTheirLeaves [

	self assert: (self boxLabeled: 'b' in: self newTree) background paint color luminance > (MRPalette default colorAt: 1) luminance
]

{ #category : 'tests - labels' }
MRTreeMapPlotTest >> testLabelContrastsWithItsBox [

	| map attribute |
	map := self newMap.
	map colorsBy: [ :each | Color black ].
	attribute := (map boxes first label text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ].
	self assert: attribute paint equals: Color white
]

{ #category : 'tests - labels' }
MRTreeMapPlotTest >> testLabelLargerThanItsBoxIsHidden [

	| map |
	map := MRTreeMapPlot values: #( 100 1 ) labels: #( 'large' 'a label much too long' ).
	self chartOf: map.
	self draw: map.
	self assert: map boxes first label isVisible.
	self deny: map boxes second label isVisible
]

{ #category : 'tests - labels' }
MRTreeMapPlotTest >> testLabelsOfTheValues [

	self assert: (self newMap boxes collect: [ :each | each label text asString ] as: Array) equals: #( 'six' 'three' 'one' )
]

{ #category : 'tests - tree' }
MRTreeMapPlotTest >> testLeavesAreTheBoxesWithoutChildren [

	self assert: (self newTree leaves collect: [ :each | each object ] as: Array) equals: #( 1 2 3 )
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testLeavesOfABranchHaveItsColor [

	self assert: (self newTree leaves collect: [ :each | each background paint color ] as: Array) equals: {
		(MRPalette default colorAt: 1).
		(MRPalette default colorAt: 1).
		(MRPalette default colorAt: 2) }
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testLegendHasAnEntryPerBranch [

	self assert: (self newTree legendEntries collect: [ :each | each key ]) equals: #( 'b' '3' )
]

{ #category : 'tests - errors' }
MRTreeMapPlotTest >> testNegativeValueRaisesError [

	self
		should: [ MRTreeMapPlot values: #( 2 -1 ) ]
		raise: Error
		whoseDescriptionIncludes: 'cannot be negative'
		description: 'an area cannot be negative'
]

{ #category : 'tests - tree' }
MRTreeMapPlotTest >> testOneBoxPerValue [

	self assert: (self newMap boxes collect: [ :each | each amount ] as: Array) equals: #( 6 3 1 )
]

{ #category : 'tests - places' }
MRTreeMapPlotTest >> testPaddingIsAroundTheChildren [

	| map parent child |
	map := self newTree.
	map padding: 10.
	self draw: map.
	parent := (self boxLabeled: 'a' in: map) placement.
	child := (self boxLabeled: 'b' in: map) placement.
	self assert: child left - parent left equals: 10.
	self assert: parent bottom - child bottom equals: 10
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testPaletteColorsForgetsTheColorValues [

	| map |
	map := self newTree.
	map
		colorValuesBy: [ :each | each ];
		paletteColors.
	self deny: map showsNumbersByColors.
	self assert: map leaves last background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests - tree' }
MRTreeMapPlotTest >> testParentsComeBeforeTheirChildren [

	self assert: (self newTree boxes collect: [ :each | each label text asString ] as: Array) equals: #( 'a' 'b' '1' '2' '3' )
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testRootsTakeTheColorsOfThePalette [

	self assert: (self newMap boxes collect: [ :each | each background paint color ] as: Array) equals: {
		(MRPalette default colorAt: 1).
		(MRPalette default colorAt: 2).
		(MRPalette default colorAt: 3) }
]

{ #category : 'tests - colors' }
MRTreeMapPlotTest >> testVMinAndVMax [

	| map |
	map := self newTree.
	map
		colorMap: [ :fraction | Color gray: fraction ];
		colorValuesBy: [ :each | each ];
		vMin: 0;
		vMax: 4.
	self assert: map leaves second background paint color equals: (Color gray: 1 / 2)
]

{ #category : 'tests - tree' }
MRTreeMapPlotTest >> testValueZeroHasNoBox [

	self assert: (MRTreeMapPlot values: #( 6 0 1 )) boxes size equals: 2
]

{ #category : 'tests - labels' }
MRTreeMapPlotTest >> testValuesAreTheLabelsByDefault [

	self
		assert: ((MRTreeMapPlot values: #( 6 3 )) boxes collect: [ :each | each label text asString ] as: Array)
		equals: #( '6' '3' )
]

{ #category : 'tests - interaction' }
MRTreeMapPlotTest >> testWhenPatchDoReceivesTheClickedLeaf [

	| map clicked |
	clicked := OrderedCollection new.
	map := self newTree.
	map whenPatch: BlClickEvent do: [ :event :box | clicked add: box object ].
	map chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		map chart eventSimulator clickAt: map chart plotBounds origin + (self boxLabeled: '2' in: map) placement center ].
	self assert: clicked asArray equals: #( 2 )
]

{ #category : 'tests - interaction' }
MRTreeMapPlotTest >> testWhenPatchDoSurvivesARefresh [

	| map clicked |
	clicked := nil.
	map := self newMap.
	map whenPatch: BlClickEvent do: [ :event :box | clicked := box label text asString ].
	map padding: 4.
	map chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		map chart eventSimulator clickAt: map chart plotBounds origin + map boxes first placement center ].
	self assert: clicked equals: 'six'
]

{ #category : 'tests - errors' }
MRTreeMapPlotTest >> testWrongNumberOfLabelsRaisesError [

	self
		should: [ MRTreeMapPlot values: #( 2 1 ) labels: #( 'a' ) ]
		raise: Error
		whoseDescriptionIncludes: 'One label per value'
		description: 'there are two values'
]
