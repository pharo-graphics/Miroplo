"
I am a stem plot of a `MRChart`. For each location I draw a vertical line (a stem) from a baseline to its head, and a marker on the head; a horizontal baseline joins the first and the last location. Three format strings style these parts: `lineFormat:` the stems, `markerFormat:` the markers and `baseFormat:` the baseline.

## Examples

```
MRStemPlot examplePlotType.
MRStemPlot exampleStemPlot.
MRStemPlot exampleInteraction
```

## Design Rationale

- My parts are `stemLines` (one open `MRPolygonPatch` of two vertices per stem), `markerLine` (one `MRMarkerPatch` per head) and `baseLine` (one `MRPolygonPatch`, nil when hidden). They are drawn in that order, above the grid, as lines.
- I take no color of the palette in turn (`colorCount` is 0): stems and markers are drawn in its first color and the baseline in its fourth, unless `lineColor:`, `markerColor:` or `baseColor:` gives another. Markers take the color of the stems by default.
- The formats are read by `MRLine class>>formatPartsOf:`, so they accept what `MRLine>>format:` accepts; a blank base format (' ') hides the baseline.
- `markerFaceColor:` sets the fill of the markers, the only part style the gallery changes; `Color transparent` gives hollow markers.

## Usage

1. `MRStemPlot class>>stem:` (heads only, located from 0) and `MRStemPlot class>>stemLocations:heads:` create me with my data (`locations:heads:`), and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. My chart reads `isAboveGrid` (true) and my `legendEntries`: a stem with its marker on a piece of baseline.

## Implementation Notes

- The line style of the marker format is ignored: I never join the markers with a line, even with a format such as 'o-'.
- A marker in the line or base format is ignored.
- I have one slot and setter per option, hence many slots.

## Invariants and Assumptions

- `locations` and `heads` have the same size; `locations:heads:` changes both at once.
"
Class {
	#name : 'MRStemPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'heads',
		'lineFormat',
		'markerFormat',
		'baseFormat',
		'bottom',
		'orientation',
		'markerFaceColor',
		'stemLines',
		'markerLine',
		'baseLine',
		'locations',
		'lineColor',
		'markerColor',
		'baseColor'
	],
	#category : 'Miroplo-Stem',
	#package : 'Miroplo',
	#tag : 'Stem'
}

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
					 (stems locations at: patch index).
					 ((stems heads at: patch index) printShowingDecimalPlaces: 2) }) ] ].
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
	^ self stemLocations: self stemPlotLocations heads: (self stemPlotLocations collect: [ :each | each sin exp ])
]

