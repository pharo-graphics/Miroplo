"
I am one row of a `MRKiviat`: a value on each of its axes, shown by a polygon and, after `showMarkers: true`, by a dot on each value.

## Examples

```
MRKiviatRowPlot instanceMaterial
```

## Design Rationale

- I do not know the scales: my kiviat turns my values into the points of my patches (`MRKiviat>>pointsFor:`), again at each rebuild because another row may change the limits.
- My outline and my dots have my color and my fill the same one made transparent by `alpha:` (0.25 by default), so that the rows below me stay visible. `fill: false` leaves my outline only.

## Usage

1. `MRKiviat>>addRow:` and `MRKiviat>>addRows:` create me and add me to the kiviat, which gives me the next color of its palette; see `MRPlotter` for the rest of the life cycle.
2. `MRKiviat>>rebuild` sends me `place`.
"
Class {
	#name : 'MRKiviatRowPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'values',
		'color',
		'fill',
		'lineWidth',
		'showMarkers',
		'markerSize',
		'polygonPatch',
		'markerPatches'
	],
	#category : 'Miroplo-Kiviat',
	#package : 'Miroplo',
	#tag : 'Kiviat'
}

{ #category : 'instances' }
MRKiviatRowPlot class >> instanceMaterial [
	"Answer a row of five values, with a dot on each one."

	<sampleInstance>
	^ self new
		  values: #( 1 5 2 2 3 );
		  showMarkers: true;
		  yourself
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> color [

	^ color
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> color: aColorOrNil [
	"Set the color of my outline, markers and fill; nil takes the one given by the palette of my kiviat. The fill is made transparent by alpha:."

	color := aColorOrNil.
	self refresh
]

{ #category : 'private - computing' }
MRKiviatRowPlot >> compute [
	"Nothing to compute: the axes of my kiviat place my values (see place)."

	
]

{ #category : 'private - computing' }
MRKiviatRowPlot >> dataPoints [
	"Answer my corners: the angle of each axis @ the fraction of the radius of my value on it. I have none while I am in no kiviat."

	^ chart ifNil: [ #(  ) ] ifNotNil: [ chart pointsFor: values ]
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> fill [

	^ fill
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> fill: aBoolean [
	"Set whether I am filled (the default) or only outlined."

	fill := aBoolean.
	self refresh
]

{ #category : 'initialization' }
MRKiviatRowPlot >> initialize [

	super initialize.
	values := #(  ).
	alpha := 0.25.
	fill := true.
	lineWidth := 1.5.
	showMarkers := false.
	markerSize := 6.
	markerPatches := #(  )
]

{ #category : 'axes' }
MRKiviatRowPlot >> legendEntries [

	label ifNil: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> lineWidth: aNumber [
	"Set the width of my outline in points (1.5 by default)."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'inspector extensions' }
MRKiviatRowPlot >> liveElement [
	"Answer the figure showing me. When I have no kiviat yet, I am added to the one of a new figure."

	| figure |
	chart ifNotNil: [ ^ chart liveElement ].
	figure := MRFigure rows: 1 columns: 1 chartClass: MRKiviat.
	figure charts first addKiviatRow: self.
	^ figure
]

{ #category : 'accessing' }
MRKiviatRowPlot >> markerPatches [

	^ markerPatches
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> markerSize [

	^ markerSize
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> markerSize: aNumber [
	"Set the diameter of my dots in points (6 by default)."

	markerSize := aNumber.
	self refresh
]

{ #category : 'private - computing' }
MRKiviatRowPlot >> newMarkerAt: aPoint index: anIndex [

	| patch |
	patch := MRMarkerPatch new
		         plotter: self;
		         dataset: 1;
		         index: anIndex;
		         dataPoint: aPoint;
		         area: markerSize squared;
		         marker: MRMarker circle;
		         yourself.
	patch
		updateShape;
		background: self shownColor.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRKiviatRowPlot >> newPatches [

	| points |
	points := self dataPoints.
	polygonPatch := self newPolygonThrough: points.
	markerPatches := showMarkers
		                 ifTrue: [ points withIndexCollect: [ :each :index | self newMarkerAt: each index: index ] ]
		                 ifFalse: [ #(  ) ].
	^ { polygonPatch } , markerPatches
]

{ #category : 'private - computing' }
MRKiviatRowPlot >> newPolygonThrough: aCollectionOfPoints [

	| patch |
	patch := MRPolygonPatch new
		         plotter: self;
		         dataset: 1;
		         dataVertices: aCollectionOfPoints;
		         yourself.
	self paint: patch.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'axes' }
MRKiviatRowPlot >> newSwatch [

	| swatch |
	swatch := BlElement new
		          extent: 20 @ 10;
		          yourself.
	self paint: swatch.
	^ swatch
]

{ #category : 'private - style' }
MRKiviatRowPlot >> paint: anElement [
	"Give anElement my outline and my fill."

	anElement
		background: (fill
			 ifTrue: [ self colorOf: self shownColor ]
			 ifFalse: [ Color transparent ]);
		border: (self strokeColor: self shownColor width: lineWidth style: #solid)
]

{ #category : 'axes' }
MRKiviatRowPlot >> place [
	"Move my patches to where the axes of my kiviat now show my values."

	| points |
	points := self dataPoints.
	polygonPatch dataVertices: points.
	markerPatches withIndexDo: [ :each :index | each dataPoint: (points at: index) ]
]

{ #category : 'accessing' }
MRKiviatRowPlot >> polygonPatch [

	^ polygonPatch
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> showMarkers [

	^ showMarkers
]

{ #category : 'accessing - style' }
MRKiviatRowPlot >> showMarkers: aBoolean [
	"Set whether a dot is shown on each of my values (false by default)."

	showMarkers := aBoolean.
	self refresh
]

{ #category : 'private - style' }
MRKiviatRowPlot >> shownColor [

	^ color ifNil: [ defaultColors first ]
]

{ #category : 'accessing - data' }
MRKiviatRowPlot >> values [

	^ values
]

{ #category : 'accessing - data' }
MRKiviatRowPlot >> values: aCollectionOfNumbers [
	"Set my values, one per axis."

	chart ifNotNil: [ chart checkValues: aCollectionOfNumbers ].
	values := aCollectionOfNumbers asArray.
	self refresh
]
