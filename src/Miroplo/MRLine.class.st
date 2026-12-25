"
I am a line plot of a `MRChart`: a line through points given by their x and y values, with an optional marker at each point. `format:` reads a format string such as 'o-' or '--'; the setters (`color:`, `lineWidth:`, `marker:`, `markerSize:`, `markerFaceColor:`, `markerEdgeColor:`, `markerEdgeWidth:`) set one property each, and `hideMarkers` removes the markers. The line style is chosen by a message (`lineStyleSolid`, `lineStyleDashed`, `lineStyleDotted`, `lineStyleDashdot`, see `TMRLineStyled`), and `hideLine` draws only the markers. `MRLinePlotlyExamples` draws the line charts of the Plotly gallery with me.

## Examples

```
MRLine exampleSine.
MRLine examplePlotType.
MRLine exampleFormats
```

## Design Rationale

- My line is one `MRPolygonPatch` (open) through all the points, and each marker is a `MRMarkerPatch`, as in `MRScatterPlot`: interaction handlers (`whenPatch:do:`) can tell the line from the points.
- A format string sets the same slots as the setters, so a setter sent afterwards wins over the format. A marker without a line style draws no line ('o' draws only circles). It gives no color: `color:` does, else I take the next color of the palette of my chart.
- My defaults are 1.5 point wide lines, 6 point markers with 1 point edges, and dashes that grow with the width of the line (`dashPatterns`, in points for a one point line). Solid lines have projecting caps, dashed ones butt caps.
- Like all patches, mine are drawn above the grid.

## Usage

1. `MRLine class>>xValues:yValues:` creates me, and `MRChart>>addPlotter:` adds me to a chart, as `MRLine class>>exampleFormats` does with three lines; see `MRPlotter` for the rest of the life cycle. `MRErrorBar` adds error bars to my points.
2. My legend entry (`legendEntries`) is a short piece of my line with one marker in its middle.

## Invariants and Assumptions

- x and y have the same size (`xValues:yValues:` raises an error otherwise). Marker sizes are diameters in points, so a marker patch has an area of `markerSize squared`, as the `s` of `MRScatterPlot`.
"
Class {
	#name : 'MRLine',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'x',
		'y',
		'color',
		'marker',
		'linePatch',
		'markerPatches',
		'points',
		'lineWidth',
		'markerFaceColor',
		'markerSize',
		'markerEdgeColor',
		'lineStyle',
		'markerEdgeWidth'
	],
	#category : 'Miroplo-Line',
	#package : 'Miroplo',
	#tag : 'Line'
}

