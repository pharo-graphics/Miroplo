"
I am one line of the grid of a `MRChart` (`MRChart>>grid:`): a light gray line across the plot area at the location of a tick, vertical for the x axis and horizontal for the y axis.

## Examples

```
MRGridLine instanceVertical
```

## Design Rationale

- I am drawn below the patches, except the ones of plotters answering true to `MRPlotter>>isBelowGrid` (see `MRPlotArea>>showChildren`), and below the legend, and I do not receive mouse events, so I never hide a patch from interaction handlers.

## Usage

1. `MRChart>>newGridLineFor:` creates me with `axis:location:` for each tick when `MRChart>>grid:` was sent true, and gives me to its `MRPlotArea` (`gridLines:`).
2. `MRPlotAreaLayout` places me with `boundsWith:in:`; the chart replaces me at each rebuild.
"
Class {
	#name : 'MRGridLine',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'axis',
		'location'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRGridLine class >> axis: anAxis location: aNumber [

	^ self new
		  setAxis: anAxis location: aNumber;
		  yourself
]

{ #category : 'instances' }
MRGridLine class >> instanceVertical [
	"Answer a vertical grid line at 0.5 on the x axis."

	<sampleInstance>
	^ self axis: #x location: 0.5
]

{ #category : 'accessing' }
MRGridLine >> axis [
	"Answer #x for a vertical line at a location of the x axis, #y for a horizontal one."

	^ axis
]

{ #category : 'accessing' }
MRGridLine >> boundsWith: aTransform in: anExtent [
	"Answer my bounds in a plot area of anExtent: a line across the plot area at my location, as wide as my lineWidth in points."

	| width position |
	width := self lineWidth * MRPlotter pixelsPerPoint.
	axis = #x ifTrue: [
		position := (aTransform pointFor: location @ aTransform yLimits first) x.
		^ position - (width / 2) @ 0 extent: width @ anExtent y ].
	position := (aTransform pointFor: aTransform xLimits first @ location) y.
	^ 0 @ (position - (width / 2)) extent: anExtent x @ width
]

{ #category : 'accessing' }
MRGridLine >> color: aColor [
	"Draw me in aColor."

	self background: aColor
]

{ #category : 'initialization' }
MRGridLine >> initialize [

	super initialize.
	self
		background: (Color
			 r: 176
			 g: 176
			 b: 176
			 range: 255);
		preventMouseEvents
]

{ #category : 'accessing' }
MRGridLine >> lineWidth [
	"Answer my width in points."

	^ 0.8
]

{ #category : 'accessing' }
MRGridLine >> location [

	^ location
]

{ #category : 'accessing' }
MRGridLine >> setAxis: anAxis location: aNumber [

	axis := anAxis.
	location := aNumber
]
