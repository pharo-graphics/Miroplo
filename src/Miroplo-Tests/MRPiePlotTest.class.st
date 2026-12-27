"
I test `MRPiePlot` in a `MRPieChart`, with its wedges (`MRPieWedgePatch`) and texts (`MRPieLabel`).
setUp shows the pie of 15, 30, 45 and 10 in a pie chart of 400 by 400 that is not opened; the layout tests lay it out in a headless space.
"
Class {
	#name : 'MRPiePlotTest',
	#superclass : 'TestCase',
	#instVars : [
		'plot',
		'chart'
	],
	#category : 'Miroplo-Tests-Pie',
	#package : 'Miroplo-Tests',
	#tag : 'Pie'
}

{ #category : 'helpers' }
MRPiePlotTest >> layOut [

	chart inNewHeadlessSpaceDo: [ :space | space settle ]
]

{ #category : 'helpers' }
MRPiePlotTest >> pixelAtAngle: anAngle distance: aDistance [
	"Answer the pixel of the chart at anAngle (degrees, from the angle 0 of the chart) and aDistance from the center, as a fraction of the radius."

	^ chart plotBounds origin + (chart dataTransform pointFor: anAngle degreesToRadians @ aDistance)
]

{ #category : 'running' }
MRPiePlotTest >> setUp [

	super setUp.
	plot := MRPiePlot values: #( 15 30 45 10 ).
	chart := MRPieChart new
		         extent: 400 @ 400;
		         addPlotter: plot;
		         yourself
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testAddLabelsWithFormat [

	plot addLabels: '{absval:d}\n{frac:.1%}'.
	self assert: self texts first text asString equals: (String cr join: #( '15' '15.0%' ))
]

{ #category : 'tests - layout' }
MRPiePlotTest >> testClockwiseChartPutsTheSecondWedgeBelow [
	"Clockwise, the second wedge (54 to 162 degrees) is below the center."

	| form |
	plot colors: {
		Color red.
		Color green.
		Color blue.
		Color yellow }.
	chart clockwise.
	form := chart asForm.
	self assert: (form colorAt: (chart plotBounds center + (0 @ (chart plotBounds height / 4))) rounded) equals: Color green
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testColorsAreGivenToWedgesInTurn [

	plot colors: {
		Color red.
		Color green }.
	self assert: (plot wedges collect: [ :each | each background paint color ] as: Array) equals: {
		Color red.
		Color green.
		Color red.
		Color green }
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testDefaultColorsAreThePaletteOfTheChart [

	chart palette: MRQualitativePalette set1.
	self
		assert: (plot wedges collect: [ :each | each background paint color ] as: Array)
		equals: ((1 to: 4) collect: [ :each | MRQualitativePalette set1 colorAt: each ] as: Array)
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testEachLabelSetAddsOneTextPerWedge [

	plot
		labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
		percentFormat: '%1.1f%%';
		addLabels: '{absval:d}' distance: 0.4.
	self assert: self texts size equals: 12
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testEdgeColorOutlinesTheWedges [

	plot edgeColor: Color white.
	plot wedges do: [ :each | self assert: each border paint color equals: Color white ]
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testExplodedWedgeMovesAlongItsBisector [
	"The first wedge is centered on 27 degrees: its corner at the center of the pie moves 0.1 along it."

	| corner |
	plot explode: #( 0.1 0 0 0 ).
	corner := plot wedges first dataVertices first.
	self assert: corner x radiansToDegrees closeTo: 27.
	self assert: corner y closeTo: 0.1
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testHideLabelsKeepsThemForTheLegendOnly [

	plot
		labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
		hideLabels.
	self assertEmpty: self texts.
	self assert: plot legendEntries size equals: 4
]

{ #category : 'tests - defaults' }
MRPiePlotTest >> testHidePercentagesRemovesThem [

	plot
		percentFormat: '%1.1f%%';
		hidePercentages.
	self assertEmpty: self texts
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testInsideTextIsCentered [

	plot addLabels: #( 'a' 'b' 'c' 'd' ) distance: 0.6.
	self assert: (self texts first alignmentWith: chart dataTransform) equals: #center
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testLabelsAddedBeforeValuesAreKept [

	plot := MRPiePlot new.
	plot
		addLabels: '{absval:d}';
		values: #( 1 2 ).
	chart := MRPieChart new
		         addPlotter: plot;
		         yourself.
	self assert: (self texts collect: [ :each | each text asString ] as: Array) equals: #( '1' '2' )
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testLabelsCreateTexts [

	plot labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' ).
	self assert: (self texts collect: [ :each | each text asString ] as: Array) equals: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' )
]

{ #category : 'tests - legend' }
MRPiePlotTest >> testLegendHasAnEntryPerLabeledWedge [

	plot labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' ).
	self assert: (plot legendEntries collect: [ :each | each key ] as: Array) equals: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' )
]

{ #category : 'tests - defaults' }
MRPiePlotTest >> testNoEdgesRemovesTheOutline [

	| border |
	border := plot wedges first border.
	plot
		edgeColor: Color white;
		noEdges.
	self assert: plot wedges first border equals: border
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testNoShadowByDefault [

	self assert: plot patches asArray equals: plot wedges asArray
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testNoTextByDefault [

	self assertEmpty: self texts
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testOneWedgePerValue [

	self assert: (plot wedges collect: [ :each | each amount ] as: Array) equals: #( 15 30 45 10 )
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testOutsideTextOnTheLeftEndsAtItsPoint [
	"The third wedge is centered on 243 degrees."

	plot addLabels: #( 'a' 'b' 'c' 'd' ) distance: 1.1.
	self assert: (self texts third alignmentWith: chart dataTransform) equals: #right
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testOutsideTextOnTheRightStartsAtItsPoint [
	"The first wedge is centered on 27 degrees."

	plot addLabels: #( 'a' 'b' 'c' 'd' ) distance: 1.1.
	self assert: (self texts first alignmentWith: chart dataTransform) equals: #left
]

{ #category : 'tests - layout' }
MRPiePlotTest >> testOutsideTextsShrinkThePie [

	| fullSize |
	self layOut.
	fullSize := chart plotBounds width.
	plot addLabels: #( 'a long label' 'a long label' 'a long label' 'a long label' ) distance: 1.1.
	self layOut.
	self assert: chart plotBounds width < fullSize
]

{ #category : 'tests - layout' }
MRPiePlotTest >> testOutsideTextsStayInsideTheChart [

	plot addLabels: #( 'a long label' 'a long label' 'a long label' 'a long label' ) distance: 1.1.
	self layOut.
	self texts do: [ :each | self assert: ((0 @ 0 extent: chart extent) containsRect: (each bounds inParent: chart) asRectangle) ]
]

{ #category : 'tests - defaults' }
MRPiePlotTest >> testPaletteColorsTakeTheColorsOfThePaletteAgain [

	| colors |
	colors := plot wedges collect: [ :each | each background paint color ] as: Array.
	plot
		colors: { Color black };
		paletteColors.
	self assert: (plot wedges collect: [ :each | each background paint color ] as: Array) equals: colors
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testPercentFormatBlockReceivesThePercentage [

	plot percentFormat: [ :percent | percent rounded printString ].
	self assert: (self texts collect: [ :each | each text asString ] as: Array) equals: #( '15' '30' '45' '10' )
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testPercentFormatCreatesPercentTexts [

	plot percentFormat: '%1.1f%%'.
	self assert: (self texts collect: [ :each | each text asString ] as: Array) equals: #( '15.0%' '30.0%' '45.0%' '10.0%' )
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testRadiusSetsTheRadiusLimitOfTheChart [

	plot radius: 2.
	self assert: chart dataTransform yLimits last closeTo: 2 * 1.25
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testRotatedTextFollowsItsWedge [

	plot
		addLabels: #( 'a' 'b' 'c' 'd' )
		distance: 0.6
		rotate: true
		textStyle: nil.
	self assert: (self texts first rotationAngleWith: chart dataTransform) closeTo: 27
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testRotatedTextOnTheLeftIsNotUpsideDown [
	"The second wedge is centered on 108 degrees."

	plot
		addLabels: #( 'a' 'b' 'c' 'd' )
		distance: 0.6
		rotate: true
		textStyle: nil.
	self assert: (self texts second rotationAngleWith: chart dataTransform) closeTo: -72
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testShowShadowsPutsAShadowBelowEachWedge [

	plot showShadows.
	self assert: plot patches size equals: 8.
	self assert: (plot patches last: 4) asArray equals: plot wedges asArray
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testTextIsNotRotatedByDefault [

	plot addLabels: #( 'a' 'b' 'c' 'd' ).
	self assert: (self texts first rotationAngleWith: chart dataTransform) equals: 0
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testTextStyleIsAppliedToTheTexts [

	plot
		textStyle: [ :text | text foreground: Color white ];
		labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' ).
	self assert: ((self texts first text attributesAt: 1) anySatisfy: [ :each |
		 (each isKindOf: BlTextForegroundAttribute) and: [ each paint = Color white ] ])
]

{ #category : 'tests - interaction' }
MRPiePlotTest >> testTextsDoNotHideWedgesFromClicks [

	| clicked |
	clicked := nil.
	plot
		percentFormat: '%1.1f%%';
		whenPatch: BlClickEvent do: [ :event :wedge | clicked := wedge ].
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		chart eventSimulator clickAt: (self pixelAtAngle: plot wedges first midAngle distance: plot percentDistance) ].
	self assert: clicked identicalTo: plot wedges first
]

{ #category : 'tests - texts' }
MRPiePlotTest >> testTheSideOfAnOutsideTextFollowsTheStartAngle [
	"With the angle 0 at the top, the third wedge is centered on 333 degrees on screen, on the right."

	plot addLabels: #( 'a' 'b' 'c' 'd' ) distance: 1.1.
	chart startAngle: 90.
	self assert: (self texts third alignmentWith: chart dataTransform) equals: #left
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testWedgeFractionsAreNormalized [

	self assert: (plot wedges collect: [ :each | each fraction ] as: Array) equals: #( 0.15 0.3 0.45 0.1 )
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testWedgeFractionsAreTheValuesAsFractions [

	plot
		asFractions;
		values: #( 0.2 0.3 ).
	self assert: (plot wedges collect: [ :each | each fraction ] as: Array) equals: #( 0.2 0.3 )
]

{ #category : 'tests - layout' }
MRPiePlotTest >> testWedgeIsPaintedInItsSector [
	"Sample the middle of each wedge, half way to the rim."

	| colors form |
	colors := {
		          Color red.
		          Color green.
		          Color blue.
		          Color yellow }.
	plot colors: colors.
	form := chart asForm.
	plot wedges
		with: colors
		do: [ :wedge :color | self assert: (form colorAt: (self pixelAtAngle: wedge midAngle distance: 0.5) rounded) equals: color ]
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testWedgeLabelComesFromLabels [

	plot labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' ).
	self assert: plot wedges second label equals: 'Hogs'
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testWedgeMidAngle [
	"The second wedge goes from 54 to 162 degrees."

	self assert: plot wedges second midAngle equals: 108
]

{ #category : 'tests - wedges' }
MRPiePlotTest >> testWedgeStyleIsAppliedToEachWedge [

	plot wedgeStyle: [ :wedge | wedge opacity: 0.5 ].
	plot wedges do: [ :each | self assert: each opacity closeTo: 0.5 ]
]

{ #category : 'tests - interaction' }
MRPiePlotTest >> testWhenPatchDoReceivesTheClickedWedge [

	| clicked |
	clicked := nil.
	plot whenPatch: BlClickEvent do: [ :event :wedge | clicked := wedge ].
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		chart eventSimulator clickAt: (self pixelAtAngle: plot wedges third midAngle distance: 0.5) ].
	self assert: clicked identicalTo: plot wedges third
]

{ #category : 'helpers' }
MRPiePlotTest >> texts [

	^ chart plotArea annotations
]
