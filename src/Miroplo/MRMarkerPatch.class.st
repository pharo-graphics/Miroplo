"
I am the marker of one point of a `MRScatterPlot` or a `MRLinePlot`, of a flier or a mean of a `MRBoxPlot`, of a head of a `MRStemPlot`, of a cap or limit arrow of a `MRErrorBarPlot`, or of a value of a `MRKiviatRowPlot`. I know the `index` of my point, its `dataPoint`, my `area` (in points squared, see `MRScatterPlot>>s:`) and my `amount` (the number of `MRScatterPlot>>c:` mapped to my color, or nil). I take the shape of my `MRMarker` at my size, centered on my point. See `MRPatch` for the life cycle.

## Examples

```
MRMarkerPatch instanceCircle
```

## Implementation Notes

- The side of my unit cell is the square root of my area, in points, so that the area of a circle grows with the size given to `MRScatterPlot>>s:`.
- A text marker is shown by a `BlTextElement` child, centered by a `BlFrameLayout`.
"
Class {
	#name : 'MRMarkerPatch',
	#superclass : 'MRPatch',
	#instVars : [
		'marker',
		'dataPoint',
		'index',
		'area',
		'amount'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRMarkerPatch class >> instanceCircle [
	"Answer the marker of the third point of a scatter, a circle of 9 points."

	<sampleInstance>
	^ ((MRScatterPlot xValues: #( 1 2 3 ) yValues: #( 3 1 2 ))
		   markerSize: 9;
		   yourself) patches third
]

{ #category : 'accessing' }
MRMarkerPatch >> amount [
	"Answer the number of my point mapped to my color (see `MRScatterPlot>>c:`), or nil when my color was given."

	^ amount
]

{ #category : 'accessing' }
MRMarkerPatch >> amount: aNumberOrNil [

	amount := aNumberOrNil
]

{ #category : 'accessing' }
MRMarkerPatch >> area [
	"Answer my size in points squared (see `MRScatterPlot>>s:`)."

	^ area
]

{ #category : 'accessing' }
MRMarkerPatch >> area: aNumber [

	area := aNumber
]

{ #category : 'accessing' }
MRMarkerPatch >> dataBounds [

	^ dataPoint corner: dataPoint
]

{ #category : 'accessing' }
MRMarkerPatch >> dataPoint [
	"Answer the point I show, in data coordinates."

	^ dataPoint
]

{ #category : 'accessing' }
MRMarkerPatch >> dataPoint: aPoint [

	dataPoint := aPoint
]

{ #category : 'accessing' }
MRMarkerPatch >> index [
	"Answer the index of my point in the data of my scatter."

	^ index
]

{ #category : 'accessing' }
MRMarkerPatch >> index: anInteger [

	index := anInteger
]

{ #category : 'accessing' }
MRMarkerPatch >> marker [

	^ marker
]

{ #category : 'accessing' }
MRMarkerPatch >> marker: aMarker [

	marker := aMarker
]

{ #category : 'drawing' }
MRMarkerPatch >> paintText: aColor [
	"Give the text of a text marker aColor."

	self childrenDo: [ :each | each text: (each text foreground: aColor) ]
]

{ #category : 'layout' }
MRMarkerPatch >> pixelBoundsWith: aTransform [
	"Center my marker on my point."

	^ (aTransform pointFor: dataPoint) + (marker offsetWithSide: self side) extent: (marker extentWithSide: self side)
]

{ #category : 'accessing' }
MRMarkerPatch >> side [
	"Answer the side of the unit cell of my marker in pixels: the square root of my area, in points."

	^ area sqrt * MRPlotter pixelsPerPoint
]

{ #category : 'drawing' }
MRMarkerPatch >> updateShape [
	"Take the shape of my marker at my size; a text marker shows its text in my center."

	self geometry: (marker geometryWithSide: self side).
	self removeChildren.
	marker isText ifFalse: [ ^ self ].
	self layout: BlFrameLayout new.
	self addChild: (BlTextElement new
		 text: (marker text asRopedText fontSize: self side);
		 labelMeasurement;
		 constraintsDo: [ :c |
			 c frame horizontal alignCenter.
			 c frame vertical alignCenter ];
		 preventMouseEvents;
		 yourself)
]
