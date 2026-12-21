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
		'location'
	],
	#category : 'Miroplo-Chart',
	#package : 'Miroplo',
	#tag : 'Chart'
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

{ #category : 'layout' }
MRTick >> layoutIn: aChart context: aBlElementBoundsUpdater [
	"Place my mark outside the plot area, against its side, and my label next to it."

	| plot position size |
	plot := aChart plotBounds.
	size := label measuredExtent.
	axis = #x
		ifTrue: [
			position := plot left + (aChart dataTransform pointFor: location @ aChart dataTransform yLimits first) x.
			mark applyLayoutIn: (position - 0.5 @ plot bottom extent: 1 @ 3.5) context: aBlElementBoundsUpdater.
			label applyLayoutIn: (position - (size x / 2) @ (plot bottom + 5) extent: size) context: aBlElementBoundsUpdater ]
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