{ #category : 'base examples' }
MRLine class >> baseSine [
	"A sine over one period, sampled at 25 points."

	<baseExample>
	^ MRLine xValues: (0 to: 2 * Float pi by: Float pi / 12) asArray yValues: ((0 to: 2 * Float pi by: Float pi / 12) collect: [ :each | each sin ])
]

{ #category : 'base examples' }
MRLine class >> baseSineWithMarkers [
	"The sine with a circle at each point."

	<baseExample>
	^ (MRLine xValues: (0 to: 2 * Float pi by: Float pi / 12) asArray yValues: ((0 to: 2 * Float pi by: Float pi / 12) collect: [ :each | each sin ]))
		marker: MRMarker circle;
		yourself
]

{ #category : 'base examples' }
MRLine class >> baseThreeCurves [
	"Three curves in one chart, told apart by their color, line style and markers, with a legend."

	<baseExample>
	^ MRChart new
		addPlotter: ((MRLine xValues: (0 to: 2 by: 0.25) asArray yValues: (0 to: 2 by: 0.25) asArray)
			label: 'linear';
			yourself);
		addPlotter: ((MRLine xValues: (0 to: 2 by: 0.25) asArray yValues: ((0 to: 2 by: 0.25) collect: [ :each | each squared ]))
			label: 'quadratic';
			lineStyleDashed;
			yourself);
		addPlotter: ((MRLine xValues: (0 to: 2 by: 0.25) asArray yValues: ((0 to: 2 by: 0.25) collect: [ :each | each raisedTo: 3 ]))
			label: 'cubic';
			marker: MRMarker triangleUp;
			yourself);
		legend;
		legendLocation: #upperLeft;
		yourself
]

{ #category : 'private - constants' }
MRLine class >> defaultLineWidth [

	^ 1.5
]

{ #category : 'private - constants' }
MRLine class >> defaultMarkerEdgeWidth [

	^ 1
]

{ #category : 'private - constants' }
MRLine class >> defaultMarkerSize [

	^ 6
]

{ #category : 'examples' }
MRLine class >> exampleFormats [
	"Show three curves drawn with format strings (see `MRLine>>format:`) in the colors of the palette set1, and their legend."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart palette: MRQualitativePalette set1.
	chart
		addPlotter: self instanceLinearDashed;
		addPlotter: self instanceQuadraticSquares;
		addPlotter: self instanceCubicTriangles.
	chart
		title: 'Format strings';
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'plot format strings'
]

{ #category : 'examples' }
MRLine class >> examplePlotType [
	"Show the figure of the plot type page: markers only, a line, and a line with markers."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instancePlotTypeMarkers;
		addPlotter: self instancePlotTypeLine;
		addPlotter: self instancePlotTypeLineMarkers.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'plot'
]

{ #category : 'examples' }
MRLine class >> exampleSine [
	"Show one line: a sine with a circle at each point."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceSine.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'sine'
]

{ #category : 'format' }
MRLine class >> formatPartsOf: aString [
	"Answer the parts of the format string aString, as a dictionary with the keys #marker and #lineStyle."

	| stream parts |
	parts := Dictionary new.
	stream := aString readStream.
	[ stream atEnd ] whileFalse: [ self readFormatPartFrom: stream into: parts ].
	^ parts
]

{ #category : 'private - demo' }
MRLine class >> formatStringsX [
	"Answer the 25 x values of the format strings demo, from 0 to 4.8."

	^ (0 to: 24) collect: [ :index | index / 5 ]
]

{ #category : 'instances' }
MRLine class >> instanceCubicTriangles [
	"Answer triangles without line (format '^') along a cubic, labeled cubic."

	<sampleInstance>
	^ (self xValues: self formatStringsX yValues: (self formatStringsX collect: [ :each | each raisedTo: 3 ]))
		  format: '^';
		  label: 'cubic';
		  yourself
]

{ #category : 'instances' }
MRLine class >> instanceLinearDashed [
	"Answer a dashed straight line (format '--'), labeled linear."

	<sampleInstance>
	^ (self xValues: self formatStringsX yValues: self formatStringsX)
		  format: '--';
		  label: 'linear';
		  yourself
]

{ #category : 'instances' }
MRLine class >> instancePlotTypeLine [
	"Plot types: the sine as a line two points wide."

	<sampleInstance>
	| x |
	x := self plotTypeX: 100.
	^ (self xValues: x yValues: (self plotTypeSineOf: x))
		  lineWidth: 2;
		  yourself
]

{ #category : 'instances' }
MRLine class >> instancePlotTypeLineMarkers [
	"Plot types: a line with circle markers (format 'o-'), 2.5 below the sine."

	<sampleInstance>
	| x |
	x := self plotTypeX: 25.
	^ (self xValues: x yValues: ((self plotTypeSineOf: x) collect: [ :each | each - 2.5 ]))
		  format: 'o-';
		  lineWidth: 2;
		  yourself
]

{ #category : 'instances' }
MRLine class >> instancePlotTypeMarkers [
	"Plot types: x markers only (format 'x'), 2.5 above the sine."

	<sampleInstance>
	| x |
	x := self plotTypeX: 25.
	^ (self xValues: x yValues: ((self plotTypeSineOf: x) collect: [ :each | each + 2.5 ]))
		  format: 'x';
		  markerEdgeWidth: 2;
		  yourself
]

{ #category : 'instances' }
MRLine class >> instanceQuadraticSquares [
	"Answer squares without line (format 's') along a parabola, labeled quadratic."

	<sampleInstance>
	^ (self xValues: self formatStringsX yValues: (self formatStringsX collect: [ :each | each squared ]))
		  format: 's';
		  label: 'quadratic';
		  yourself
]

{ #category : 'instances' }
MRLine class >> instanceSine [
	"Answer a sine line with circle markers."

	<sampleInstance>
	^ (self
		   xValues: ((0 to: 24) collect: [ :index | index * 10 / 24.0 ])
		   yValues: ((0 to: 24) collect: [ :index | 4 + (2 * index * 10 / 24.0) sin ]))
		  format: 'o-';
		  yourself
]

{ #category : 'description' }
MRLine class >> parametersOn: aBuilder [

	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the line solid, with dashes, dots, or both.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0.5;
		maximum: 10;
		step: 0.5;
		showing: #( 1.5 4 );
		help: 'Set the width of the line, in points.'.
	(aBuilder color: #color:)
		showing: {
			Color orange.
			Color gray };
		help:
			'Set the color of the line and, by default, of its markers. Without it, the line takes the next color of the palette of its chart.'.
	(aBuilder choice: #marker)
		option: #none send: #hideMarkers;
		option: MRMarker circle send: #marker:;
		option: MRMarker square send: #marker:;
		option: MRMarker triangleUp send: #marker:;
		default: #none;
		help: 'Draw no marker, or a circle, a square or a triangle at each point.'.
	(aBuilder number: #markerSize:)
		default: 6;
		minimum: 1;
		maximum: 20;
		step: 1;
		showing: #( 6 12 );
		baseExample: self class >> #baseSineWithMarkers;
		help: 'Set the size of the markers, in points.'.
	(aBuilder color: #markerFaceColor:)
		showing: { Color white };
		baseExample: self class >> #baseSineWithMarkers;
		help: 'Fill the markers with another color than the line.'.
	(aBuilder number: #markerEdgeWidth:)
		default: 1;
		minimum: 0;
		maximum: 5;
		step: 0.5;
		showing: #( 1 3 );
		baseExample: self class >> #baseSineWithMarkers;
		help: 'Set the width of the edges of the markers, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRLine class >> plotTypeSineOf: xValues [
	"Answer the sine of the plot type demo at xValues, around 4."

	^ xValues collect: [ :each | 4 + (2 * each) sin ]
]

{ #category : 'private - demo' }
MRLine class >> plotTypeX: aCount [
	"Answer aCount x values of the plot type demo, evenly spaced from 0 to 10."

	^ (0 to: aCount - 1) collect: [ :index | index * 10 / (aCount - 1.0) ]
]

{ #category : 'private - format' }
MRLine class >> readFormatPartFrom: aStream into: aDictionary [

	| char |
	char := aStream next.
	('-:' includes: char) ifTrue: [
		^ aDictionary at: #lineStyle put: (self lineStyleNames at: ((char = $- and: [ '-.' includes: aStream peek ])
			    ifTrue: [ String with: char with: aStream next ]
			    ifFalse: [ String with: char ])) ].
	(MRMarker symbolNames includesKey: (String with: char)) ifTrue: [ ^ aDictionary at: #marker put: (String with: char) ].
	^ self error: 'Unknown format character: ' , char printString
]

{ #category : 'private - constants' }
MRLine class >> swatchExtent [
	"Answer the extent of my legend swatch, in pixels."

	^ 28 @ 14
]

{ #category : 'instance creation' }
MRLine class >> xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [
	"Answer a line through the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size."

	aCollectionOfNumbers size = anotherCollectionOfNumbers size ifFalse: [ ^ self error: 'x and y must be the same size' ].
	^ self new
		  setX: aCollectionOfNumbers y: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing - style' }
MRLine >> color: aColor [
	"Set the color of my line and, by default, of my markers."

	color := aColor.
	self refresh
]

{ #category : 'private - computing' }
MRLine >> compute [

	points := x with: y collect: [ :eachX :eachY | eachX @ eachY ]
]

{ #category : 'private' }
MRLine >> edgeColor [

	^ markerEdgeColor ifNil: [ self lineColor ] ifNotNil: [ self colorOf: markerEdgeColor ]
]

{ #category : 'private' }
MRLine >> faceColor [

	^ markerFaceColor ifNil: [ self lineColor ] ifNotNil: [ self colorOf: markerFaceColor ]
]

{ #category : 'accessing - format' }
MRLine >> format: aString [
	"Set my marker and line style from a format string '[marker][line]', in any order ('o-', '--', '^:', 'D'). A marker without a line style draws no line. Setters sent afterwards win."

	| parts |
	parts := self class formatPartsOf: aString.
	parts at: #marker ifPresent: [ :each | marker := MRMarker on: each ].
	lineStyle := parts at: #lineStyle ifAbsent: [
		             (parts includesKey: #marker)
			             ifTrue: [ #none ]
			             ifFalse: [ #solid ] ].
	self refresh
]

{ #category : 'options' }
MRLine >> hideLine [
	"Draw no line between the points, only the markers: Plotly's mode 'markers'."

	self setLineStyle: #none
]

{ #category : 'options' }
MRLine >> hideMarkers [
	"Draw no marker at my points, the default."

	marker := nil.
	self refresh
]

{ #category : 'initialization' }
MRLine >> initialize [

	super initialize.
	x := #(  ).
	y := #(  ).
	lineStyle := #solid.
	lineWidth := self class defaultLineWidth.
	markerSize := self class defaultMarkerSize.
	markerEdgeWidth := self class defaultMarkerEdgeWidth.
	markerPatches := #(  )
]

{ #category : 'axes' }
MRLine >> legendEntries [
	"Answer my label with a short piece of my line, with one marker in its middle."

	(label isNil or: [ points isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'private' }
MRLine >> lineBorder [
	"Answer the stroke of my line."

	^ self strokeColor: self lineColor width: lineWidth style: lineStyle
]

{ #category : 'private' }
MRLine >> lineColor [

	^ self colorOf: (color ifNil: [ defaultColors first ])
]

{ #category : 'accessing - results' }
MRLine >> linePatch [

	^ linePatch
]

{ #category : 'accessing - style' }
MRLine >> lineWidth: aNumber [
	"Set the width of my line, in points."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'accessing - style' }
MRLine >> marker: aMarker [
	"Set the marker drawn at each point, such as MRMarker circle. hideMarkers removes them."

	(aMarker isKindOf: MRMarker) ifFalse: [
		^ self error: 'A marker must be an MRMarker, such as MRMarker circle: send hideMarkers to draw none' ].
	marker := aMarker.
	self refresh
]

{ #category : 'accessing - style' }
MRLine >> markerEdgeColor: aColor [
	"Set the color of the edges of my markers; by default it is the color of my line."

	markerEdgeColor := aColor.
	self refresh
]

{ #category : 'accessing - style' }
MRLine >> markerEdgeWidth: aNumber [
	"Set the width of the edges of my markers, in points."

	markerEdgeWidth := aNumber.
	self refresh
]

{ #category : 'accessing - style' }
MRLine >> markerFaceColor: aColor [
	"Set the fill color of my markers; by default it is the color of my line."

	markerFaceColor := aColor.
	self refresh
]

{ #category : 'accessing - results' }
MRLine >> markerPatches [

	^ markerPatches
]

{ #category : 'accessing - style' }
MRLine >> markerSize: aNumber [
	"Set the size of my markers, in points."

	markerSize := aNumber.
	self refresh
]

{ #category : 'private - computing' }
MRLine >> newLinePatch [

	| patch |
	patch := MRPolygonPatch new
		         plotter: self;
		         closed: false;
		         dataVertices: points;
		         yourself.
	patch
		background: Color transparent;
		border: self lineBorder.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRLine >> newMarkerPatchAt: aPoint index: anIndex [

	| patch |
	patch := MRMarkerPatch new
		         plotter: self;
		         index: anIndex;
		         dataPoint: aPoint;
		         area: markerSize squared;
		         marker: marker;
		         yourself.
	patch updateShape.
	self styleMarker: patch.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRLine >> newPatches [
	"Answer my line, unless my line style is #none, then a marker patch per point when I have a marker."

	linePatch := (lineStyle = #none or: [ points isEmpty ]) ifFalse: [ self newLinePatch ].
	markerPatches := marker
		                 ifNil: [ #(  ) ]
		                 ifNotNil: [ points withIndexCollect: [ :each :index | self newMarkerPatchAt: each index: index ] ].
	^ (linePatch ifNil: [ #(  ) ] ifNotNil: [ { linePatch } ]) , markerPatches
]

{ #category : 'private - computing' }
MRLine >> newSwatch [

	| width height swatch |
	width := self class swatchExtent x.
	height := self class swatchExtent y.
	swatch := BlElement new
		          extent: width @ height;
		          yourself.
	lineStyle = #none ifFalse: [
		swatch addChild: (BlElement new
			 geometry: (BlLineGeometry from: 0 @ (height / 2) to: width @ (height / 2));
			 border: self lineBorder;
			 extent: width @ height;
			 yourself) ].
	marker ifNotNil: [
		| patch side |
		patch := MRMarkerPatch new
			         index: 1;
			         area: markerSize squared;
			         marker: marker;
			         yourself.
		patch updateShape.
		self styleMarker: patch.
		side := marker extentWithSide: patch side.
		patch
			extent: side;
			position: width @ height - side / 2.
		swatch addChild: patch ].
	^ swatch
]

{ #category : 'accessing - results' }
MRLine >> points [

	^ points
]

{ #category : 'private - style' }
MRLine >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'initialization' }
MRLine >> setX: aCollectionOfNumbers y: anotherCollectionOfNumbers [

	x := aCollectionOfNumbers asArray.
	y := anotherCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'private - computing' }
MRLine >> styleMarker: aMarkerPatch [
	"Give aMarkerPatch my marker colors: unfilled markers ('x', '+') are drawn with the edge color only."

	aMarkerPatch background: (marker isFilled
		 ifTrue: [ self faceColor ]
		 ifFalse: [ Color transparent ]).
	marker isText ifTrue: [ aMarkerPatch paintText: self faceColor ].
	aMarkerPatch border: (marker isText
		 ifTrue: [ BlBorder empty ]
		 ifFalse: [ BlBorder paint: self edgeColor width: markerEdgeWidth * self class pixelsPerPoint ])
]
