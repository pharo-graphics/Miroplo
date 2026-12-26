"
I am a stem plot of a `MRChart`. For each location I draw a vertical line (a stem) from a baseline to its head, and a marker on the head; a horizontal baseline joins the first and the last location. Messages style these parts: the line style messages of `TMRLineStyled` (`lineStyleDashed`, ...) the stems, `marker:` the markers (an `MRMarker`, `MRMarker circle` by default), and `baseLineStyleDashed`, ... or `hideBaseLine` the baseline.

## Examples

```
MRStemPlot examplePlotType.
MRStemPlot exampleStemPlot.
MRStemPlot exampleInteraction
```

## Design Rationale

- My parts are `stemLines` (one open `MRPolygonPatch` of two vertices per stem), `markerLine` (one `MRMarkerPatch` per head) and `baseLine` (one `MRPolygonPatch`, nil when hidden). They are drawn in that order, above the grid.
- I take the next color of the palette of my chart, as `MRLinePlot`: stems and markers are drawn in it, and the baseline in the fourth color of the palette, unless `color:`, `markerEdgeColor:` or `baseColor:` gives another. Markers take the color of the stems by default.
- The styles are chosen by messages, not by matplotlib format strings: nothing has to be parsed.
- `markerFaceColor:` sets the fill of the markers, the only part style the gallery changes; `Color transparent` gives hollow markers.

## Usage

1. `MRStemPlot class>>yValues:` (heads only, located from 0) and `MRStemPlot class>>xValues:yValues:` create me with my data (`setXValues:yValues:`), and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. My chart reads my `legendEntries`: a stem with its marker on a piece of baseline.

## Implementation Notes

- I have one slot and setter per option, hence many slots.

## Invariants and Assumptions

- `xValues` (the locations) and `yValues` (the heads) have the same size; `setXValues:yValues:` changes both at once.
"
Class {
	#name : 'MRStemPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'bottom',
		'markerFaceColor',
		'stemLines',
		'markerLine',
		'baseLine',
		'baseColor',
		'lineStyle',
		'marker',
		'baseLineStyle',
		'isHorizontal',
		'x',
		'y',
		'color',
		'markerEdgeColor',
		'lineWidth'
	],
	#category : 'Miroplo-Stem',
	#package : 'Miroplo',
	#tag : 'Stem'
}

{ #category : 'base examples' }
MRStemPlot class >> baseEightStems [
	"Eight stems at 0.5, 1.5, ... 7.5."

	<baseExample>
	^ MRStemPlot xValues: ((0 to: 7) collect: [ :each | each + 0.5 ]) yValues: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 )
]

