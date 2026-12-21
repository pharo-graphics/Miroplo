"
I add a Live pane, the first one, to the inspector of every visual object of Miroplo: it shows the object in a Bloc space inside the inspector, so that it can be hovered and clicked as in its window.

## Examples

```
MRFigure instanceTwoByTwo inspect
```

## Design Rationale

- The pane shows `liveElement`: the topmost ancestor of an element, so that a patch or a chart is seen in its figure. A plotter (`MRPlotter>>liveElement`) shows the figure of its chart, or a new figure holding it; a marker (`MRMarker>>liveElement`) shows a patch drawing it.
- A Bloc element has one parent: the pane takes the element from where it is. It takes it from another Live pane, but not from a space shown in its own window, whose user would see it vanish; the pane then shows a snapshot.
- `prepareForLiveView` lets the element choose how it sits in the pane: centered by default, filling the pane for a `MRFigure`.

## Usage

1. The root classes of the visual hierarchies use me: `MRFigure`, `MRChart`, `MRPlotArea`, `MRPatch`, `MRGridLine`, `MRLegend`, `MRText`, `MRPie`, `MRPieWedge`, `MRPieWedgeShadow`, `MRPlotter` and `MRMarker`.
2. The inspector sends `inspectionLive:` (`<inspectorPresentationOrder: 0 title: 'Live'>`), which builds a `SpBlSpaceInMorphPresenter` holding the element.

## Implementation Notes

- `relayoutOnResize:` works around a Bloc bug: the first resize of a space embedded in a morph is not announced, so its root would keep its former size (logged in the Bloc backlog on 2026-11-21).

## Invariants and Assumptions

- `liveElement` answers a Bloc element.
"
Trait {
	#name : 'TMRLiveInspection',
	#category : 'Miroplo-Inspection',
	#package : 'Miroplo',
	#tag : 'Inspection'
}

{ #category : 'inspector extensions' }
TMRLiveInspection >> inspectionLive: aBuilder [
	"Show my live element in the inspector with a Spec Bloc presenter, so it can be used with the mouse: a native Bloc element with the Toplo backend. An element already shown elsewhere (a window) is not taken from it: its snapshot is shown instead."

	<inspectorPresentationOrder: 0 title: 'Live'>
	| element |
	element := self liveElement.
	(element isAttachedToSceneGraph and: [ (self isInLivePane: element) not ]) ifTrue: [
		^ aBuilder newImage
			  image: element asForm;
			  yourself ].
	element removeFromParent.
	element constraintsDo: [ :c |
		c frame horizontal alignCenter.
		c frame vertical alignCenter ].
	element prepareForLiveView.
	^ (aBuilder instantiate: SpBlocPresenter)
		  blocElement: (self newLivePaneOn: element);
		  yourself
]

{ #category : 'inspector extensions' }
TMRLiveInspection >> isInLivePane: anElement [
	"Answer whether anElement is shown by a Live pane, which another Live pane may take it from."

	^ anElement hasParent and: [ anElement parent userData at: #miroploLivePane ifAbsent: [ false ] ]
]

{ #category : 'inspector extensions' }
TMRLiveInspection >> liveElement [
	"Answer the element the Live pane shows: my topmost ancestor below the root of a space or a Live pane, so that a part is seen in its figure."

	| element |
	element := self.
	[ element hasParent and: [ element parent isRoot not and: [ (self isInLivePane: element) not ] ] ] whileTrue: [
		element := element parent ].
	^ element
]

{ #category : 'inspector extensions' }
TMRLiveInspection >> newLivePaneOn: anElement [
	"Answer the element of a Live pane: it fills the pane and holds anElement."

	| pane |
	pane := BlElement new
		        layout: BlFrameLayout new;
		        constraintsDo: [ :c |
			        c horizontal matchParent.
			        c vertical matchParent ];
		        addChild: anElement;
		        yourself.
	pane userData at: #miroploLivePane put: true.
	pane addEventHandlerOn: BlElementAddedToSceneGraphEvent do: [ :event | self relayoutOnResize: pane space ].
	^ pane
]

{ #category : 'inspector extensions' }
TMRLiveInspection >> prepareForLiveView [
	"Prepare me to be the element of a Live pane, where I am centered. Nothing more to do by default."

	^ self
]

{ #category : 'inspector extensions' }
TMRLiveInspection >> relayoutOnResize: aSpace [
	"Lay the root of aSpace out again whenever it no longer has the size of aSpace. Work around a Bloc bug of the Morphic backend, where Spec embeds the space in a morph: the first resize of that morph is not announced, so the root keeps its former size (see P15-BlocBacklog, 2026-11-21)."

	aSpace
		addEventHandlerOn: BlSpaceEventsProcessedEvent
		do: [ :event | aSpace root extent = aSpace extent ifFalse: [ aSpace root requestLayout ] ]
]
