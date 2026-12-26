"
I am a text written next to a point of a plot, such as the year of each point of a connected scatter (Plotly's `text` and `textposition`, matplotlib's `annotate`). I keep my point in data coordinates and my text position, one of `MRPointLabel class>>positions` (`#topLeft` … `#bottomRight`).

## Examples

```
MRPointLabel instanceBelowRight
```

## Design Rationale

- I hold my point in data coordinates, not in pixels: the layout of the plot area asks its data transform where the point is (`placeIn:`), so I follow my point when the chart is resized or its limits change.
- My position names a row (`top`, `middle`, `bottom`) and a column (`Left`, `Center`, `Right`), like Plotly's textposition. Beside the point I keep a `distance` of 3 points by default (`distance:`, which `MRDumbbellPlot` widens to clear its dots); centered on an axis I am centered on the point.
- I am a `BlElement`: my accessors must not take the names of its messages. My position is therefore `textPosition`: `position` is the position of the element, and redefining it broke the layout.

## Usage

1. `MRLinePlot>>annotations` and `MRScatterPlot>>annotations` create me through `MRPlotter>>labelsAt:texts:position:`, one per text given with `texts:`, at the position given with `textPosition:`.
2. `MRChart>>rebuild` gives me to its `MRPlotArea` (`annotations:`), which shows me above the patches; `MRPlotAreaLayout` measures me from my text and places me with `placeIn:`. The chart replaces me at each rebuild.
"
Class {
	#name : 'MRPointLabel',
	#superclass : 'MRText',
	#instVars : [
		'dataPoint',
		'textPosition',
		'distance'
	],
	#category : 'Miroplo-Support',
	#package : 'Miroplo',
	#tag : 'Support'
}

{ #category : 'validating' }
MRPointLabel class >> checkPosition: aSymbol [
	"Raise an error unless aSymbol is one of my positions."

	(self positions includes: aSymbol) ifFalse: [
		self error: ('Unknown text position {1}: use one of {2}' format: {
			 aSymbol printString.
			 ((self positions collect: [ :each | each printString ]) joinUsing: ' ') }) ]
]

{ #category : 'instances' }
MRPointLabel class >> instanceBelowRight [
	"Answer the label of the point 3@4, below right of it."

	<sampleInstance>
	^ self text: '1952' at: 3 @ 4 position: #bottomRight
]

{ #category : 'accessing' }
MRPointLabel class >> positions [
	"Answer the positions a label can take around its point, as Plotly's textposition: a row (top, middle, bottom) and a column (left, center, right)."

	^ #( #topLeft #topCenter #topRight #middleLeft #middleCenter #middleRight #bottomLeft #bottomCenter #bottomRight )
]

{ #category : 'instance creation' }
MRPointLabel class >> text: aStringOrText at: aDataPoint position: aPosition [
	"Answer a label showing aStringOrText at aPosition around aDataPoint, given in data coordinates."

	self checkPosition: aPosition.
	^ self new
		  setDataPoint: aDataPoint position: aPosition;
		  text: (aStringOrText asRopedText fontSize: 10);
		  yourself
]

{ #category : 'layout' }
MRPointLabel >> boundsAround: aPixelPoint extent: anExtent [
	"Answer my bounds for my point drawn at aPixelPoint: above, below or level with it, and left of it, right of it or centered on it, after my text position."

	| left top |
	left := (textPosition endsWith: 'Left')
		        ifTrue: [ aPixelPoint x - self spacing - anExtent x ]
		        ifFalse: [
			        (textPosition endsWith: 'Right')
				        ifTrue: [ aPixelPoint x + self spacing ]
				        ifFalse: [ aPixelPoint x - (anExtent x / 2) ] ].
	top := (textPosition beginsWith: 'top')
		       ifTrue: [ aPixelPoint y - self spacing - anExtent y ]
		       ifFalse: [
			       (textPosition beginsWith: 'bottom')
				       ifTrue: [ aPixelPoint y + self spacing ]
				       ifFalse: [ aPixelPoint y - (anExtent y / 2) ] ].
	^ left @ top extent: anExtent
]

{ #category : 'accessing' }
MRPointLabel >> dataPoint [

	^ dataPoint
]

{ #category : 'accessing' }
MRPointLabel >> distance: aNumber [
	"Keep me aNumber points away from my point when I am beside it (3 by default), such as half a marker more, so that I clear the marker."

	distance := aNumber
]

{ #category : 'layout' }
MRPointLabel >> placeIn: aContext [
	"Place me around my point, at the pixel position the data transform of my plot area gives it."

	self
		applyLayoutIn: (self boundsAround: (self parent dataTransform pointFor: dataPoint) extent: self measuredExtent)
		context: aContext
]

{ #category : 'initialization' }
MRPointLabel >> setDataPoint: aDataPoint position: aPosition [

	dataPoint := aDataPoint.
	textPosition := aPosition.
	distance := 3
]

{ #category : 'layout' }
MRPointLabel >> spacing [
	"Answer the space between my point and me when I am beside it, in pixels: my distance, in points."

	^ distance * MRPlotter pixelsPerPoint
]

{ #category : 'accessing' }
MRPointLabel >> textPosition [
	"Answer where I am written around my point, such as #topCenter (see MRPointLabel class>>positions)."

	^ textPosition
]