{ #category : 'instances' }
MRStemPlot class >> instanceExpSineStyled [
	"Gallery: Stem plot (stem_plot), second figure: grey stems, white diamonds and the baseline at 1.1."

	<sampleInstance>
	| greys |
	greys := MRSequentialPalette greys: 9.
	^ self instanceExpSine
		  lineColor: (greys colorAt: 6);
		  markerFormat: 'D';
		  bottom: 1.1;
		  markerFaceColor: (greys colorAt: 1);
		  yourself
]

{ #category : 'instances' }
MRStemPlot class >> instancePlotType [
	"Plot types: stem(x, y), eight stems."

	<sampleInstance>
	^ self stemLocations: ((0 to: 7) collect: [ :each | each + 0.5 ]) heads: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 )
]

{ #category : 'instances' }
MRStemPlot class >> instanceStems [
	"Answer five stems going up and down from the baseline, located from 0."

	<sampleInstance>
	^ self stem: #( 3 -1 4 -1 5 )
]

{ #category : 'instance creation' }
MRStemPlot class >> stem: aCollection [
	"Answer a stem plot of the heads aCollection, located at 0, 1, 2, ..., to be configured with lineFormat:, markerFormat:, baseFormat:, bottom:, orientation:, ... (see `MRStemPlot`)."

	^ self new
		  heads: aCollection;
		  yourself
]

{ #category : 'instance creation' }
MRStemPlot class >> stemLocations: aCollection heads: anotherCollection [
	"Answer a stem plot of the heads anotherCollection at the locations aCollection (see `stem:`)."

	^ self new
		  locations: aCollection heads: anotherCollection;
		  yourself
]

{ #category : 'private - demo' }
MRStemPlot class >> stemPlotLocations [
	"Answer the 41 locations of the gallery stem plot, from 0.1 to 2 pi."

	^ self linspaceFrom: 0.1 to: 2 * Float pi count: 41
]

{ #category : 'accessing - style' }
MRStemPlot >> baseColor: aColor [
	"Set the color of the baseline, the fourth color of my palette by default."

	baseColor := aColor.
	self refresh
]

{ #category : 'accessing - options' }
MRStemPlot >> baseFormat [

	^ baseFormat
]

{ #category : 'accessing - options' }
MRStemPlot >> baseFormat: aString [
	"Set the line style of the baseline with a format string ('-' by default, see `MRLine>>format:`); a blank string hides it."

	baseFormat := aString.
	self refresh
]

{ #category : 'accessing - results' }
MRStemPlot >> baseLine [
	"Answer my baseline patch, nil when hidden."

	^ baseLine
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

{ #category : 'axes' }
MRStemPlot >> colorCount [
	"Answer 0: my default colors are fixed colors of the palette (the first and the fourth), not the next ones."

	^ 0
]

{ #category : 'private - computing' }
MRStemPlot >> compute [
	"Check my formats, so that a wrong one fails when it is set."

	MRLine formatPartsOf: lineFormat.
	MRLine formatPartsOf: markerFormat.
	self isBaseLineHidden ifFalse: [ MRLine formatPartsOf: baseFormat ]
]

{ #category : 'private - style' }
MRStemPlot >> headColor [

	^ markerColor ifNil: [ self stemColor ] ifNotNil: [ self colorOf: markerColor ]
]

{ #category : 'accessing - data' }
MRStemPlot >> heads [

	^ heads
]

{ #category : 'accessing - data' }
MRStemPlot >> heads: aCollection [
	"Set the heads of the stems, located at 0, 1, 2, ..."

	self locations: nil heads: aCollection
]

{ #category : 'initialization' }
MRStemPlot >> initialize [

	super initialize.
	lineFormat := '-'.
	markerFormat := 'o'.
	baseFormat := '-'.
	bottom := 0.
	orientation := #vertical.
	stemLines := #(  ).
	markerLine := #(  )
]

{ #category : 'axes' }
MRStemPlot >> isAboveGrid [

	^ true
]

{ #category : 'private - style' }
MRStemPlot >> isBaseLineHidden [

	^ baseFormat isAllSeparators
]

{ #category : 'accessing - options' }
MRStemPlot >> isHorizontal [

	^ orientation = #horizontal
]

{ #category : 'axes' }
MRStemPlot >> legendEntries [
	"Answer my label with a stem and its marker on a piece of baseline."

	(label isNil or: [ markerLine isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'accessing - style' }
MRStemPlot >> lineColor: aColor [
	"Set the color of the stems, the first color of my palette by default. The markers take it too, unless they have their own."

	lineColor := aColor.
	self refresh
]

{ #category : 'accessing - options' }
MRStemPlot >> lineFormat [

	^ lineFormat
]

{ #category : 'accessing - options' }
MRStemPlot >> lineFormat: aString [
	"Set the line style of the stems with a format string ('-' by default, see `MRLine>>format:`)."

	lineFormat := aString.
	self refresh
]

{ #category : 'accessing - data' }
MRStemPlot >> locations [
	"Answer the locations of my stems: as given, or 0, 1, 2, ... when only the heads were given."

	heads ifNil: [ ^ #(  ) ].
	^ locations ifNil: [ (0 to: heads size - 1) asArray ]
]

{ #category : 'accessing - data' }
MRStemPlot >> locations: aCollectionOrNil heads: anotherCollection [
	"Set the locations of the stems and their heads at once. Without locations (nil), the stems are located at 0, 1, 2, ..."

	(aCollectionOrNil isNotNil and: [ aCollectionOrNil size ~= anotherCollection size ]) ifTrue: [
		^ self error: ('locations and heads have different sizes: {1} and {2}' format: {
			   aCollectionOrNil size.
			   anotherCollection size }) ].
	locations := aCollectionOrNil ifNotNil: [ aCollectionOrNil asArray ].
	heads := anotherCollection asArray.
	self refresh
]

{ #category : 'accessing - style' }
MRStemPlot >> markerColor: aColor [
	"Set the color of the markers, the color of the stems by default."

	markerColor := aColor.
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

{ #category : 'accessing - options' }
MRStemPlot >> markerFormat [

	^ markerFormat
]

{ #category : 'accessing - options' }
MRStemPlot >> markerFormat: aString [
	"Set the marker and its color with a format string ('o' by default, see `MRLine>>format:`)."

	markerFormat := aString.
	self refresh
]

{ #category : 'accessing - results' }
MRStemPlot >> markerLine [
	"Answer my markers, one patch per head."

	^ markerLine
]

{ #category : 'private - style' }
MRStemPlot >> markerShape [

	^ MRMarker on: ((MRLine formatPartsOf: markerFormat) at: #marker ifAbsent: [ 'o' ])
]

{ #category : 'private - computing' }
MRStemPlot >> newBaseLine [
	"Answer my baseline from my first to my last location, or nil when hidden or empty."

	| allLocations |
	allLocations := self locations.
	(allLocations isEmpty or: [ self isBaseLineHidden ]) ifTrue: [ ^ nil ].
	^ self
		  newLineThrough: {
			  (allLocations min @ bottom).
			  (allLocations max @ bottom) }
		  color: (self colorOf: (baseColor ifNil: [ self paletteColorAt: 4 ]))
		  style: ((MRLine formatPartsOf: baseFormat) at: #lineStyle ifAbsent: [ #solid ])
]

{ #category : 'private - computing' }
MRStemPlot >> newLineThrough: somePoints color: aColor style: aLineStyle [
	"Answer an open line patch through somePoints, given as (location @ value)."

	| patch |
	patch := MRPolygonPatch new
		         plotter: self;
		         closed: false;
		         dataVertices: (somePoints collect: [ :each | self oriented: each ]);
		         yourself.
	patch
		background: Color transparent;
		border: (self strokeColor: aColor width: MRLine defaultLineWidth style: aLineStyle).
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
		         area: MRLine defaultMarkerSize squared;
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

	| allLocations color style marker headColor |
	allLocations := self locations.
	color := self stemColor.
	style := self stemStyle.
	marker := self markerShape.
	headColor := self headColor.
	stemLines := allLocations with: (heads ifNil: [ #(  ) ]) collect: [ :location :head |
		             self
			             newLineThrough: {
				             (location @ bottom).
				             (location @ head) }
			             color: color
			             style: style ].
	markerLine := allLocations withIndexCollect: [ :location :index |
		              self
			              newMarkerAt: location @ (heads at: index)
			              index: index
			              marker: marker
			              color: headColor ].
	baseLine := self newBaseLine.
	^ stemLines , markerLine , (baseLine ifNil: [ #(  ) ] ifNotNil: [ { baseLine } ])
]

{ #category : 'axes' }
MRStemPlot >> newSwatch [

	| width height swatch marker side |
	width := 28.
	height := 14.
	swatch := BlElement new
		          extent: width @ height;
		          yourself.
	baseLine ifNotNil: [ swatch addChild: (self newSwatchLineFrom: 0 @ height to: width @ height border: baseLine border) ].
	swatch addChild: (self newSwatchLineFrom: width / 2 @ height to: width / 2 @ (height / 2) border: stemLines first border).
	marker := MRMarkerPatch new
		          index: 1;
		          area: MRLine defaultMarkerSize squared;
		          marker: self markerShape;
		          yourself.
	marker updateShape.
	self style: marker color: self headColor.
	side := marker marker extentWithSide: marker side.
	marker
		extent: side;
		position: width / 2 @ (height / 2) - (side / 2).
	swatch addChild: marker.
	^ swatch
]

{ #category : 'axes' }
MRStemPlot >> newSwatchLineFrom: aPoint to: anotherPoint border: aBorder [

	^ BlElement new
		  geometry: (BlLineGeometry from: aPoint to: anotherPoint);
		  border: aBorder;
		  extent: (aPoint max: anotherPoint);
		  yourself
]

{ #category : 'accessing - options' }
MRStemPlot >> orientation [

	^ orientation
]

{ #category : 'accessing - options' }
MRStemPlot >> orientation: aSymbol [
	"Set #vertical stems (the default) or #horizontal ones, going right from the baseline."

	(#( #vertical #horizontal ) includes: aSymbol) ifFalse: [ ^ self error: 'Unknown orientation: ' , aSymbol printString ].
	orientation := aSymbol.
	self refresh
]

{ #category : 'private - computing' }
MRStemPlot >> oriented: aPoint [
	"Answer aPoint, given as (location @ value), in data coordinates: swapped for horizontal stems."

	^ self isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRStemPlot >> stemColor [

	^ self colorOf: (lineColor ifNil: [ self paletteColorAt: 1 ])
]

{ #category : 'accessing - results' }
MRStemPlot >> stemLines [
	"Answer my stems, one line patch per head."

	^ stemLines
]

{ #category : 'private - style' }
MRStemPlot >> stemStyle [

	^ (MRLine formatPartsOf: lineFormat) at: #lineStyle ifAbsent: [ #solid ]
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
		 ifFalse: [ BlBorder paint: aColor width: MRLine defaultMarkerEdgeWidth * self class pixelsPerPoint ])
]