{ #category : 'base examples' }
MRStemPlot class >> baseExpSine [
	"exp(sin(x)) at 41 locations between 0.1 and 2 pi."

	<baseExample>
	^ MRStemPlot xValues: MRStemPlot stemPlotLocations yValues: (MRStemPlot stemPlotLocations collect: [ :each | each sin exp ])
]

{ #category : 'examples' }
MRStemPlot class >> exampleInteraction [
	"Interaction handlers on stems: hover a stem or a marker to paint it red, click a marker to see its location and head."

	<example>
	| figure chart stems |
	figure := MRFigure new.
	chart := MRChart new.
	stems := chart addPlotter: self instanceStems.
	chart title: 'Click a marker'.
	stems
		whenPatch: BlMouseEnterEvent do: [ :event :patch |
			patch userData at: #border put: patch border.
			patch border: (BlBorder paint: (MRQualitativePalette set1 colorAt: 1) width: 3) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :patch | patch userData at: #border ifPresent: [ :border | patch border: border ] ];
		whenPatch: BlClickEvent do: [ :event :patch |
			(stems markerLine includes: patch) ifTrue: [
				chart title: ('stem {1}: head {2}' format: {
					 (stems xValues at: patch index).
					 ((stems yValues at: patch index) printShowingDecimalPlaces: 2) }) ] ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Stem interaction'
]

{ #category : 'examples' }
MRStemPlot class >> examplePlotType [
	"Reproduce the plot type stem(x, y)."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instancePlotType.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'stem(x, y)'
]

{ #category : 'examples' }
MRStemPlot class >> exampleStemPlot [
	"Reproduce the two figures of the gallery 'Stem plot' side by side: default stems, then grey stems with hollow diamonds on a baseline at 1.1."

	<example>
	| figure plain styled |
	figure := MRFigure rows: 1 columns: 2.
	plain := MRChart new.
	plain addPlotter: self instanceExpSine.
	styled := MRChart new.
	styled addPlotter: self instanceExpSineStyled.
	figure
		chartAtRow: 1 column: 1 put: plain;
		chartAtRow: 1 column: 2 put: styled.
	^ figure show: 'stem_plot'
]

{ #category : 'instances' }
MRStemPlot class >> instanceExpSine [
	"Gallery: Stem plot (stem_plot), first figure: exp(sin(x)) at 41 locations between 0.1 and 2 pi."

	<sampleInstance>
	^ self xValues: self stemPlotLocations yValues: (self stemPlotLocations collect: [ :each | each sin exp ])
]

{ #category : 'instances' }
MRStemPlot class >> instanceExpSineStyled [
	"Gallery: Stem plot (stem_plot), second figure: grey stems, white diamonds and the baseline at 1.1."

	<sampleInstance>
	| greys |
	greys := MRSequentialPalette greys: 9.
	^ self instanceExpSine
		  color: (greys colorAt: 6);
		  marker: MRMarker diamond;
		  bottom: 1.1;
		  markerFaceColor: (greys colorAt: 1);
		  yourself
]

{ #category : 'instances' }
MRStemPlot class >> instancePlotType [
	"Plot types: stem(x, y), eight stems."

	<sampleInstance>
	^ self xValues: ((0 to: 7) collect: [ :each | each + 0.5 ]) yValues: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 )
]

{ #category : 'instances' }
MRStemPlot class >> instanceStems [
	"Answer five stems going up and down from the baseline, located from 0."

	<sampleInstance>
	^ self yValues: #( 3 -1 4 -1 5 )
]

{ #category : 'description' }
MRStemPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stand the stems up from the baseline, or lay them along the x axis.'.
	(aBuilder number: #bottom:)
		default: 0;
		step: 0.5;
		showing: #( 0 1.1 );
		baseExample: self class >> #baseExpSine;
		help: 'Start the stems at this value, where the baseline lies.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the stems solid, with dashes, dots, or both.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0.5;
		maximum: 10;
		step: 0.5;
		showing: #( 1.5 4 );
		help: 'Set the width of the stems, in points.'.
	(aBuilder color: #color:)
		showing: {
			Color orange.
			Color gray };
		help:
			'Set the color of the stems and, by default, of their markers. Without it, the stems take the next color of the palette of their chart.'.
	(aBuilder choice: #marker)
		option: MRMarker circle send: #marker:;
		option: MRMarker square send: #marker:;
		option: MRMarker diamond send: #marker:;
		default: MRMarker circle;
		help: 'Draw a circle, a square or a diamond on each head.'.
	(aBuilder color: #markerFaceColor:)
		showing: { Color white };
		help: 'Fill the markers with another color than the stems.'.
	(aBuilder color: #markerEdgeColor:)
		showing: { Color black };
		help: 'Set the color of the edges of the markers, the color of the stems by default.'.
	(aBuilder choice: #baseLineStyle)
		option: #solid send: #baseLineStyleSolid;
		option: #dashed send: #baseLineStyleDashed;
		option: #dotted send: #baseLineStyleDotted;
		option: #none send: #hideBaseLine;
		default: #solid;
		help: 'Draw the baseline solid, with dashes or dots, or hide it.'.
	(aBuilder color: #baseColor:)
		showing: { Color black };
		help: 'Set the color of the baseline, the fourth color of the palette by default.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRStemPlot class >> stemPlotLocations [
	"Answer the 41 locations of the gallery stem plot, from 0.1 to 2 pi."

	^ self linspaceFrom: 0.1 to: 2 * Float pi count: 41
]

{ #category : 'instance creation' }
MRStemPlot class >> xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [
	"Answer a stem plot of the heads anotherCollectionOfNumbers at the locations aCollectionOfNumbers, of the same size. As MRLinePlot class>>xValues:yValues:."

	aCollectionOfNumbers size = anotherCollectionOfNumbers size ifFalse: [ ^ self error: 'x and y must be the same size' ].
	^ self new
		  setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'instance creation' }
MRStemPlot class >> yValues: aCollectionOfNumbers [
	"Answer a stem plot of the heads aCollectionOfNumbers, located at 0, 1, 2, ..., to be configured with marker:, lineStyleDashed, baseLineStyleDotted, hideBaseLine, bottom:, beHorizontal, ... (see `MRStemPlot`)."

	^ self new
		  setXValues: nil yValues: aCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing - style' }
MRStemPlot >> baseColor [

	^ baseColor
]

{ #category : 'accessing - style' }
MRStemPlot >> baseColor: aColor [
	"Set the color of the baseline, the fourth color of my palette by default."

	baseColor := aColor.
	self refresh
]

{ #category : 'accessing - results' }
MRStemPlot >> baseLine [
	"Answer my baseline patch, nil when hidden."

	^ baseLine
]

{ #category : 'accessing' }
MRStemPlot >> baseLineStyle [

	^ baseLineStyle
]

{ #category : 'options - base line' }
MRStemPlot >> baseLineStyleDashdot [
	"Draw the baseline with dashes and dots in turn."

	self setBaseLineStyle: #dashdot
]

{ #category : 'options - base line' }
MRStemPlot >> baseLineStyleDashed [
	"Draw the baseline with dashes."

	self setBaseLineStyle: #dashed
]

{ #category : 'options - base line' }
MRStemPlot >> baseLineStyleDotted [
	"Draw the baseline with dots."

	self setBaseLineStyle: #dotted
]

{ #category : 'options - base line' }
MRStemPlot >> baseLineStyleSolid [
	"Draw the baseline solid, the default."

	self setBaseLineStyle: #solid
]

{ #category : 'options' }
MRStemPlot >> beHorizontal [
	"Lay the stems along the x axis, going right from the baseline."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRStemPlot >> beVertical [
	"Stand the stems up from the baseline, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - options' }
MRStemPlot >> bottom [

	^ bottom
]

{ #category : 'accessing - options' }
MRStemPlot >> bottom: aNumber [
	"Set the value where the stems start and the baseline lies (0 by default)."

	bottom := aNumber.
	self refresh
]

{ #category : 'accessing - style' }
MRStemPlot >> color [

	^ color
]

{ #category : 'accessing - style' }
MRStemPlot >> color: aColor [
	"Set the color of my stems and, by default, of my markers. Without it, they take the next color of the palette of my chart. As MRLinePlot>>color:."

	color := aColor.
	self refresh
]

{ #category : 'private - computing' }
MRStemPlot >> compute [
	"Nothing to compute: my patches are built from my data and my options."

	
]

{ #category : 'private - style' }
MRStemPlot >> headColor [

	^ markerEdgeColor ifNil: [ self stemColor ] ifNotNil: [ self colorOf: markerEdgeColor ]
]

{ #category : 'options - base line' }
MRStemPlot >> hideBaseLine [
	"Draw no baseline."

	self setBaseLineStyle: #none
]

{ #category : 'initialization' }
MRStemPlot >> initialize [

	super initialize.
	lineStyle := #solid.
	lineWidth := MRLinePlot defaultLineWidth.
	marker := MRMarker circle.
	baseLineStyle := #solid.
	bottom := 0.
	isHorizontal := false.
	stemLines := #(  ).
	markerLine := #(  )
]

{ #category : 'private - style' }
MRStemPlot >> isBaseLineHidden [

	^ baseLineStyle = #none
]

{ #category : 'accessing - options' }
MRStemPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'axes' }
MRStemPlot >> legendEntries [
	"Answer my label with a stem and its marker on a piece of baseline."

	(label isNil or: [ markerLine isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'accessing' }
MRStemPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRStemPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRStemPlot >> lineWidth: aNumberOfPoints [
	"Set the width of my stems, in points. As MRLinePlot>>lineWidth:."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'accessing' }
MRStemPlot >> marker [

	^ marker
]

{ #category : 'accessing' }
MRStemPlot >> marker: aMarker [
	"Set the marker drawn on each head, such as MRMarker circle (the default)."

	self checkMarker: aMarker.
	marker := aMarker.
	self refresh
]

{ #category : 'accessing - style' }
MRStemPlot >> markerEdgeColor [

	^ markerEdgeColor
]

{ #category : 'accessing - style' }
MRStemPlot >> markerEdgeColor: aColor [
	"Set the color of the edges of my markers; by default it is the color of my stems. As MRLinePlot>>markerEdgeColor:."

	markerEdgeColor := aColor.
	self refresh
]

{ #category : 'accessing - style' }
MRStemPlot >> markerFaceColor [

	^ markerFaceColor
]

{ #category : 'accessing - style' }
MRStemPlot >> markerFaceColor: aColor [
	"Set the fill color of the markers; `Color transparent` gives hollow markers."

	markerFaceColor := aColor.
	self refresh
]

{ #category : 'accessing - results' }
MRStemPlot >> markerLine [
	"Answer my markers, one patch per head."

	^ markerLine
]

{ #category : 'private - computing' }
MRStemPlot >> newBaseLine [
	"Answer my baseline from my first to my last location, or nil when hidden or empty."

	| allLocations |
	allLocations := self xValues.
	(allLocations isEmpty or: [ self isBaseLineHidden ]) ifTrue: [ ^ nil ].
	^ self
		  newLineThrough: {
			  (allLocations min @ bottom).
			  (allLocations max @ bottom) }
		  color: (self colorOf: (baseColor ifNil: [ self paletteColorAt: 4 ]))
		  width: MRLinePlot defaultLineWidth
		  style: baseLineStyle
]

{ #category : 'private - computing' }
MRStemPlot >> newLineThrough: somePoints color: aColor width: aNumberOfPoints style: aLineStyle [
	"Answer an open line patch through somePoints, given as (location @ value)."

	| patch |
	patch := MRPolygonPatch new
		         plotter: self;
		         closed: false;
		         dataVertices: (somePoints collect: [ :each | self oriented: each ]);
		         yourself.
	patch
		background: Color transparent;
		border: (self strokeColor: aColor width: aNumberOfPoints style: aLineStyle).
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRStemPlot >> newMarkerAt: aPoint index: anIndex marker: aMarker color: aColor [
	"Answer the marker patch of the head anIndex, at aPoint given as (location @ value)."

	| patch |
	patch := MRMarkerPatch new
		         plotter: self;
		         index: anIndex;
		         dataPoint: (self oriented: aPoint);
		         area: MRLinePlot defaultMarkerSize squared;
		         marker: aMarker;
		         yourself.
	patch updateShape.
	self style: patch color: aColor.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRStemPlot >> newPatches [
	"Answer my stems, then my markers, then my baseline, in drawing order."

	| allLocations stemColor headColor |
	allLocations := self xValues.
	stemColor := self stemColor.
	headColor := self headColor.
	stemLines := allLocations with: (y ifNil: [ #(  ) ]) collect: [ :location :head |
		             self
			             newLineThrough: {
				             (location @ bottom).
				             (location @ head) }
			             color: stemColor
			             width: lineWidth
			             style: lineStyle ].
	markerLine := allLocations withIndexCollect: [ :location :index |
		              self
			              newMarkerAt: location @ (y at: index)
			              index: index
			              marker: marker
			              color: headColor ].
	baseLine := self newBaseLine.
	^ stemLines , markerLine , (baseLine ifNil: [ #(  ) ] ifNotNil: [ { baseLine } ])
]

{ #category : 'private - legend' }
MRStemPlot >> newSwatch [

	| width height swatch head side |
	width := 28.
	height := 14.
	swatch := BlElement new
		          extent: width @ height;
		          yourself.
	baseLine ifNotNil: [ swatch addChild: (self newSwatchLineFrom: 0 @ height to: width @ height border: baseLine border) ].
	swatch addChild: (self newSwatchLineFrom: width / 2 @ height to: width / 2 @ (height / 2) border: stemLines first border).
	head := MRMarkerPatch new
		        index: 1;
		        area: MRLinePlot defaultMarkerSize squared;
		        marker: marker;
		        yourself.
	head updateShape.
	self style: head color: self headColor.
	side := marker extentWithSide: head side.
	head
		extent: side;
		position: width / 2 @ (height / 2) - (side / 2).
	swatch addChild: head.
	^ swatch
]

{ #category : 'private - legend' }
MRStemPlot >> newSwatchLineFrom: aPoint to: anotherPoint border: aBorder [

	^ BlElement new
		  geometry: (BlLineGeometry from: aPoint to: anotherPoint);
		  border: aBorder;
		  extent: (aPoint max: anotherPoint);
		  yourself
]

{ #category : 'private - computing' }
MRStemPlot >> oriented: aPoint [
	"Answer aPoint, given as (location @ value), in data coordinates: swapped for horizontal stems."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRStemPlot >> setBaseLineStyle: aSymbol [

	baseLineStyle := aSymbol.
	self refresh
]

{ #category : 'private - style' }
MRStemPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'initialization' }
MRStemPlot >> setXValues: aCollectionOrNil yValues: anotherCollection [
	"Set the locations of the stems and their heads at once. Without locations (nil), the stems are located at 0, 1, 2, ..."

	(aCollectionOrNil isNotNil and: [ aCollectionOrNil size ~= anotherCollection size ]) ifTrue: [
		^ self error: ('x and y have different sizes: {1} and {2}' format: {
			   aCollectionOrNil size.
			   anotherCollection size }) ].
	x := aCollectionOrNil ifNotNil: [ aCollectionOrNil asArray ].
	y := anotherCollection asArray.
	self refresh
]

{ #category : 'private - style' }
MRStemPlot >> stemColor [

	^ self colorOf: (color ifNil: [ defaultColors first ])
]

{ #category : 'accessing - results' }
MRStemPlot >> stemLines [
	"Answer my stems, one line patch per head."

	^ stemLines
]

{ #category : 'private - style' }
MRStemPlot >> style: aMarkerPatch color: aColor [
	"Give aMarkerPatch the colors of my markers: filled with my marker face color or aColor, outlined with aColor; unfilled markers ('x', '+') are only outlined."

	| marker |
	marker := aMarkerPatch marker.
	aMarkerPatch background: (marker isFilled
		 ifTrue: [ markerFaceColor ifNil: [ aColor ] ifNotNil: [ self paintOf: markerFaceColor ] ]
		 ifFalse: [ Color transparent ]).
	marker isText ifTrue: [ aMarkerPatch paintText: aColor ].
	aMarkerPatch border: (marker isText
		 ifTrue: [ BlBorder empty ]
		 ifFalse: [ BlBorder paint: aColor width: MRLinePlot defaultMarkerEdgeWidth * self class pixelsPerPoint ])
]

{ #category : 'accessing - data' }
MRStemPlot >> xValues [
	"Answer the locations of my stems: as given, or 0, 1, 2, ... when only the y values were given."

	y ifNil: [ ^ #(  ) ].
	^ x ifNil: [ (0 to: y size - 1) asArray ]
]

{ #category : 'accessing - data' }
MRStemPlot >> yValues [
	"Answer the heads of my stems."

	^ y
]
