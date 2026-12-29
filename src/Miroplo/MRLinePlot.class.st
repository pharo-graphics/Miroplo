"
I am a line plot of a `MRChart`: a line through points given by their x and y values, with an optional marker at each point. The setters (`color:`, `lineWidth:`, `marker:`, `markerSize:`, `markerFaceColor:`, `markerEdgeColor:`, `markerEdgeWidth:`) set one property each, and `hideMarkers` removes the markers. The line style is chosen by a message (`lineStyleSolid`, `lineStyleDashed`, `lineStyleDotted`, `lineStyleDashdot`, see `TMRLineStyled`), and `hideLine` draws only the markers. `MRLinePlotPlotlyExamples` draws the line charts of the Plotly gallery with me.

## Examples

```
MRLinePlot exampleSine.
MRLinePlot examplePlotType.
MRLinePlot exampleFormats
```

## Design Rationale

- Seaborn's aggregating lineplot is not a class of its own: `MRLinePlot class>>meansOf:at:` draws the mean of the values of each x and, as a band, an `MRErrorInterval` around it (`showConfidenceIntervals`, the default, `showStandardDeviations`, `showStandardErrors`, as `MRDotIntervalPlot`); `bandFrom:to:` draws a band computed elsewhere; `showBand` / `hideBand`, `bandAlpha:`.
- My line is one `MRPolygonPatch` (open) through all the points, and each marker is a `MRMarkerPatch`, as in `MRScatterPlot`: interaction handlers (`whenPatch:do:`) can tell the line from the points.
- My defaults are 1.5 point wide lines, 6 point markers with 1 point edges, and dashes that grow with the width of the line (`dashPatterns`, in points for a one point line). Solid lines have projecting caps, dashed ones butt caps.
- Like all patches, mine are drawn above the grid.
- `texts:` writes a text next to each point, at the `textPosition:` (`#topCenter` by default): a `MRPointLabel` per point, given to the chart as my `annotations`.

## Usage

1. `MRLinePlot class>>xValues:yValues:` or `MRLinePlot class>>points:` creates me, and `MRChart>>addPlotter:` adds me to a chart, as `MRLinePlot class>>exampleFormats` does with three lines; see `MRPlotter` for the rest of the life cycle. `MRErrorBarPlot` adds error bars to my points.
2. My legend entry (`legendEntries`) is a short piece of my line with one marker in its middle.

## Invariants and Assumptions

- x and y have the same size (`xValues:yValues:` raises an error otherwise). Marker sizes are diameters in points, so a marker patch has an area of `markerSize squared`, as the `s` of `MRScatterPlot`.
"
Class {
	#name : 'MRLinePlot',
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
		'markerEdgeWidth',
		'texts',
		'textPosition',
		'samples',
		'errorInterval',
		'bandLows',
		'bandHighs',
		'showsBand',
		'bandAlpha'
	],
	#category : 'Miroplo-Line',
	#package : 'Miroplo',
	#tag : 'Line'
}

