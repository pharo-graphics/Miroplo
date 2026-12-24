"
I am the inside of a `MRChart`: the white rectangle framed by the spines, where the patches of the plotters, the grid lines and the legend are shown, clipped to my bounds (`showChildren`). From bottom to top: the patches of the plotters asking for the grid over them (`MRPlotter>>isBelowGrid`, none by default), the grid lines, the other patches, the zero lines (`MRZeroLine`), the annotations of the plotters (`MRPlotter>>annotations`, such as `MRBarLabel`), then the legend. My `MRPlotAreaLayout` places the patches where their data are.

## Examples

```
MRPlotArea instanceOfHistogram
```

## Usage

1. `MRChart>>initialize` creates me and gives me its `MRDataTransform`.
2. `MRChart>>rebuild` gives me the patches of its plotters (`patches:`), its legend (`legend:`) its grid lines (`gridLines:`) its zero lines (`zeroLines:`) and the annotations of its plotters (`annotations:`), replacing the previous ones.
"
Class {
	#name : 'MRPlotArea',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'transform',
		'patches',
		'legend',
		'gridLines',
		'zeroLines',
		'annotations'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRPlotArea class >> instanceOfHistogram [

	<sampleInstance>
	^ MRChart instanceHistogram plotArea
]

{ #category : 'accessing' }
MRPlotArea >> annotations [

	^ annotations
]

{ #category : 'accessing' }
MRPlotArea >> annotations: aCollectionOfElements [
	"Show aCollectionOfElements, such as the labels of bars, above the patches and the zero lines."

	annotations := aCollectionOfElements asArray.
	self showChildren
]

{ #category : 'accessing' }
MRPlotArea >> dataTransform [

	^ transform
]

{ #category : 'accessing' }
MRPlotArea >> dataTransform: aDataTransform [

	transform := aDataTransform
]

{ #category : 'accessing' }
MRPlotArea >> gridLines [

	^ gridLines
]

{ #category : 'accessing' }
MRPlotArea >> gridLines: aCollectionOfGridLines [
	"Show aCollectionOfGridLines instead of my current ones, below the patches."

	gridLines := aCollectionOfGridLines asArray.
	self showChildren
]

{ #category : 'initialization' }
MRPlotArea >> initialize [

	super initialize.
	patches := #(  ).
	gridLines := #(  ).
	zeroLines := #(  ).
	annotations := #(  ).
	self
		layout: MRPlotAreaLayout new;
		background: Color white;
		border: (BlBorder paint: Color black width: 1);
		clipChildren: true
]

{ #category : 'accessing' }
MRPlotArea >> legend [

	^ legend
]

{ #category : 'accessing' }
MRPlotArea >> legend: aLegendOrNil [

	legend := aLegendOrNil.
	self showChildren
]

{ #category : 'accessing' }
MRPlotArea >> lines [
	"Answer the lines across me: my grid lines and my zero lines."

	^ gridLines , zeroLines
]

{ #category : 'accessing' }
MRPlotArea >> patches [

	^ patches
]

{ #category : 'accessing' }
MRPlotArea >> patches: aCollectionOfPatches [
	"Show aCollectionOfPatches instead of my current patches."

	patches := aCollectionOfPatches asArray.
	self showChildren
]

{ #category : 'private - children' }
MRPlotArea >> showChildren [
	"Show the patches of the plotters asking for the grid over them, my grid lines, the other patches above them, my zero lines, my annotations, then my legend above them all."

	| isBelow |
	isBelow := [ :each | each plotter isNotNil and: [ each plotter isBelowGrid ] ].
	self removeChildren.
	self addChildren: (patches select: isBelow) , gridLines , (patches reject: isBelow) , zeroLines , annotations.
	legend ifNotNil: [ self addChild: legend ]
]

{ #category : 'accessing' }
MRPlotArea >> zeroLines [

	^ zeroLines
]

{ #category : 'accessing' }
MRPlotArea >> zeroLines: aCollectionOfZeroLines [
	"Show aCollectionOfZeroLines instead of my current ones, above the patches."

	zeroLines := aCollectionOfZeroLines asArray.
	self showChildren
]
