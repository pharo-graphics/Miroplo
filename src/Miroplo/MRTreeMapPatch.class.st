"
I am a box of a tree map: the rectangle of an object of the tree of a `MRTreeMapPlot`, holding the boxes of the objects in it (`innerPatches`).

## Examples

```
MRTreeMapChart exampleInteraction
```

## Design Rationale

- My rectangle is computed by my plot in pixels, for the whole tree at once (see `MRTreeMapPlot`): `pixelBoundsWith:` asks it to lay the tree out for the extent of the plot area, then answers my `placement`. My `dataBounds` are the same rectangle as fractions of the plot area, from its bottom left.
- I keep my depth in the tree and the number of my branch, which give my color, and my label (`MRTreeMapLabel`), which my plot shows over me when it fits.
- A box without room, eaten by the padding of its parents, is hidden.

## Usage

1. `MRTreeMapPlot>>newPatchOn:depth:` creates me and the boxes in me, when the plot refreshes; my amount is the value of my object, or the sum of my inner boxes.
2. The plot area measures and places me; interaction handlers receive me with my `object` and `amount`.
"
Class {
	#name : 'MRTreeMapPatch',
	#superclass : 'MRRectanglePatch',
	#instVars : [
		'object',
		'depth',
		'branch',
		'innerPatches',
		'placement',
		'label'
	],
	#category : 'Miroplo-TreeMap',
	#package : 'Miroplo',
	#tag : 'TreeMap'
}

{ #category : 'accessing' }
MRTreeMapPatch >> branch [
	"Answer the number of the branch of the tree I belong to, which gives my color; 0 for a single root, which holds all the branches."

	^ branch
]

{ #category : 'accessing' }
MRTreeMapPatch >> branch: anInteger [
	"Put me and my inner patches in a branch."

	self withInnerPatches do: [ :each | each setBranch: anInteger ]
]

{ #category : 'accessing' }
MRTreeMapPatch >> depth [
	"Answer in how many boxes I am."

	^ depth
]

{ #category : 'accessing' }
MRTreeMapPatch >> depth: anInteger [

	depth := anInteger
]

{ #category : 'initialization' }
MRTreeMapPatch >> initialize [

	super initialize.
	innerPatches := #(  ).
	depth := 0.
	branch := 0.
	placement := 0 @ 0 corner: 0 @ 0.
	dataBounds := 0 @ 0 corner: 1 @ 1
]

{ #category : 'accessing' }
MRTreeMapPatch >> innerPatches [
	"Answer the boxes of the objects in my object."

	^ innerPatches
]

{ #category : 'accessing' }
MRTreeMapPatch >> innerPatches: aCollectionOfPatches [

	innerPatches := aCollectionOfPatches
]

{ #category : 'testing' }
MRTreeMapPatch >> isLeaf [
	"Answer whether my object holds no other object."

	^ innerPatches isEmpty
]

{ #category : 'accessing' }
MRTreeMapPatch >> label [
	"Answer the element of my label."

	^ label
]

{ #category : 'accessing' }
MRTreeMapPatch >> label: aTreeMapLabel [

	label := aTreeMapLabel
]

{ #category : 'accessing' }
MRTreeMapPatch >> object [
	"Answer the object I show."

	^ object
]

{ #category : 'accessing' }
MRTreeMapPatch >> object: anObject [

	object := anObject
]

{ #category : 'layout' }
MRTreeMapPatch >> pixelBoundsWith: aTransform [
	"Answer my rectangle, which my plot computes in pixels for the whole tree from the extent of aTransform: the room of a box depends on the labels and padding of the boxes around it, not only on data coordinates."

	plotter placeIn: aTransform extent.
	^ placement
]

{ #category : 'private' }
MRTreeMapPatch >> placeIn: aRectangle in: anExtent [
	"Take aRectangle, a part of anExtent, and keep it in data coordinates too, as fractions of anExtent from the bottom left. A box without room is hidden."

	placement := aRectangle.
	dataBounds := aRectangle left / anExtent x @ (1 - (aRectangle bottom / anExtent y)) corner:
		              aRectangle right / anExtent x @ (1 - (aRectangle top / anExtent y)).
	self visibility: (aRectangle hasPositiveExtent
		 ifTrue: [ BlVisibility visible ]
		 ifFalse: [ BlVisibility hidden ])
]

{ #category : 'accessing' }
MRTreeMapPatch >> placement [
	"Answer my rectangle in the plot area, in pixels, as computed by the last layout of my plot."

	^ placement
]

{ #category : 'private' }
MRTreeMapPatch >> setBranch: anInteger [

	branch := anInteger
]

{ #category : 'accessing' }
MRTreeMapPatch >> withInnerPatches [
	"Answer me, then all the patches in me."

	^ { self } , (innerPatches flatCollect: [ :each | each withInnerPatches ])
]