{ #category : 'base examples' }
MRLinePlot class >> baseSine [
	"A sine over one period, sampled at 25 points."

	<baseExample>
	^ MRLinePlot xValues: (0 to: 2 * Float pi by: Float pi / 12) asArray yValues: ((0 to: 2 * Float pi by: Float pi / 12) collect: [ :each | each sin ])
]

{ #category : 'base examples' }
MRLinePlot class >> baseSineWithMarkers [
	"The sine with a circle at each point."

	<baseExample>
	^ (MRLinePlot xValues: (0 to: 2 * Float pi by: Float pi / 12) asArray yValues: ((0 to: 2 * Float pi by: Float pi / 12) collect: [ :each | each sin ]))
		marker: MRMarker circle;
		yourself
]

{ #category : 'base examples' }
MRLinePlot class >> baseThreeCurves [
	"Three curves in one chart, told apart by their color, line style and markers, with a legend."

	<baseExample>
	^ MRChart new
		addPlotter: ((MRLinePlot xValues: (0 to: 2 by: 0.25) asArray yValues: (0 to: 2 by: 0.25) asArray)
			label: 'linear';
			yourself);
		addPlotter: ((MRLinePlot xValues: (0 to: 2 by: 0.25) asArray yValues: ((0 to: 2 by: 0.25) collect: [ :each | each squared ]))
			label: 'quadratic';
			lineStyleDashed;
			yourself);
		addPlotter: ((MRLinePlot xValues: (0 to: 2 by: 0.25) asArray yValues: ((0 to: 2 by: 0.25) collect: [ :each | each raisedTo: 3 ]))
			label: 'cubic';
			marker: MRMarker triangleUp;
			yourself);
		legend;
		legendLocation: #upperLeft;
		yourself
]

{ #category : 'private - constants' }
MRLinePlot class >> defaultLineWidth [

	^ 1.5
]

{ #category : 'private - constants' }
MRLinePlot class >> defaultMarkerEdgeWidth [

	^ 1
]

{ #category : 'private - constants' }
MRLinePlot class >> defaultMarkerSize [

	^ 6
]

{ #category : 'examples' }
MRLinePlot class >> examplePlotType [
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
MRLinePlot class >> exampleSine [
	"Show one line: a sine with a circle at each point."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceSine.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'sine'
]

{ #category : 'examples' }
MRLinePlot class >> exampleStyles [
	"Show three curves told apart by their line style and markers, in the colors of the palette set1, and their legend."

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
		title: 'Line styles and markers';
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'line styles and markers'
]

{ #category : 'instances' }
MRLinePlot class >> instanceCubicTriangles [
	"Answer triangles without line along a cubic, labeled cubic."

	<sampleInstance>
	^ (self xValues: self styleDemoX yValues: (self styleDemoX collect: [ :each | each raisedTo: 3 ]))
		  marker: MRMarker triangleUp;
		  hideLine;
		  label: 'cubic';
		  yourself
]

{ #category : 'instances' }
MRLinePlot class >> instanceLinearDashed [
	"Answer a dashed straight line, labeled linear."

	<sampleInstance>
	^ (self xValues: self styleDemoX yValues: self styleDemoX)
		  lineStyleDashed;
		  label: 'linear';
		  yourself
]

{ #category : 'instances' }
MRLinePlot class >> instancePlotTypeLine [
	"Plot types: the sine as a line two points wide."

	<sampleInstance>
	| x |
	x := self plotTypeX: 100.
	^ (self xValues: x yValues: (self plotTypeSineOf: x))
		  lineWidth: 2;
		  yourself
]

{ #category : 'instances' }
MRLinePlot class >> instancePlotTypeLineMarkers [
	"Plot types: a line with circle markers, 2.5 below the sine."

	<sampleInstance>
	| x |
	x := self plotTypeX: 25.
	^ (self xValues: x yValues: ((self plotTypeSineOf: x) collect: [ :each | each - 2.5 ]))
		  marker: MRMarker circle;
		  lineWidth: 2;
		  yourself
]

{ #category : 'instances' }
MRLinePlot class >> instancePlotTypeMarkers [
	"Plot types: cross markers only, 2.5 above the sine."

	<sampleInstance>
	| x |
	x := self plotTypeX: 25.
	^ (self xValues: x yValues: ((self plotTypeSineOf: x) collect: [ :each | each + 2.5 ]))
		  marker: MRMarker cross;
		  hideLine;
		  markerEdgeWidth: 2;
		  yourself
]

{ #category : 'instances' }
MRLinePlot class >> instanceQuadraticSquares [
	"Answer squares without line along a parabola, labeled quadratic."

	<sampleInstance>
	^ (self xValues: self styleDemoX yValues: (self styleDemoX collect: [ :each | each squared ]))
		  marker: MRMarker square;
		  hideLine;
		  label: 'quadratic';
		  yourself
]

{ #category : 'instances' }
MRLinePlot class >> instanceSine [
	"Answer a sine line with circle markers."

	<sampleInstance>
	^ (self
		   xValues: ((0 to: 24) collect: [ :index | index * 10 / 24.0 ])
		   yValues: ((0 to: 24) collect: [ :index | 4 + (2 * index * 10 / 24.0) sin ]))
		  marker: MRMarker circle;
		  yourself
]

{ #category : 'instance creation' }
MRLinePlot class >> meansOf: someValues at: someXs [
	"Answer a line through the mean of the values of each distinct x value, in increasing x, with the 95% confidence interval of the mean as band, as seaborn's lineplot aggregates its rows. someValues and someXs have one element per row."

	| xs |
	someValues size = someXs size ifFalse: [ self error: 'The values and the x values must be as many' ].
	xs := someXs asSet sorted asArray.
	^ (self xValues: xs yValues: (Array new: xs size withAll: 0))
		  samples: (xs collect: [ :each |
			   (1 to: someXs size) select: [ :index | (someXs at: index) = each ] thenCollect: [ :index | someValues at: index ] ]);
		  yourself
]

{ #category : 'description' }
MRLinePlot class >> parametersOn: aBuilder [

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
		baseExample: MRLinePlot class >> #baseSineWithMarkers;
		help: 'Set the size of the markers, in points.'.
	(aBuilder color: #markerFaceColor:)
		showing: { Color white };
		baseExample: MRLinePlot class >> #baseSineWithMarkers;
		help: 'Fill the markers with another color than the line.'.
	(aBuilder number: #markerEdgeWidth:)
		default: 1;
		minimum: 0;
		maximum: 5;
		step: 0.5;
		showing: #( 1 3 );
		baseExample: MRLinePlot class >> #baseSineWithMarkers;
		help: 'Set the width of the edges of the markers, in points.'.
	(aBuilder boolean: #showsBand)
		label: 'Band';
		option: true send: #showBand;
		option: false send: #hideBand;
		default: true;
		baseExample: MRLinePlotSeabornExamples class >> #baseSeabornFmriFrontalDeviations;
		help: 'Draw the band around the line, for a line of means (meansOf:at:) or with bandFrom:to:.'.
	(aBuilder choice: #errorInterval)
		option: #confidence send: #showConfidenceIntervals;
		option: #deviation send: #showStandardDeviations;
		option: #error send: #showStandardErrors;
		default: #confidence;
		baseExample: MRLinePlotSeabornExamples class >> #baseSeabornFmriFrontalDeviations;
		help:
			'For a line of means: draw as band the 95% confidence interval of each mean, one standard deviation or one standard error.'.
	(aBuilder number: #bandAlpha:)
		default: 0.2;
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 0.5 );
		baseExample: MRLinePlotSeabornExamples class >> #baseSeabornFmriFrontalDeviations;
		help: 'Set the opacity of the band.'.
	self textPositionParameterOn: aBuilder baseExample: MRLinePlotPlotlyExamples class >> #basePlotlyConnectedScatter.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRLinePlot class >> plotTypeSineOf: xValues [
	"Answer the sine of the plot type demo at xValues, around 4."

	^ xValues collect: [ :each | 4 + (2 * each) sin ]
]

{ #category : 'private - demo' }
MRLinePlot class >> plotTypeX: aCount [
	"Answer aCount x values of the plot type demo, evenly spaced from 0 to 10."

	^ (0 to: aCount - 1) collect: [ :index | index * 10 / (aCount - 1.0) ]
]

{ #category : 'instance creation' }
MRLinePlot class >> points: aCollectionOfPoints [
	"Answer a line through aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }, in their order."

	^ self new
		  setXValues: (aCollectionOfPoints collect: [ :each | each x ]) yValues: (aCollectionOfPoints collect: [ :each | each y ]);
		  yourself
]

{ #category : 'private - demo' }
MRLinePlot class >> styleDemoX [
	"Answer the 25 x values of the styles demo, from 0 to 4.8."

	^ (0 to: 24) collect: [ :index | index / 5 ]
]

{ #category : 'private - constants' }
MRLinePlot class >> swatchExtent [
	"Answer the extent of my legend swatch, in pixels."

	^ 28 @ 14
]

{ #category : 'instance creation' }
MRLinePlot class >> xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [
	"Answer a line through the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size."

	aCollectionOfNumbers size = anotherCollectionOfNumbers size ifFalse: [ ^ self error: 'x and y must be the same size' ].
	^ self new
		  setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing' }
MRLinePlot >> annotations [
	"Answer the label of each of my points when I was given texts."

	^ self labelsAt: (x with: y collect: [ :eachX :eachY | eachX @ eachY ]) texts: texts position: textPosition
]

{ #category : 'configuring' }
MRLinePlot >> bandAlpha: aFraction [
	"Set the opacity of my band (0.2 by default)."

	bandAlpha := aFraction.
	self refresh
]

{ #category : 'accessing - band' }
MRLinePlot >> bandFrom: someLows to: someHighs [
	"Draw a band around my line, from someLows to someHighs, one of each per point: an interval computed elsewhere."

	self checkSize: someLows of: 'band lows'.
	self checkSize: someHighs of: 'band highs'.
	bandLows := someLows asArray.
	bandHighs := someHighs asArray.
	self refresh
]

{ #category : 'accessing - band' }
MRLinePlot >> bandHighs [

	^ bandHighs
]

{ #category : 'accessing - band' }
MRLinePlot >> bandLows [

	^ bandLows
]

{ #category : 'private - checking' }
MRLinePlot >> checkSize: aCollection of: aString [

	aCollection size = x size ifFalse: [
		self error: ('{1} {2} for {3} points' format: {
			 aCollection size.
			 aString.
			 x size }) ]
]

{ #category : 'accessing - style' }
MRLinePlot >> color: aColor [
	"Set the color of my line and, by default, of my markers."

	color := aColor.
	self refresh
]

{ #category : 'private - computing' }
MRLinePlot >> compute [

	points := x with: y collect: [ :eachX :eachY | eachX @ eachY ]
]

{ #category : 'private' }
MRLinePlot >> edgeColor [

	^ markerEdgeColor ifNil: [ self lineColor ] ifNotNil: [ self colorOf: markerEdgeColor ]
]

{ #category : 'accessing - band' }
MRLinePlot >> errorInterval [

	^ errorInterval
]

{ #category : 'configuring' }
MRLinePlot >> errorInterval: anErrorInterval [
	"Set the band drawn around the means of my observations: an MRConfidenceInterval (the default, at 95%), an MRStandardDeviationInterval or an MRStandardErrorInterval."

	errorInterval := anErrorInterval.
	samples isEmpty ifFalse: [ self summarize ]
]

{ #category : 'private' }
MRLinePlot >> faceColor [

	^ markerFaceColor ifNil: [ self lineColor ] ifNotNil: [ self colorOf: markerFaceColor ]
]

{ #category : 'testing' }
MRLinePlot >> hasBand [
	"Answer whether I have a band around my line (see bandFrom:to: and class side meansOf:at:)."

	^ bandLows isNotEmpty
]

{ #category : 'configuring' }
MRLinePlot >> hideBand [
	"Draw my line without its band."

	showsBand := false.
	self refresh
]

{ #category : 'options' }
MRLinePlot >> hideLine [
	"Draw no line between the points, only the markers: Plotly's mode 'markers'."

	self setLineStyle: #none
]

{ #category : 'options' }
MRLinePlot >> hideMarkers [
	"Draw no marker at my points, the default."

	marker := nil.
	self refresh
]

{ #category : 'initialization' }
MRLinePlot >> initialize [

	super initialize.
	x := #(  ).
	y := #(  ).
	lineStyle := #solid.
	lineWidth := self class defaultLineWidth.
	markerSize := self class defaultMarkerSize.
	markerEdgeWidth := self class defaultMarkerEdgeWidth.
	markerPatches := #(  ).
	texts := #(  ).
	textPosition := #topCenter.
	samples := #(  ).
	errorInterval := MRConfidenceInterval new.
	bandLows := #(  ).
	bandHighs := #(  ).
	showsBand := true.
	bandAlpha := 0.2
]

{ #category : 'axes' }
MRLinePlot >> legendEntries [
	"Answer my label with a short piece of my line, with one marker in its middle."

	(label isNil or: [ points isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'private' }
MRLinePlot >> lineBorder [
	"Answer the stroke of my line."

	^ self strokeColor: self lineColor width: lineWidth style: lineStyle
]

{ #category : 'private' }
MRLinePlot >> lineColor [

	^ self colorOf: (color ifNil: [ defaultColors first ])
]

{ #category : 'accessing - results' }
MRLinePlot >> linePatch [

	^ linePatch
]

{ #category : 'accessing - style' }
MRLinePlot >> lineWidth: aNumber [
	"Set the width of my line, in points."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'accessing - style' }
MRLinePlot >> marker: aMarker [
	"Set the marker drawn at each point, such as MRMarker circle. hideMarkers removes them."

	(aMarker isKindOf: MRMarker) ifFalse: [
		^ self error: 'A marker must be an MRMarker, such as MRMarker circle: send hideMarkers to draw none' ].
	marker := aMarker.
	self refresh
]

{ #category : 'accessing - style' }
MRLinePlot >> markerEdgeColor: aColor [
	"Set the color of the edges of my markers; by default it is the color of my line."

	markerEdgeColor := aColor.
	self refresh
]

{ #category : 'accessing - style' }
MRLinePlot >> markerEdgeWidth: aNumber [
	"Set the width of the edges of my markers, in points."

	markerEdgeWidth := aNumber.
	self refresh
]

{ #category : 'accessing - style' }
MRLinePlot >> markerFaceColor: aColor [
	"Set the fill color of my markers; by default it is the color of my line."

	markerFaceColor := aColor.
	self refresh
]

{ #category : 'accessing - results' }
MRLinePlot >> markerPatches [

	^ markerPatches
]

{ #category : 'accessing - style' }
MRLinePlot >> markerSize: aNumber [
	"Set the size of my markers, in points."

	markerSize := aNumber.
	self refresh
]

{ #category : 'private - drawing' }
MRLinePlot >> newBandPatch [
	"Answer the polygon from my band lows, left to right, back along my band highs, in the color of my line, lighter."

	| patch |
	patch := MRPolygonPatch new
		         plotter: self;
		         closed: true;
		         dataVertices: (x with: bandLows collect: [ :eachX :each | eachX @ each ])
			         , (x reversed with: bandHighs reversed collect: [ :eachX :each | eachX @ each ]);
		         yourself.
	patch
		background: (self lineColor alpha: bandAlpha);
		border: BlBorder empty.
	^ patch
]

{ #category : 'private - computing' }
MRLinePlot >> newLinePatch [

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
MRLinePlot >> newMarkerPatchAt: aPoint index: anIndex [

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
MRLinePlot >> newPatches [
	"Answer my band, when I have one and show it, then my line, unless my line style is #none, then a marker patch per point when I have a marker."

	| band |
	band := (showsBand and: [ self hasBand and: [ points isNotEmpty ] ])
		        ifTrue: [ { self newBandPatch } ]
		        ifFalse: [ #(  ) ].
	linePatch := (lineStyle = #none or: [ points isEmpty ]) ifFalse: [ self newLinePatch ].
	markerPatches := marker
		                 ifNil: [ #(  ) ]
		                 ifNotNil: [ points withIndexCollect: [ :each :index | self newMarkerPatchAt: each index: index ] ].
	^ band , (linePatch ifNil: [ #(  ) ] ifNotNil: [ { linePatch } ]) , markerPatches
]

{ #category : 'private - computing' }
MRLinePlot >> newSwatch [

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
MRLinePlot >> points [

	^ points
]

{ #category : 'accessing - band' }
MRLinePlot >> samples [
	"Answer the observations of each of my points, when I show their means (see class side meansOf:at:)."

	^ samples
]

{ #category : 'accessing - band' }
MRLinePlot >> samples: someSamples [
	"Show the mean of the observations of each point (one collection per x value, in the order of my x values) and, as a band, my error interval around it."

	self checkSize: someSamples of: 'samples'.
	samples := someSamples asArray collect: [ :each | each asArray ].
	self summarize
]

{ #category : 'private - style' }
MRLinePlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'initialization' }
MRLinePlot >> setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [

	x := aCollectionOfNumbers asArray.
	y := anotherCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'configuring' }
MRLinePlot >> showBand [
	"Draw my band, when I have one, the default."

	showsBand := true.
	self refresh
]

{ #category : 'configuring' }
MRLinePlot >> showConfidenceIntervals [
	"Draw as band the 95% confidence interval of each mean, the default (see errorInterval:)."

	self errorInterval: MRConfidenceInterval new
]

{ #category : 'configuring' }
MRLinePlot >> showStandardDeviations [
	"Draw as band one standard deviation of the observations on each side of each mean (see errorInterval:)."

	self errorInterval: MRStandardDeviationInterval new
]

{ #category : 'configuring' }
MRLinePlot >> showStandardErrors [
	"Draw as band one standard error on each side of each mean (see errorInterval:)."

	self errorInterval: MRStandardErrorInterval new
]

{ #category : 'testing' }
MRLinePlot >> showsBand [

	^ showsBand
]

{ #category : 'private - computing' }
MRLinePlot >> styleMarker: aMarkerPatch [
	"Give aMarkerPatch my marker colors: unfilled markers ('x', '+') are drawn with the edge color only."

	aMarkerPatch background: (marker isFilled
		 ifTrue: [ self faceColor ]
		 ifFalse: [ Color transparent ]).
	marker isText ifTrue: [ aMarkerPatch paintText: self faceColor ].
	aMarkerPatch border: (marker isText
		 ifTrue: [ BlBorder empty ]
		 ifFalse: [ BlBorder paint: self edgeColor width: markerEdgeWidth * self class pixelsPerPoint ])
]

{ #category : 'private - computing' }
MRLinePlot >> summarize [

	| ends |
	ends := samples collect: [ :each | errorInterval lowAndHighOf: each ].
	y := samples collect: [ :each | errorInterval meanOf: each ].
	bandLows := ends collect: [ :each | each first ].
	bandHighs := ends collect: [ :each | each last ].
	self refresh
]

{ #category : 'accessing - texts' }
MRLinePlot >> textPosition: aSymbol [
	"Write my texts at this position around their point: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition)."

	MRPointLabel checkPosition: aSymbol.
	textPosition := aSymbol.
	self refresh
]

{ #category : 'accessing - texts' }
MRLinePlot >> texts: aCollectionOfStrings [
	"Write these texts next to my points, one per point, at my text position (Plotly's text)."

	aCollectionOfStrings size = x size ifFalse: [
		^ self error: ('{1} texts for {2} points' format: {
				   aCollectionOfStrings size.
				   x size }) ].
	texts := aCollectionOfStrings asArray.
	self refresh
]

{ #category : 'accessing' }
MRLinePlot >> xValues [

	^ x
]

{ #category : 'accessing' }
MRLinePlot >> yValues [
	"Answer the y value of each of my points; for a line of means (see class side meansOf:at:), the means."

	^ y
]
