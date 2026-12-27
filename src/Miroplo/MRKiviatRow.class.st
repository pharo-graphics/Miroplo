"
I am one row of a `MRKiviatPlot`: a value on each axis of its kiviat, shown by a polygon and, after `showMarkers`, by a dot on each value.

## Examples

```
MRKiviatRow instanceMaterial
```

## Design Rationale

- I am a part of my plot, as a `MRBarSeries` is of a `MRBarPlot`, not a plotter: a kiviat is never drawn from one row, and my plot is the one plotter its kiviat holds. My plot creates and places my patches; I only know my values and how they look.
- I do not know the scales: my kiviat turns my values into the corners of my polygon (`MRKiviat>>pointsFor:`), again at each rebuild because another row may change the limits.
- My outline and my dots have my color, and my fill the same one made transparent by the alpha of my plot (0.25 by default), so that the rows below me stay visible. `displayedAsOutlines` leaves my outline only.

## Usage

1. `MRKiviatPlot>>addRow:` creates me, through `MRKiviat>>addRow:` and `MRKiviat>>addRows:`, and answers me to be configured (`label:`, `color:`, `showMarkers`, ...).
2. Without a color of my own, I take the one of my place in the palette of my kiviat.
3. Each setting asks my plot to refresh; my plot asks me for my patches (`newPatchesAt:`) and moves them at each rebuild (`place`).
"
Class {
	#name : 'MRKiviatRow',
	#superclass : 'Object',
	#traits : 'TMRDescribed + TMRLineStyled',
	#classTraits : 'TMRDescribed classTrait + TMRLineStyled classTrait',
	#instVars : [
		'plot',
		'values',
		'label',
		'color',
		'isFilled',
		'lineWidth',
		'lineStyle',
		'showsMarkers',
		'markerSize',
		'polygonPatch',
		'markerPatches',
		'alpha'
	],
	#category : 'Miroplo-Kiviat',
	#package : 'Miroplo',
	#tag : 'Kiviat'
}

