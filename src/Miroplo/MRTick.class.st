"
I am one tick of an axis of `MRChart`: a short mark against the plot area and the label of my location.

## Examples

```
MRTick instanceXTick
```

## Usage

1. `MRChart>>newTickOn:location:text:` creates me with `axis:location:text:`, and `MRChart>>rebuildTicks` adds my `elements` to the chart.
2. `MRChartLayout` sends me `layoutIn:context:` to place my mark and my label from the data transform of the chart.
3. The chart replaces me at each rebuild.
"
Class {
	#name : 'MRTick',
	#superclass : 'Object',
	#instVars : [
		'axis',
		'mark',
		'label',
		'location',
		'labelAngle'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRTick class >> axis: aSymbol location: aNumber text: aString [

	^ self new
		  axis: aSymbol location: aNumber text: aString;
		  yourself
]

{ #category : 'instances' }
MRTick class >> instanceXTick [

	<sampleInstance>
	^ self axis: #x location: 2.5 text: '2.5'
]

{ #category : 'accessing' }
MRTick >> axis [
	"Answer #x or #y."

	^ axis
]

{ #category : 'initialization' }
MRTick >> axis: aSymbol location: aNumber text: aString [

	axis := aSymbol.
	location := aNumber.
	labelAngle := 0.
	mark := BlElement new
		        background: Color black;
		        extent: (aSymbol = #x
			         ifTrue: [ 1 @ 3.5 ]
			         ifFalse: [ 3.5 @ 1 ]);
		        yourself.
	label := BlTextElement new
		         labelMeasurement;
		         text: (aString asRopedText fontSize: 11);
		         yourself
]

{ #category : 'accessing' }
MRTick >> elements [

	^ {
		  mark.
		  label }
]

{ #category : 'accessing' }
MRTick >> label [

	^ label
]

{ #category : 'accessing' }
MRTick >> labelAngle [
	"Answer the angle of my label, in degrees counterclockwise from the horizontal."

	^ labelAngle
]

{ #category : 'accessing' }
MRTick >> labelAngle: aNumber [
	"Turn my label aNumber degrees counterclockwise."

	labelAngle := aNumber.
	label transformDo: [ :t | t rotateBy: aNumber negated ]
]

{ #category : 'layout' }
MRTick >> labelExtent [
	"Answer the extent my label covers once turned. It must be measured."

	| size radians |
	size := label measuredExtent.
	radians := labelAngle degreesToRadians.
	^ size x * radians cos + (size y * radians sin) @ (size x * radians sin + (size y * radians cos))
]

{ #category : 'initialization' }
MRTick >> labelFont: aFamilyName size: aNumber color: aColor [
	"Write my label in the font family named aFamilyName, aNumber points, and aColor."

	label text: (label text asString asRopedText
		 fontName: aFamilyName;
		 fontSize: aNumber;
		 foreground: aColor;
		 yourself)
]

{ #category : 'accessing' }
MRTick >> labelLength [
	"Answer the room my label takes along my axis, once turned. It must be measured."

	^ axis = #x
		  ifTrue: [ self labelExtent x ]
		  ifFalse: [ self labelExtent y ]
]

{ #category : 'layout' }
MRTick >> layoutIn: aChart context: aBlElementBoundsUpdater [
	"Place my mark outside the plot area, against its side, and my label next to it. A turned x label ends at my mark."

	| plot position size |
	plot := aChart plotBounds.
	size := label measuredExtent.
	axis = #x
		ifTrue: [
			position := plot left + (aChart dataTransform pointFor: location @ aChart dataTransform yLimits first) x.
			mark applyLayoutIn: (position - 0.5 @ plot bottom extent: 1 @ 3.5) context: aBlElementBoundsUpdater.
			label applyLayoutIn: (self xLabelBoundsAt: position below: plot bottom + 5) context: aBlElementBoundsUpdater ]
		ifFalse: [
			position := plot top + (aChart dataTransform pointFor: aChart dataTransform xLimits first @ location) y.
			mark applyLayoutIn: (plot left - 3.5 @ (position - 0.5) extent: 3.5 @ 1) context: aBlElementBoundsUpdater.
			label applyLayoutIn: (plot left - 5 - size x @ (position - (size y / 2)) extent: size) context: aBlElementBoundsUpdater ]
]

{ #category : 'accessing' }
MRTick >> location [
	"Answer the data value I mark on my axis."

	^ location
]

{ #category : 'accessing' }
MRTick >> mark [

	^ mark
]

{ #category : 'accessing' }
MRTick >> pixelPositionIn: aChart [
	"Answer where I stand along my axis, in pixels from the top left corner of the chart."

	| plot |
	plot := aChart plotBounds.
	^ axis = #x
		  ifTrue: [ plot left + (aChart dataTransform pointFor: location @ aChart dataTransform yLimits first) x ]
		  ifFalse: [ plot top + (aChart dataTransform pointFor: aChart dataTransform xLimits first @ location) y ]
]

{ #category : 'showing' }
MRTick >> showLabel: aBoolean [
	"Show my label, or leave it out when there is no room for it; my mark stays."

	label visibility: (aBoolean
		 ifTrue: [ BlVisibility visible ]
		 ifFalse: [ BlVisibility hidden ])
]

{ #category : 'testing' }
MRTick >> showsLabel [

	^ label visibility isVisible
]

{ #category : 'layout' }
MRTick >> xLabelBoundsAt: aPosition below: aTop [
	"Answer the bounds of my label, before it is turned, so that once turned it starts at aTop and ends at aPosition, the middle of its last line there. Unturned, it is centered on aPosition."

	| size extent center |
	size := label measuredExtent.
	labelAngle isZero ifTrue: [ ^ aPosition - (size x / 2) @ aTop extent: size ].
	extent := self labelExtent.
	center := aPosition + (size y * labelAngle degreesToRadians sin / 2) - (extent x / 2) @ (aTop + (extent y / 2)).
	^ center - (size / 2) extent: size
]
