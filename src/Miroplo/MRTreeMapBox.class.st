"
I am a box of a `MRTreeMap`: my area shows the `amount` of my `object`, and I hold the boxes of the objects in it (`innerBoxes`).

## Examples

```
MRTreeMapBox instanceOfAmounts
```

## Usage

1. `MRTreeMap>>newBoxOn:depth:` creates me, and `MRTreeMap>>rebuild` numbers my `branch`, then paints and labels me (`TMRLabeled`).
2. At each layout, `MRTreeMap>>place:in:` sends me `placeIn:of:`: I take my place and give my inner boxes what remains below my label.

- I show one computation of my tree map: I am replaced when it changes.

## Implementation Notes

- My inner boxes are not my Bloc children: all the boxes are children of the tree map, the inner ones after the one that holds them, hence above it.
"
Class {
	#name : 'MRTreeMapBox',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection + TMRLabeled',
	#classTraits : 'TMRLiveInspection classTrait + TMRLabeled classTrait',
	#instVars : [
		'object',
		'amount',
		'depth',
		'branch',
		'innerBoxes',
		'placement'
	],
	#category : 'Miroplo-TreeMap',
	#package : 'Miroplo',
	#tag : 'TreeMap'
}

{ #category : 'instances' }
MRTreeMapBox class >> instanceOfAmounts [
	"Answer the first box of a tree map."

	<sampleInstance>
	^ MRTreeMap instanceAmounts boxes first
]

{ #category : 'accessing' }
MRTreeMapBox >> amount [
	"Answer the number my area shows: the weight of my object, or the sum of my inner boxes."

	^ amount
]

{ #category : 'accessing' }
MRTreeMapBox >> amount: aNumber [

	amount := aNumber
]

{ #category : 'accessing' }
MRTreeMapBox >> branch [
	"Answer the number of the branch of the tree I belong to, which gives my color; 0 for a single root, which holds all the branches."

	^ branch
]

{ #category : 'accessing' }
MRTreeMapBox >> branch: anInteger [
	"Put me and my inner boxes in a branch."

	self withInnerBoxes do: [ :each | each setBranch: anInteger ]
]

{ #category : 'accessing' }
MRTreeMapBox >> depth [
	"Answer in how many boxes I am."

	^ depth
]

{ #category : 'accessing' }
MRTreeMapBox >> depth: anInteger [

	depth := anInteger
]

{ #category : 'layout' }
MRTreeMapBox >> hasRoomForLabelPaddedBy: aNumber [
	"Answer whether my label fits in me and, when I have inner boxes, leaves them half of my height."

	^ self isLeaf
		  ifTrue: [ self labelExtent <= placement extent ]
		  ifFalse: [ self labelExtent x + (aNumber * 2) <= placement width and: [ self labelExtent y * 2 <= placement height ] ]
]

{ #category : 'initialization' }
MRTreeMapBox >> initialize [

	super initialize.
	innerBoxes := #(  ).
	depth := 0.
	branch := 0.
	placement := 0 @ 0 corner: 0 @ 0
]

{ #category : 'accessing' }
MRTreeMapBox >> innerBoxes [

	^ innerBoxes
]

{ #category : 'accessing' }
MRTreeMapBox >> innerBoxes: aCollectionOfBoxes [

	innerBoxes := aCollectionOfBoxes
]

{ #category : 'layout' }
MRTreeMapBox >> innerRectanglePaddedBy: aNumber [
	"Answer the rectangle of my inner boxes, below my label when it is shown. It is empty when the padding takes all my room."

	| top width height |
	top := label isVisible
		       ifTrue: [ label measuredExtent y max: aNumber ]
		       ifFalse: [ aNumber ].
	width := placement width - (aNumber * 2).
	height := placement height - top - aNumber.
	^ (width > 0 and: [ height > 0 ])
		  ifTrue: [ placement origin + (aNumber @ top) extent: width @ height ]
		  ifFalse: [ placement center extent: 0 @ 0 ]
]

{ #category : 'testing' }
MRTreeMapBox >> isLeaf [

	^ innerBoxes isEmpty
]

{ #category : 'accessing' }
MRTreeMapBox >> object [
	"Answer the object I show."

	^ object
]

{ #category : 'accessing' }
MRTreeMapBox >> object: anObject [

	object := anObject
]

{ #category : 'layout' }
MRTreeMapBox >> placeIn: aRectangle of: aTreeMap [
	"Take aRectangle, show my label when it fits in it, and give my inner boxes what remains. A box without room is hidden."

	placement := aRectangle.
	self visibility: (aRectangle hasPositiveExtent
		 ifTrue: [ BlVisibility visible ]
		 ifFalse: [ BlVisibility hidden ]).
	self labelVisible: (aTreeMap showsLabels and: [ self hasRoomForLabelPaddedBy: aTreeMap cellPadding ]).
	aTreeMap place: innerBoxes in: (self innerRectanglePaddedBy: aTreeMap cellPadding)
]

{ #category : 'accessing' }
MRTreeMapBox >> placement [
	"Answer my rectangle in my tree map, as computed by the last layout."

	^ placement
]

{ #category : 'accessing' }
MRTreeMapBox >> setBranch: anInteger [

	branch := anInteger
]

{ #category : 'accessing' }
MRTreeMapBox >> withInnerBoxes [
	"Answer me, then all the boxes in me."

	^ { self } , (innerBoxes flatCollect: [ :each | each withInnerBoxes ])
]
