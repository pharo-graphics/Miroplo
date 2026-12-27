"
I am the root of the charts in polar coordinates: the x of the data is an angle in radians, its y a radius, and my plot area is a disk. I hold what they share; each subclass draws its own axes.

## Examples

```
MRPolarChart examplePolarPlotters.
MRKiviat exampleRestaurants.
MRPieChart examplePieFeatures
```

## Design Rationale

- Polar coordinates are a coordinate system, not a way of drawing data, so they are charts, not plotters (see `MRChart`): the plotters build their patches in data coordinates and only my transform (`MRPolarTransform`) knows that x is an angle and y a radius. The same plotter draws in all my subclasses: polar bars in a pie chart, a pie in a polar chart.
- My subclasses share the geometry and differ by their axes, which is why I exist:
  - `MRPolarChart` labels the angles in degrees around the disk and the radii on its rings;
  - `MRKiviat` has one radial axis per variable, each with its own scale;
  - `MRPieChart` shows no axis at all.
  Before me, the kiviat inherited the degree ticks of `MRPolarChart` only to replace them, and a pie chart would have had to turn them all off.
- I hold the transform, where the angle 0 is (`startAngle:`) and the direction of the angles (`clockwise`, `counterclockwise`), the disk and its bounds (`computePlotBoundsIn:`), the place of my title and of my legend, which is my child because my round plot area would clip it, and the classes of my ticks and grid lines (`MRPolarTick`, `MRPolarGridLine`).
- My disk leaves room for the labels around it (`labelsAroundTheDisk`): the labels of the angles by default, the labels of the wedges in a `MRPieChart`.

## Usage

1. `MRFigure>>rows:columns:chartClass:` creates one of my subclasses; they can also be shown alone. I am abstract.
2. `MRChartLayout` asks me `computePlotBoundsIn:`: I take the largest disk that leaves room for my labels and my title.

## Invariants and Assumptions

- My plot area is square.
"
Class {
	#name : 'MRAbstractPolarChart',
	#superclass : 'MRChart',
	#instVars : [
		'radialLabelAngle',
		'legendElement'
	],
	#category : 'Miroplo-Polar',
	#package : 'Miroplo',
	#tag : 'Polar'
}

{ #category : 'layout' }
MRAbstractPolarChart >> angleTicks [

	^ ticks select: [ :each | each axis = #x ]
]

{ #category : 'private - building' }
MRAbstractPolarChart >> autoScale: anAxis [
	"Answer a full turn for the angles; my subclasses choose the radii."

	anAxis = #x ifTrue: [
		^ {
			  0.
			  Float twoPi } ].
	^ super autoScale: anAxis
]

{ #category : 'options' }
MRAbstractPolarChart >> clockwise [
	"Make my angles grow clockwise, as on a compass or a clock."

	transform counterClock: false.
	self rebuild
]

{ #category : 'layout' }
MRAbstractPolarChart >> computePlotBoundsIn: anExtent [
	"Compute the largest square whose circle leaves room for the labels around it (labelsAroundTheDisk), for my title at the top and for my color bars on the right. My labels, title and color bars must be measured."

	| top area radius |
	top := self title isEmpty
		       ifTrue: [ 6 ]
		       ifFalse: [ titleElement measuredExtent y + 10 ].
	area := 6 @ top corner: anExtent - 6 - (self colorBarsWidth @ 0).
	radius := self labelsAroundTheDisk
		          inject: (area width min: area height) / 2
		          into: [ :min :each | min min: (each maxRadiusIn: area extent with: transform) ].
	radius := radius max: 1.
	self plotBounds: (area center - radius asPoint extent: radius asPoint * 2)
]

{ #category : 'options' }
MRAbstractPolarChart >> counterclockwise [
	"Make my angles grow counterclockwise, the default."

	transform counterClock: true.
	self rebuild
]

{ #category : 'initialization' }
MRAbstractPolarChart >> initialize [

	super initialize.
	plotArea geometry: BlCircleGeometry new
]

{ #category : 'initialization' }
MRAbstractPolarChart >> initializeSettings [

	super initializeSettings.
	radialLabelAngle := 22.5
]

{ #category : 'accessing' }
MRAbstractPolarChart >> isCounterclockwise [
	"Answer whether my angles grow counterclockwise."

	^ transform counterClock
]

{ #category : 'layout' }
MRAbstractPolarChart >> labelsAroundTheDisk [
	"Answer the measured labels my disk must leave room for, each answering maxRadiusIn:with:: the labels of my angles."

	^ self angleTicks
]

{ #category : 'layout' }
MRAbstractPolarChart >> layoutLegendContext: aBlElementBoundsUpdater [
	"Place my legend in my upper right corner."

	legendElement ifNotNil: [ :legend |
		legend
			applyLayoutIn: (self measuredExtent x - legend measuredExtent x - 6 @ 6 extent: legend measuredExtent)
			context: aBlElementBoundsUpdater ]
]

{ #category : 'accessing' }
MRAbstractPolarChart >> legendElement [

	^ legendElement
]

{ #category : 'private - building' }
MRAbstractPolarChart >> newGridLineFor: aTick [

	^ MRPolarGridLine axis: aTick axis location: aTick location
]

{ #category : 'private - building' }
MRAbstractPolarChart >> newTickOn: anAxis location: aNumber text: aString [

	^ MRPolarTick axis: anAxis location: aNumber text: aString
]

{ #category : 'private - building' }
MRAbstractPolarChart >> newTransform [

	^ MRPolarTransform new
]

{ #category : 'accessing' }
MRAbstractPolarChart >> radialLabelAngle [

	^ radialLabelAngle
]

{ #category : 'accessing' }
MRAbstractPolarChart >> radialLabelAngle: aNumber [
	"Set the direction along which the radii are labeled, in degrees, counterclockwise from the right (22.5 by default)."

	radialLabelAngle := aNumber.
	self rebuild
]

{ #category : 'private - building' }
MRAbstractPolarChart >> showLegend: aLegendOrNil [
	"Show aLegendOrNil instead of my current legend, outside my round plot area, which would clip it."

	legendElement ifNotNil: [ :legend | self removeChild: legend ].
	legendElement := aLegendOrNil.
	aLegendOrNil ifNotNil: [ :legend | self addChild: legend ]
]

{ #category : 'accessing' }
MRAbstractPolarChart >> startAngle [

	^ transform startAngle
]

{ #category : 'accessing' }
MRAbstractPolarChart >> startAngle: aNumber [
	"Set where the angle 0 is, in degrees, counterclockwise from the right: 90 puts it at the top."

	transform startAngle: aNumber.
	self rebuild
]

{ #category : 'layout' }
MRAbstractPolarChart >> titleBottom [
	"Answer the y below my title, above the labels of the angles."

	^ plotBounds top - 10 - (self angleTicks inject: 0 into: [ :max :each | max max: each label measuredExtent y ])
]
