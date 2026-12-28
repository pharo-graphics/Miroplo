"
I am a marker of a swarm plot (`MRStripPlot>>swarmed`): a `MRMarkerPatch` at the position of its strip, moved across it by the shift in pixels my plot found so that I overlap no other marker.

## Examples

```
MRStripPlotSeabornExamples exampleTitanicSwarms
```

## Design Rationale

- My shift is in pixels, not in data units: whether two markers overlap depends on their size in pixels and on the scale of the value axis. So `pixelBoundsWith:` first asks my plot to lay out the swarm for the transform of the plot area (`MRStripPlot>>placeSwarmIn:`), which it does once per extent and limits, then adds my shift to the pixel position of my point.
- My data point stays the position of my strip and my value: autoscaling and interaction see the data, not the layout.

## Usage

1. `MRStripPlot>>newMarkerAt:amount:dataset:` creates me when the plot is swarmed.
2. The plot area measures and places me; my plot sets my `pixelShift`.
"
Class {
	#name : 'MRSwarmMarkerPatch',
	#superclass : 'MRMarkerPatch',
	#instVars : [
		'pixelShift'
	],
	#category : 'Miroplo-Strip',
	#package : 'Miroplo',
	#tag : 'Strip'
}

{ #category : 'initialization' }
MRSwarmMarkerPatch >> initialize [

	super initialize.
	pixelShift := 0 @ 0
]

{ #category : 'layout' }
MRSwarmMarkerPatch >> pixelBoundsWith: aTransform [
	"Center my marker on my point, moved across my strip by the place my plot found for me among the other markers: the room a marker takes is in pixels, so the swarm is laid out for the extent and the limits of the plot area."

	plotter placeSwarmIn: aTransform.
	^ (aTransform pointFor: dataPoint) + pixelShift + (marker offsetWithSide: self side) extent: (marker extentWithSide: self side)
]

{ #category : 'accessing' }
MRSwarmMarkerPatch >> pixelShift [
	"Answer how far, in pixels, my plot moved me across my strip so that I overlap no other marker."

	^ pixelShift
]

{ #category : 'accessing' }
MRSwarmMarkerPatch >> pixelShift: aPoint [

	pixelShift := aPoint
]
