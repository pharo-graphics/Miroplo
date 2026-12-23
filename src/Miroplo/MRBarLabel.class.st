"
I am the label of a bar of a `MRBarPlot`: its value, or a text given to its series (`MRBarSeries>>texts:`), written after the end of the bar or in its middle (matplotlib's `bar_label`, Plotly's `text`).

## Examples

```
MRBarLabel instanceAboveABar
```

## Design Rationale

- My `placement` is `#outside` for grouped bars, after the end of the bar on my `side` (`#up`, `#down`, `#left` or `#right`, from the orientation and the sign of the bar), at my `spacing`; it is `#inside` for stacked bars, centered in the segment, where I am hidden when I do not fit (`fits:in:`).
- My placement is computed from the pixel bounds of my bar (`boundsAround:extent:`) by the layout of the plot area, after the patches: I follow the bar when the chart is resized.
- `MRBarPlot` gives me a dark gray text outside, and inside a white or black text contrasting with the bar.
- I am a `BlElement`: my accessors must not take the names of its messages (`direction`, `padding`...), which its layouts send to me.

## Usage

1. `MRBarPlot>>newLabelOn:` creates me with `patch:text:placement:side:` for each bar when `MRBarPlot>>showValues` was sent; `MRChart>>rebuild` gives me to its `MRPlotArea` (`annotations:`), which shows me above the patches.
2. `MRPlotAreaLayout` measures me from my text and places me with `placeIn:`; the chart replaces me at each rebuild.
"
Class {
	#name : 'MRBarLabel',
	#superclass : 'MRText',
	#instVars : [
		'patch',
		'placement',
		'side'
	],
	#category : 'Miroplo-Bar',
	#package : 'Miroplo',
	#tag : 'Bar'
}

{ #category : 'instances' }
MRBarLabel class >> instanceAboveABar [
	"Answer the label of a bar of height 20, above it."

	<sampleInstance>
	^ self
		  patch: MRRectanglePatch new
		  text: '20'
		  placement: #outside
		  side: #up
]

{ #category : 'instance creation' }
MRBarLabel class >> patch: aPatch text: aStringOrText placement: aPlacement side: aSide [
	"Answer a label showing aStringOrText for the bar aPatch, #inside it or #outside after its end on aSide: #up, #down, #left or #right."

	^ self new
		  setPatch: aPatch placement: aPlacement side: aSide;
		  text: (aStringOrText asRopedText fontSize: 10);
		  yourself
]

{ #category : 'layout' }
MRBarLabel >> boundsAround: aRectangle extent: anExtent [
	"Answer my bounds for a bar with the pixel bounds aRectangle: centered in it when I am inside, else after its end on my side, at my spacing."

	| center |
	center := aRectangle center.
	placement = #inside ifTrue: [ ^ center - (anExtent / 2) extent: anExtent ].
	side = #up ifTrue: [ ^ center x - (anExtent x / 2) @ (aRectangle top - self spacing - anExtent y) extent: anExtent ].
	side = #down ifTrue: [ ^ center x - (anExtent x / 2) @ (aRectangle bottom + self spacing) extent: anExtent ].
	side = #right ifTrue: [ ^ aRectangle right + self spacing @ (center y - (anExtent y / 2)) extent: anExtent ].
	^ aRectangle left - self spacing - anExtent x @ (center y - (anExtent y / 2)) extent: anExtent
]

{ #category : 'layout' }
MRBarLabel >> fits: anExtent in: aRectangle [
	"Answer whether I can be shown with anExtent for a bar with the pixel bounds aRectangle: always outside it, inside only when the bar is large enough."

	placement = #inside ifFalse: [ ^ true ].
	^ anExtent x <= aRectangle width and: [ anExtent y <= aRectangle height ]
]

{ #category : 'accessing' }
MRBarLabel >> patch [

	^ patch
]

{ #category : 'layout' }
MRBarLabel >> placeIn: aContext [
	"Place me around my bar, as laid out by the plot area, and hide me when I do not fit."

	| extent |
	extent := self measuredExtent.
	self visibility: ((self fits: extent in: patch pixelBounds)
		 ifTrue: [ BlVisibility visible ]
		 ifFalse: [ BlVisibility hidden ]).
	self applyLayoutIn: (self boundsAround: patch pixelBounds extent: extent) context: aContext
]

{ #category : 'accessing' }
MRBarLabel >> placement [

	^ placement
]

{ #category : 'initialization' }
MRBarLabel >> setPatch: aPatch placement: aPlacement side: aSide [

	patch := aPatch.
	placement := aPlacement.
	side := aSide
]

{ #category : 'accessing' }
MRBarLabel >> side [
	"Answer the end of my bar I am on: #up, #down, #left or #right."

	^ side
]

{ #category : 'layout' }
MRBarLabel >> spacing [
	"Answer the space between my bar and me when I am outside it, in pixels: 3 points."

	^ 3 * MRPlotter pixelsPerPoint
]
