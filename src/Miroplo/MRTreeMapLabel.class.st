"
I am the label of a box of a tree map (`MRTreeMapPatch`): the text of its object, in black or white, the one that can be read on its color.

## Examples

```
MRTreeMapChart exampleClassesOfPackage
```

## Design Rationale

- I am an annotation of the plot area, as the labels of the other plotters, and not a child of my box, so that I am drawn over all the boxes and not clipped by mine.
- Whether I am shown is decided by my plot when it lays out the tree (`fitsIn:padding:`), since the room I take moves the boxes inside mine: the label of a branch must leave half of its height to its inner boxes.
- I am centered in a box without inner boxes, and at the top left of the others, above their inner boxes.

## Usage

1. `MRTreeMapPlot>>style:` creates me for each box; `annotations` gives me to the plot area unless the labels are hidden.
2. The plot area places me after the boxes (`placeIn:`).
"
Class {
	#name : 'MRTreeMapLabel',
	#superclass : 'MRText',
	#instVars : [
		'patch',
		'isShown'
	],
	#category : 'Miroplo-TreeMap',
	#package : 'Miroplo',
	#tag : 'TreeMap'
}

{ #category : 'private' }
MRTreeMapLabel >> beShown: aBoolean [

	isShown := aBoolean.
	self visibility: (aBoolean
		 ifTrue: [ BlVisibility visible ]
		 ifFalse: [ BlVisibility hidden ])
]

{ #category : 'testing' }
MRTreeMapLabel >> fitsIn: aRectangle padding: aNumber [
	"Answer whether I fit in aRectangle, the room of my box: whole when my box holds no other box, else across it with aNumber on each side and in the top half of it."

	| extent |
	extent := self neededExtent.
	^ patch isLeaf
		  ifTrue: [ extent <= aRectangle extent ]
		  ifFalse: [ extent x + (aNumber * 2) <= aRectangle width and: [ extent y * 2 <= aRectangle height ] ]
]

{ #category : 'initialization' }
MRTreeMapLabel >> initialize [

	super initialize.
	isShown := false
]

{ #category : 'testing' }
MRTreeMapLabel >> isShown [
	"Answer whether the last layout of my plot found room for me in my box."

	^ isShown
]

{ #category : 'geometry' }
MRTreeMapLabel >> neededExtent [
	"Measure me and answer the room I need."

	self measure: BlExtentMeasurementSpec unspecified.
	^ self measuredExtent
]

{ #category : 'accessing' }
MRTreeMapLabel >> patch [
	"Answer the box I label."

	^ patch
]

{ #category : 'accessing' }
MRTreeMapLabel >> patch: aTreeMapPatch [

	patch := aTreeMapPatch
]

{ #category : 'layout' }
MRTreeMapLabel >> placeIn: aContext [
	"Place me at the center of my box when it holds no other box, else at its top left, above the boxes in it."

	| box extent origin |
	box := patch placement.
	extent := self measuredExtent.
	origin := patch isLeaf
		          ifTrue: [ box center - (extent / 2) ]
		          ifFalse: [ box origin + (patch plotter padding @ 0) ].
	self applyLayoutIn: (origin extent: extent) context: aContext
]
