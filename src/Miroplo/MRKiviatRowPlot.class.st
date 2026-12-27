"
I am one row of a `MRKiviat`: a value on each of its axes, shown by a polygon and, after `showMarkers`, by a dot on each value.

## Examples

```
MRKiviatRowPlot instanceMaterial.
MRKiviat exampleRestaurants
```

## Design Rationale

- I do not know the scales: my kiviat turns my values into the points of my patches (`MRKiviat>>pointsFor:`), again at each rebuild because another row may change the limits.
- My outline and my dots have my color and my fill the same one made transparent by `alpha:` (0.25 by default), so that the rows below me stay visible. `displayedAsOutlines` leaves my outline only.

## Usage

1. `MRKiviat>>addRow:` and `MRKiviat>>addRows:` create me and add me to the kiviat, which gives me the next color of its palette; see `MRPlotter` for the rest of the life cycle.
2. `MRKiviat>>rebuild` sends me `place`.
3. My base examples answer a whole `MRKiviat`: the Studio shows the parameters of the kiviat (`MRKiviat class>>parametersOn:`) for the chart, and mine for its first row.
"
Class {
	#name : 'MRKiviatRowPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'values',
		'color',
		'lineWidth',
		'markerSize',
		'polygonPatch',
		'markerPatches',
		'lineStyle',
		'showsMarkers',
		'isFilled'
	],
	#category : 'Miroplo-Kiviat',
	#package : 'Miroplo',
	#tag : 'Kiviat'
}

{ #category : 'examples' }
MRKiviatRowPlot class >> baseCars [
	"Two cars on five axes, each axis with its own limits, the production on a log scale."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	MRKiviat showCarsIn: kiviat.
	^ kiviat
]

{ #category : 'examples' }
MRKiviatRowPlot class >> baseChemistry [
	"Five factors and their shares in nine chemicals: spiky rows, most values near 0, on a shaded circular frame as in Roassal."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	MRKiviat showShadedFactors: MRKiviat factorProfiles first value in: kiviat.
	^ kiviat
		  title: 'Basecase';
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatRowPlot class >> baseRestaurants [
	"Three restaurants rated from 1 to 5, as outlines with dots, in a circular kiviat."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
		beCircular;
		limits: #( 0 5 ).
	#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
		with: (kiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
		do: [ :label :row |
			row
				label: label;
				displayedAsOutlines;
				showMarkers ].
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatRowPlot class >> baseShadedRestaurants [
	"The restaurants on a shaded frame, as Roassal draws its kiviats: a pale background color, white rings and spokes, no edge."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
		beCircular;
		limits: #( 0 5 );
		backgroundColor: (Color r: 0.89 g: 0.91 b: 0.96);
		gridColor: Color white;
		hideFrame.
	#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
		with: (kiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
		do: [ :label :row |
			row
				label: label;
				displayedAsOutlines;
				showMarkers ].
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'examples' }
MRKiviatRowPlot class >> baseTwoProfiles [
	"Two profiles on six skills, filled, on the same scale from 0 to 10."

	<baseExample>
	| kiviat |
	kiviat := MRKiviat new.
	kiviat
		axisNames: #( 'Speed' 'Strength' 'Stamina' 'Agility' 'Technique' 'Vision' );
		limits: #( 0 10 ).
	(kiviat addRow: #( 8 4 6 9 7 5 )) label: 'Winger'.
	(kiviat addRow: #( 5 9 8 4 6 7 )) label: 'Defender'.
	^ kiviat
		  legend;
		  yourself
]

{ #category : 'instances' }
MRKiviatRowPlot class >> instanceMaterial [
	"Answer a row of five values, with a dot on each one."

	<sampleInstance>
	^ self new
		  values: #( 1 5 2 2 3 );
		  showMarkers;
		  yourself
]

{ #category : 'description' }
MRKiviatRowPlot class >> parametersOn: aBuilder [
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
	super parametersOn: aBuilder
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

{ #category : 'options' }
MRKiviatRowPlot >> displayedAsAreas [
	"Fill my polygon with my color made transparent by alpha:, the default."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRKiviatRowPlot >> displayedAsOutlines [
	"Draw only the outline of my polygon."

	isFilled := false.
	self refresh
]

{ #category : 'options' }
MRKiviatRowPlot >> hideMarkers [
	"Show no dot on my values, the default."

	showsMarkers := false.
	self refresh
]

{ #category : 'initialization' }
MRKiviatRowPlot >> initialize [

	super initialize.
	values := #(  ).
	alpha := 0.25.
	isFilled := true.
	lineWidth := 1.5.
	lineStyle := #solid.
	showsMarkers := false.
	markerSize := 6.
	markerPatches := #(  )
]

{ #category : 'accessing' }
MRKiviatRowPlot >> isFilled [

	^ isFilled
]

{ #category : 'axes' }
MRKiviatRowPlot >> legendEntries [
	"Answer my label with a swatch painted as my polygon, or nothing without a label."

	label ifNil: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'accessing' }
MRKiviatRowPlot >> lineStyle [

	^ lineStyle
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
	markerPatches := showsMarkers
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
	"Answer the rectangle of my legend entry, outlined and filled as my polygon."

	| swatch |
	swatch := BlElement new
		          extent: 20 @ 10;
		          yourself.
	self paint: swatch.
	^ swatch
]

{ #category : 'private - computing' }
MRKiviatRowPlot >> paint: anElement [
	"Give anElement my outline and my fill."

	anElement
		background: (isFilled
			 ifTrue: [ self colorOf: self shownColor ]
			 ifFalse: [ Color transparent ]);
		border: (self strokeColor: self shownColor width: lineWidth style: lineStyle)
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

{ #category : 'private - style' }
MRKiviatRowPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'options' }
MRKiviatRowPlot >> showMarkers [
	"Show a dot on each of my values."

	showsMarkers := true.
	self refresh
]

{ #category : 'private - style' }
MRKiviatRowPlot >> shownColor [

	^ color ifNil: [ defaultColors first ]
]

{ #category : 'accessing' }
MRKiviatRowPlot >> showsMarkers [

	^ showsMarkers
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
