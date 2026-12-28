"
I am a tick of a rug plot (`MRRugPlot`): a thin rectangle at my value on the bottom side of the plot area, or on its left side when horizontal.

## Examples

```
MRRugPlot exampleVariations
```

## Design Rationale

- My length is a fraction of the plot area and my thickness a number of pixels: `pixelBoundsWith:` computes my place from the data transform for my value and from the extent of the plot area for the rest.
- I give autoscaling my value on my axis and nothing on the other (`dataValuesOn:`), so that a rug does not change the limits of the axis it lies on.

## Usage

1. `MRRugPlot>>newTickAt:dataset:` creates me, painted in the color of my dataset.
2. The plot area measures and places me.
"
Class {
	#name : 'MRRugPatch',
	#superclass : 'MRPatch',
	#instVars : [
		'value',
		'isHorizontal',
		'heightFraction',
		'thickness'
	],
	#category : 'Miroplo-Rug',
	#package : 'Miroplo',
	#tag : 'Rug'
}

{ #category : 'accessing' }
MRRugPatch >> dataBounds [
	"Answer my value on my value axis; I have no extent on the other axis, whose limits I do not change."

	^ isHorizontal
		  ifTrue: [ 0 @ value corner: 0 @ value ]
		  ifFalse: [ value @ 0 corner: value @ 0 ]
]

{ #category : 'accessing' }
MRRugPatch >> dataValuesOn: anAxis [
	"Answer my value on my value axis, for autoscaling, and nothing on the other one: a rug lies along the side of the plot area whatever its limits."

	^ anAxis = #y = isHorizontal
		  ifTrue: [ { value } ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
MRRugPatch >> heightFraction: aNumber [

	heightFraction := aNumber
]

{ #category : 'initialization' }
MRRugPatch >> initialize [

	super initialize.
	value := 0.
	isHorizontal := false.
	heightFraction := 0.025.
	thickness := 1
]

{ #category : 'accessing' }
MRRugPatch >> isHorizontal [

	^ isHorizontal
]

{ #category : 'accessing' }
MRRugPatch >> isHorizontal: aBoolean [

	isHorizontal := aBoolean
]

{ #category : 'layout' }
MRRugPatch >> pixelBoundsWith: aTransform [
	"Answer a thin rectangle at my value, standing on the bottom of the plot area, or along its left side when horizontal, as long as my height fraction of the plot area: the length of a tick does not depend on the data of the other axis."

	| extent center length |
	extent := aTransform extent.
	isHorizontal ifTrue: [
		center := (aTransform pointFor: aTransform xLimits first @ value) y.
		length := heightFraction * extent x.
		^ 0 @ (center - (thickness / 2)) extent: length @ thickness ].
	center := (aTransform pointFor: value @ aTransform yLimits first) x.
	length := heightFraction * extent y.
	^ center - (thickness / 2) @ (extent y - length) extent: thickness @ length
]

{ #category : 'accessing' }
MRRugPatch >> thickness: aNumberOfPixels [

	thickness := aNumberOfPixels
]

{ #category : 'evaluating' }
MRRugPatch >> value [
	"Answer the value I mark."

	^ value
]

{ #category : 'accessing' }
MRRugPatch >> value: aNumber [

	value := aNumber
]
