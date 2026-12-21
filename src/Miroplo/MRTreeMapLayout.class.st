"
I am the layout of a `MRTreeMap`: I let it place its boxes in its size, then give them their bounds.

## Examples

```
MRTreeMapLayout instanceOfAmounts
```

## Usage

`MRTreeMap>>initialize` installs me; Bloc then sends me `measure:with:` and `layout:in:context:`.
"
Class {
	#name : 'MRTreeMapLayout',
	#superclass : 'BlLayout',
	#category : 'Miroplo-TreeMap',
	#package : 'Miroplo',
	#tag : 'TreeMap'
}

{ #category : 'instances' }
MRTreeMapLayout class >> instanceOfAmounts [

	<sampleInstance>
	^ MRTreeMap instanceAmounts layout
]

{ #category : 'layout' }
MRTreeMapLayout >> layout: aTreeMap in: aRectangle context: aBlElementBoundsUpdater [

	aTreeMap boxes do: [ :each | each applyLayoutIn: each placement context: aBlElementBoundsUpdater ]
]

{ #category : 'measure' }
MRTreeMapLayout >> measure: aTreeMap with: anExtentSpec [
	"Take the size the tree map is given, let it place its boxes in it, then give each box its size."

	aTreeMap measuredExtent: (anExtentSpec extentForWidth: 0.0 height: 0.0).
	aTreeMap placeBoxesIn: aTreeMap measuredExtent.
	aTreeMap boxes do: [ :each | each measure: (BlExtentMeasurementSpec exact: each placement extent) ]
]