{ #category : 'description' }
MRKiviatRow class >> defaultBaseExample [
	"My parameters are shown on the rows of a kiviat plot."

	^ MRKiviatPlot defaultBaseExample
]

{ #category : 'instances' }
MRKiviatRow class >> instanceMaterial [
	"Answer a row of five values, with a dot on each one, in a kiviat."

	<sampleInstance>
	| kiviat |
	kiviat := MRKiviat new.
	^ (kiviat addRow: #( 1 5 2 2 3 ))
		  showMarkers;
		  yourself
]

{ #category : 'description' }
MRKiviatRow class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for the rows of kiviats."

	(aBuilder choice: #display)
		option: #areas send: #displayedAsAreas;
		option: #outlines send: #displayedAsOutlines;
		default: #areas;
		help: 'Fill the polygon of the row with its color made transparent, or draw only its outline.'.
	(aBuilder choice: #markers)
		option: #hidden send: #hideMarkers;
		option: #shown send: #showMarkers;
		default: #hidden;
		help: 'Show a dot on each value of the row, or not.'.
	(aBuilder number: #markerSize:)
		default: 6;
		minimum: 1;
		maximum: 20;
		step: 1;
		showing: #( 10 );
		help: 'Set the diameter of the dots, in points.'.
	(aBuilder color: #color:)
		showing: { Color red };
		help: 'Draw the outline, the dots and the fill of the row in this color.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 4 );
		help: 'Set the width of the outline, in points.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the outline solid, with dashes, dots, or both.'.
	(aBuilder number: #alpha:)
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 1 );
		help: 'Set the opacity of the fill of the row; without it, the row takes the one of its plot.'
]

{ #category : 'accessing' }
MRKiviatRow >> alpha [

	^ alpha
]

{ #category : 'accessing' }
MRKiviatRow >> alpha: aNumber [
	"Set the opacity of my fill, between 0 and 1."

	alpha := aNumber.
	self refresh
]

{ #category : 'options' }
MRKiviatRow >> alphaOfPlot [
	"Take the opacity of my plot for my fill (0.25 by default), the default."

	alpha := nil.
	self refresh
]

{ #category : 'accessing' }
MRKiviatRow >> color [

	^ color
]

{ #category : 'accessing' }
MRKiviatRow >> color: aColor [
	"Set the color of my outline, markers and fill."

	color := aColor.
	self refresh
]

{ #category : 'computing' }
MRKiviatRow >> colorOf: aColor [
	"Answer aColor made transparent by my alpha, or by the one of my plot when I have none."

	alpha ifNil: [ ^ plot colorOf: aColor ].
	^ aColor isTransparent
		  ifTrue: [ aColor ]
		  ifFalse: [ aColor alpha: alpha ]
]

{ #category : 'computing' }
MRKiviatRow >> dataPoints [
	"Answer my corners: the angle of each axis @ the fraction of the radius of my value on it. I have none while my plot is in no kiviat."

	^ plot chart ifNil: [ #(  ) ] ifNotNil: [ :kiviat | kiviat pointsFor: values ]
]

{ #category : 'options' }
MRKiviatRow >> displayedAsAreas [
	"Fill my polygon with my color made transparent by the alpha of my plot, the default."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRKiviatRow >> displayedAsOutlines [
	"Draw only the outline of my polygon."

	isFilled := false.
	self refresh
]

{ #category : 'options' }
MRKiviatRow >> hideMarkers [
	"Show no dot on my values, the default."

	showsMarkers := false.
	self refresh
]

{ #category : 'initialization' }
MRKiviatRow >> initialize [

	super initialize.
	values := #(  ).
	isFilled := true.
	lineWidth := 1.5.
	lineStyle := #solid.
	showsMarkers := false.
	markerSize := 6.
	markerPatches := #(  )
]

{ #category : 'accessing' }
MRKiviatRow >> isFilled [

	^ isFilled
]

{ #category : 'accessing' }
MRKiviatRow >> label [

	^ label
]

{ #category : 'accessing' }
MRKiviatRow >> label: aString [
	"Set the name of my legend entry; without one I have no entry."

	label := aString.
	self refresh
]

{ #category : 'computing' }
MRKiviatRow >> legendEntry [
	"Answer my label -> a swatch painted as my polygon."

	| swatch |
	swatch := BlElement new
		          extent: 20 @ 10;
		          yourself.
	self paint: swatch.
	^ label asString -> swatch
]

{ #category : 'accessing' }
MRKiviatRow >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing' }
MRKiviatRow >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRKiviatRow >> lineWidth: aNumber [
	"Set the width of my outline in points (1.5 by default)."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'accessing' }
MRKiviatRow >> markerPatches [

	^ markerPatches
]

{ #category : 'accessing' }
MRKiviatRow >> markerSize [

	^ markerSize
]

{ #category : 'accessing' }
MRKiviatRow >> markerSize: aNumber [
	"Set the diameter of my dots in points (6 by default)."

	markerSize := aNumber.
	self refresh
]

{ #category : 'computing' }
MRKiviatRow >> newMarkerAt: aPoint index: anIndex dataset: aDatasetIndex [

	| patch |
	patch := MRMarkerPatch new
		         plotter: plot;
		         dataset: aDatasetIndex;
		         index: anIndex;
		         dataPoint: aPoint;
		         area: markerSize squared;
		         marker: MRMarker circle;
		         yourself.
	patch
		updateShape;
		background: self shownColor.
	^ patch
]

{ #category : 'computing' }
MRKiviatRow >> newPatchesAt: anIndex [
	"Answer my polygon and my dots, as the dataset anIndex of my plot."

	| points |
	points := self dataPoints.
	polygonPatch := self newPolygonThrough: points at: anIndex.
	markerPatches := showsMarkers
		                 ifTrue: [ points withIndexCollect: [ :each :index | self newMarkerAt: each index: index dataset: anIndex ] ]
		                 ifFalse: [ #(  ) ].
	^ { polygonPatch } , markerPatches
]

{ #category : 'computing' }
MRKiviatRow >> newPolygonThrough: aCollectionOfPoints at: anIndex [

	| patch |
	patch := MRPolygonPatch new
		         plotter: plot;
		         dataset: anIndex;
		         dataVertices: aCollectionOfPoints;
		         yourself.
	self paint: patch.
	^ patch
]

{ #category : 'computing' }
MRKiviatRow >> paint: anElement [
	"Give anElement my outline and my fill."

	anElement
		background: (isFilled
			 ifTrue: [ self colorOf: self shownColor ]
			 ifFalse: [ Color transparent ]);
		border: (plot strokeColor: self shownColor width: lineWidth style: lineStyle)
]

{ #category : 'options' }
MRKiviatRow >> paletteColor [
	"Take the color of my place in the palette of my kiviat, the default."

	color := nil.
	self refresh
]

{ #category : 'computing' }
MRKiviatRow >> place [
	"Move my patches to where the axes of my kiviat now show my values."

	| points |
	points := self dataPoints.
	polygonPatch ifNotNil: [ polygonPatch dataVertices: points ].
	markerPatches withIndexDo: [ :each :index | each dataPoint: (points at: index) ]
]

{ #category : 'accessing' }
MRKiviatRow >> plot [

	^ plot
]

{ #category : 'accessing' }
MRKiviatRow >> polygonPatch [

	^ polygonPatch
]

{ #category : 'private' }
MRKiviatRow >> refresh [

	plot ifNotNil: [ plot refresh ]
]

{ #category : 'private' }
MRKiviatRow >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'private' }
MRKiviatRow >> setPlot: aKiviatPlot [

	plot := aKiviatPlot
]

{ #category : 'options' }
MRKiviatRow >> showMarkers [
	"Show a dot on each of my values."

	showsMarkers := true.
	self refresh
]

{ #category : 'accessing' }
MRKiviatRow >> shownColor [
	"Answer my color, or the one of my place in the palette of my kiviat."

	^ color ifNil: [ plot defaultColorAt: (plot rows indexOf: self) ]
]

{ #category : 'accessing' }
MRKiviatRow >> showsMarkers [

	^ showsMarkers
]

{ #category : 'accessing' }
MRKiviatRow >> values [

	^ values
]

{ #category : 'accessing' }
MRKiviatRow >> values: aCollectionOfNumbers [
	"Set my values, one per axis of my kiviat."

	plot ifNotNil: [ plot checkValues: aCollectionOfNumbers ].
	values := aCollectionOfNumbers asArray.
	self refresh
]
