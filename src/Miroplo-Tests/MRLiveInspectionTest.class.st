"
I check the Live inspector pane of `TMRLiveInspection`: it is the first pane of every visual class, it shows the right element (a figure for a patch or a plotter, a patch for a marker), it takes the element from a previous pane but not from a window, and it lays the element out at the size of the pane.

## Implementation Notes

- The panes are built with a bare `SpPresenterBuilder` and their spaces are closed in `tearDown`.
- `resize:to:` resizes the morph hosting a pane as the inspector does, then waits for the frames of the space: that resize is the one Bloc does not announce.
"
Class {
	#name : 'MRLiveInspectionTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'private' }
MRLiveInspectionTest >> figureWithALine [
	"Answer a figure whose only chart shows one line."

	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: MRLinePlot instanceSine.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'private' }
MRLiveInspectionTest >> livePaneOf: anObject [

	^ anObject inspectionLive: SpPresenterBuilder new
]

{ #category : 'private' }
MRLiveInspectionTest >> showInMorph: aPane resizedTo: anExtent [
	"Show the element of aPane in a space hosted by a morph, as the Morphic adapter of SpBlocPresenter does, then resize that morph as the inspector does and let the space run its frames."

	| space |
	space := BlSpace new.
	space host: (BlMorphicHost new
		 containerMorph: Morph new;
		 yourself).
	space show.
	[
		space root addChild: aPane blocElement.
		space settle.
		space hostSpaceDo: [ :host | host windowExtent: anExtent ].
		space requestPulse.
		space settle.
		(Delay forMilliseconds: 300) wait ] ensure: [ space close ]
]

{ #category : 'tests' }
MRLiveInspectionTest >> testASecondLivePaneTakesTheElementFromTheFirstOne [

	| figure first second |
	figure := MRFigure instanceTwoByTwo.
	first := self livePaneOf: figure.
	second := self livePaneOf: figure.
	self deny: (first blocElement children includes: figure).
	self assert: (second blocElement children includes: figure)
]

{ #category : 'tests' }
MRLiveInspectionTest >> testAnElementShownInAnotherSpaceIsNotTakenFromIt [

	| figure |
	figure := MRFigure instanceTwoByTwo.
	figure inNewHeadlessSpaceDo: [ :space |
		| pane |
		pane := self livePaneOf: figure.
		self assert: figure space identicalTo: space.
		self assert: (pane isKindOf: SpImagePresenter) ]
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLiveElementOfAFigureIsTheFigure [

	| figure |
	figure := MRFigure instanceTwoByTwo.
	self assert: figure liveElement identicalTo: figure
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLiveElementOfAFreePlotterIsANewFigureShowingIt [

	| line figure |
	line := MRLinePlot instanceSine.
	figure := line liveElement.
	self assert: (figure isKindOf: MRFigure).
	self assert: figure charts first plotters asArray equals: { line }
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLiveElementOfAMarkerIsAPatchDrawingIt [

	| marker |
	marker := MRMarker instanceStar.
	self assert: marker liveElement marker identicalTo: marker
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLiveElementOfAPatchIsItsFigure [

	| figure |
	figure := self figureWithALine.
	self assert: figure charts first plotters first patches first liveElement identicalTo: figure
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLiveElementOfAPlotterIsItsFigure [

	| figure |
	figure := self figureWithALine.
	self assert: figure charts first plotters first liveElement identicalTo: figure
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLiveIsTheFirstPaneOfEveryVisualClass [

	{
		MRFigure.
		MRChart.
		MRPieChart.
		MRTreeMapChart.
		MRPieWedgePatch.
		MRTreeMapPatch.
		MRPlotArea.
		MRMarkerPatch.
		MRPolygonPatch.
		MRRectanglePatch.
		MRGridLine.
		MRLegend.
		MRText.
		MRPieLabel.
		MRTreeMapLabel.
		MRPiePlot.
		MRTreeMapPlot.
		MRHistogramPlot.
		MRScatterPlot.
		MRLinePlot.
		MRBoxPlot.
		MRMarker } do: [ :each |
			| orders live |
			orders := each allSelectors asArray
				          collect: [ :selector | each lookupSelector: selector ]
				          thenSelect: [ :method | method hasPragmaNamed: #inspectorPresentationOrder:title: ].
			orders := orders collect: [ :method | (method pragmaAt: #inspectorPresentationOrder:title:) arguments ].
			live := orders detect: [ :pair | pair last = 'Live' ] ifNone: [ nil ].
			self assert: live isNotNil description: [ '{1} has no Live pane' format: { each name } ].
			self
				assert: (orders allSatisfy: [ :pair | pair == live or: [ pair first > live first ] ])
				description: [ '{1} has a pane before Live' format: { each name } ] ]
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLivePaneCentersAnElementOfItsOwnSize [

	| patch |
	patch := MRMarker instanceStar liveElement.
	self showInMorph: (self livePaneOf: patch) resizedTo: 300 @ 200.
	self assert: patch bounds inParent center equals: 150 @ 100
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLivePaneFollowsItsSizeInAMorph [
	"The first resize of a space hosted in a morph (the Morphic backend) is not announced by Bloc: the Live pane must still lay its figure out at the new size."

	| figure |
	figure := MRFigure instanceTwoByTwo.
	self showInMorph: (self livePaneOf: figure) resizedTo: 300 @ 200.
	self assert: figure extent equals: 300 @ 200
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLivePaneOfAPatchShowsItsFigure [

	| figure pane |
	figure := self figureWithALine.
	pane := self livePaneOf: figure charts first plotters first patches first.
	self assert: (pane blocElement children includes: figure)
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLivePaneOpensInAToploInspector [

	| application window |
	application := SpApplication new
		               useBackend: #Toplo;
		               yourself.
	window := (StInspectorPresenter newApplication: application model: MRLinePlot instanceSine) open.
	[ self assert: window isOpen ] ensure: [ window close ]
]

{ #category : 'tests' }
MRLiveInspectionTest >> testLivePaneShowsTheElement [

	| figure pane |
	figure := MRFigure instanceTwoByTwo.
	pane := self livePaneOf: figure.
	self assert: (pane blocElement children includes: figure)
]
