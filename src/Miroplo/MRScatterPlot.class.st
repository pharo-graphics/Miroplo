"
I am a scatter plot of a `MRChart`. I show one `MRMarkerPatch` per point, whose `MRMarker`, size and color may vary from point to point: the numbers given by `colorValues:` are mapped to colors through a color map.

## Examples

```
MRScatterPlot exampleScatter.
MRScatterPlot exampleScatterWithLegend.
MRScatterPlot exampleMarkers.
MRScatterPlot exampleInteraction.
MRScatterPlot exampleColoredPoints
```

## Design Rationale

- A bubble plot is not a class of its own: `sizeValues:` shows a third variable by the area of the markers, from `smallestArea` to `largestArea` (40 and 400 points squared, as seaborn), the size limits being mine or shared (`sizeLimits:`, `automaticSizeLimits`) so that several plots of a chart compare; the largest bubbles are drawn first, and `showSizeLegend` adds round size values to the legend. See `MRScatterPlotSeabornExamples`.
- I speak the marker vocabulary of `MRLinePlot`: `marker:`, `markerSize:` (in points, 6 by default), `markerEdgeColor:` (the face color by default), `markerEdgeWidth:`, and `hideMarkerEdges`. My colors are `color:` for every point, `colors:` for one per point, or `colorValues:`, numbers mapped through `colorMap:` between `colorValuesFrom:to:`.
- Each setting given for every point has a plural form for one value per point (`markerSizes:`, `colors:`, `markerEdgeColors:`, `markerEdgeWidths:`), so that no message has to guess whether its argument is one value or several; the plural forms check that they get one value per point.
- My results are `offsets` and `patches`.
- `texts:` writes a text next to each point, at the `textPosition:` (`#topCenter` by default), as `MRLinePlot` does: a `MRPointLabel` per point, given to the chart as my `annotations`.
- Alpha applies to the faces and to the edges, and an unfilled marker ('+', 'x', an asterisk) is drawn with the face color.
- Color values are mapped to colors by a `MRColorScale`: placed between the ends given by `colorValuesFrom:to:` (their smallest and largest by default), clipped, then mapped by the color map, a `MRInterpolatedPalette` (`MRInterpolatedPalette class>>viridis` by default) or a block.

## Usage

1. `MRScatterPlot class>>xValues:yValues:` or `MRScatterPlot class>>points:` creates me, and `MRChart>>addPlotter:` adds me to a chart, as `MRScatterPlot class>>exampleScatterWithLegend` does with three scatters (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells my color values with a `MRColorBar`.
3. My patches answer their `index`, `dataPoint`, `area` and `amount` (the color value), which interaction handlers given to `whenPatch:do:` use.

## Implementation Notes

- My patches cover only their point in data coordinates, so autoscaling ignores the size of the markers.
- Not supported yet: normalizations other than linear, non-finite and masked values, and legend entries built from the sizes or colors.

## Invariants and Assumptions

- x and y have the same size; `xValues:yValues:` raises an error otherwise.
"
Class {
	#name : 'MRScatterPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'x',
		'y',
		'marker',
		'offsets',
		'sizes',
		'values',
		'faceColors',
		'colorScale',
		'colorValues',
		'markerEdgeWidth',
		'markerEdgeColor',
		'markerSize',
		'color',
		'texts',
		'textPosition',
		'sizeValues',
		'smallestArea',
		'largestArea',
		'sizeLimits',
		'showsSizeLegend'
	],
	#category : 'Miroplo-Scatter',
	#package : 'Miroplo',
	#tag : 'Scatter'
}

{ #category : 'base examples' }
MRScatterPlot class >> baseBodySizes [
	"The height (cm) and weight (kg) of ten people, one point each."

	<baseExample>
	^ MRScatterPlot xValues: #( 152 158 163 165 170 172 175 178 183 188 ) yValues: #( 48 55 59 62 66 70 72 77 82 90 )
]

{ #category : 'base examples' }
MRScatterPlot class >> baseColorValues [
	"Eight points colored by a number through the viridis color map, growing in size."

	<baseExample>
	^ (MRScatterPlot points: {
		   (1 @ 2).
		   (2 @ 4).
		   (3 @ 3).
		   (4 @ 5).
		   (5 @ 1).
		   (6 @ 4).
		   (7 @ 6).
		   (8 @ 3) })
		  colorValues: #( 1 2 3 4 5 6 7 8 );
		  markerSizes: #( 6 8 10 12 14 16 18 20 );
		  yourself
]

{ #category : 'base examples' }
MRScatterPlot class >> basePlanets [
	"The six planets known since antiquity: their mean distance from the Sun (astronomical units, on a log scale, so the inner planets do not crowd) and their diameter (Earth = 1), each point named right of it."

	<baseExample>
	^ MRChart new
		  addPlotter: ((MRScatterPlot xValues: #( 0.39 0.72 1.0 1.52 5.2 9.54 ) yValues: #( 0.38 0.95 1.0 0.53 11.21 9.45 ))
			   texts: #( 'Mercury' 'Venus' 'Earth' 'Mars' 'Jupiter' 'Saturn' );
			   textPosition: #middleRight;
			   yourself);
		  xScale: #log;
		  xLimits: #( 0.3 30 );
		  xLabel: 'distance from the Sun (AU)';
		  yLabel: 'diameter (Earth = 1)';
		  yourself
]

{ #category : 'base examples' }
MRScatterPlot class >> baseThreeGroups [
	"The petal length and width (cm) of five irises of three species, a scatter per species, with a legend."

	<baseExample>
	^ MRChart new
		  addPlotter: ((MRScatterPlot xValues: #( 1.4 1.3 1.5 1.7 1.4 ) yValues: #( 0.2 0.2 0.2 0.4 0.3 ))
			   label: 'setosa';
			   yourself);
		  addPlotter: ((MRScatterPlot xValues: #( 4.7 4.5 4.9 4.0 4.6 ) yValues: #( 1.4 1.5 1.5 1.3 1.5 ))
			   label: 'versicolor';
			   yourself);
		  addPlotter: ((MRScatterPlot xValues: #( 6.0 5.1 5.9 5.6 5.8 ) yValues: #( 2.5 1.9 2.1 1.8 2.2 ))
			   label: 'virginica';
			   yourself);
		  xLabel: 'petal length (cm)';
		  yLabel: 'petal width (cm)';
		  legend;
		  legendLocation: #upperLeft;
		  yourself
]

{ #category : 'composites' }
MRScatterPlot class >> canBeDisplayedIn: aCompositeClass [
	"Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y)."

	^ aCompositeClass showsPairsOfValues
]

{ #category : 'accessing' }
MRScatterPlot class >> defaultMarkerSize [
	"Answer the size of a marker in points when none is given."

	^ 6
]

{ #category : 'examples' }
MRScatterPlot class >> exampleColoredPoints [
	"Show points colored by a number through viridis (see `MRScatterPlot>>c:`), with a color bar telling which number each color shows."

	<example>
	| figure chart scatter |
	figure := MRFigure new.
	chart := MRChart new.
	scatter := chart addPlotter: self instanceColoredPoints.
	chart title: 'Colored by a number'.
	chart addColorBarFor: scatter.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'scatter colored by a number'
]

{ #category : 'examples' }
MRScatterPlot class >> exampleInteraction [
	"Interaction handlers on the markers of a scatter: hover a point to outline it, click it to see its coordinates and value in the title."

	<example>
	| figure chart scatter |
	figure := MRFigure new.
	chart := MRChart new.
	scatter := chart addPlotter: self instanceClickablePoints.
	chart title: 'Click a point'.
	scatter
		whenPatch: BlMouseEnterEvent
		do: [ :event :point | point border: (BlBorder paint: ((MRSequentialPalette greys: 9) colorAt: 9) width: 2) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :point | point border: BlBorder empty ];
		whenPatch: BlClickEvent do: [ :event :point |
			chart title: ('point {1}: ({2}, {3}), c = {4}' format: {
				 point index.
				 (point dataPoint x printShowingDecimalPlaces: 2).
				 (point dataPoint y printShowingDecimalPlaces: 2).
				 (point amount printShowingDecimalPlaces: 2) }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Scatter interaction'
]

{ #category : 'examples' }
MRScatterPlot class >> exampleMarkers [
	"Reproduce the gallery 'Marker examples': the same points with six ways to give the marker of a scatter (see `MRScatterPlot>>marker:`), one chart each."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 3.
	self markerDemoMarkers withIndexDo: [ :each :index |
		| chart |
		chart := MRChart new.
		chart addPlotter: (self instanceMarkerPoints
			 marker: each key;
			 yourself).
		chart title: each value.
		figure chartAtRow: index - 1 // 3 + 1 column: index - 1 \\ 3 + 1 put: chart ].
	^ figure show: 'scatter_star_poly'
]

{ #category : 'examples' }
MRScatterPlot class >> exampleScatter [
	"Reproduce the gallery 'Scatter plot': random points with random sizes and colors, half transparent."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceRandomPoints.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'scatter'
]

{ #category : 'examples' }
MRScatterPlot class >> exampleScatterWithLegend [
	"Reproduce the gallery 'Scatter plot with a legend': three labeled scatters, a legend and a grid."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceBlueLabeled;
		addPlotter: self instanceOrangeLabeled;
		addPlotter: self instanceGreenLabeled.
	chart
		legend;
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'scatter_with_legend'
]

{ #category : 'instances' }
MRScatterPlot class >> instanceBlueLabeled [
	"Gallery: Scatter plot with a legend (scatter_with_legend), first scatter, labeled blue."

	<sampleInstance>
	^ self legendScatterAt: 1 label: 'blue'
]

{ #category : 'instances' }
MRScatterPlot class >> instanceClickablePoints [
	"Answer 50 random points of random colors, large and without edges, so that a handler can outline them."

	<sampleInstance>
	| random x y |
	random := self demoRandom.
	x := self next: 50 from: random.
	y := self next: 50 from: random.
	^ (self xValues: x yValues: y)
		  colorValues: (self next: 50 from: random);
		  markerSize: 12;
		  markerEdgeWidth: 0;
		  yourself
]

{ #category : 'instances' }
MRScatterPlot class >> instanceColoredPoints [
	"Answer a scatter of five points colored by a number through viridis, with growing sizes."

	<sampleInstance>
	^ (self xValues: #( 1 2 3 4 5 ) yValues: #( 2 4 3 5 1 ))
		  colorValues: #( 1 2 3 4 5 );
		  markerSizes: #( 4 6 9 13 18 );
		  yourself
]

{ #category : 'instances' }
MRScatterPlot class >> instanceGreenLabeled [
	"Gallery: Scatter plot with a legend (scatter_with_legend), third scatter, labeled green."

	<sampleInstance>
	^ self legendScatterAt: 3 label: 'green'
]

{ #category : 'instances' }
MRScatterPlot class >> instanceMarkerPoints [
	"Gallery: Marker examples (scatter_star_poly): 10 random points of 9 points, colored by their distance to the origin, with the default marker."

	<sampleInstance>
	| random x y distances |
	random := self demoRandom.
	x := self next: 10 from: random.
	y := self next: 10 from: random.
	distances := x with: y collect: [ :eachX :eachY | (eachX squared + eachY squared) sqrt ].
	^ (self xValues: x yValues: y)
		  markerSize: 9;
		  colorValues: distances;
		  yourself
]

{ #category : 'instances' }
MRScatterPlot class >> instanceOrangeLabeled [
	"Gallery: Scatter plot with a legend (scatter_with_legend), second scatter, labeled orange."

	<sampleInstance>
	^ self legendScatterAt: 2 label: 'orange'
]

{ #category : 'instances' }
MRScatterPlot class >> instanceRandomPoints [
	"Gallery: Scatter plot (scatter): 50 random points with random sizes (up to 30 points) and colors, half transparent."

	<sampleInstance>
	| random x y colors sizes |
	random := self demoRandom.
	x := self next: 50 from: random.
	y := self next: 50 from: random.
	colors := self next: 50 from: random.
	sizes := (self next: 50 from: random) collect: [ :each | 30 * each ].
	^ (self xValues: x yValues: y)
		  markerSizes: sizes;
		  colorValues: colors;
		  alpha: 0.5;
		  yourself
]

{ #category : 'private - demo' }
MRScatterPlot class >> legendScatterAt: anIndex label: aString [
	"Answer the scatter anIndex of the legend demo: 750 points of random sizes, labeled aString. The three scatters of the demo draw from one generator in turn, so the numbers of the scatters before anIndex are skipped."

	| random count x y sizes |
	random := self demoRandom.
	count := 750.
	self next: 3 * count * (anIndex - 1) from: random.
	x := self next: count from: random.
	y := self next: count from: random.
	sizes := (self next: count from: random) collect: [ :each | (200.0 * each) sqrt ].
	^ (self xValues: x yValues: y)
		  markerSizes: sizes;
		  label: aString;
		  alpha: 0.3;
		  markerEdgeWidth: 0;
		  yourself
]

{ #category : 'private - demo' }
MRScatterPlot class >> markerDemoMarkers [
	"Answer the markers of the marker demo, each with the title of its chart."

	^ {
		  (MRMarker triangleRight -> 'MRMarker triangleRight').
		  (MRMarker clubSuit -> 'MRMarker clubSuit').
		  ((MRMarker vertices: {
			    (-1 @ -1).
			    (1 @ -1).
			    (1 @ 1).
			    (-1 @ -1) }) -> 'MRMarker vertices:').
		  ((MRMarker tuple: #( 5 0 )) -> 'MRMarker tuple: #( 5 0 )').
		  ((MRMarker tuple: #( 5 1 )) -> 'MRMarker tuple: #( 5 1 )').
		  ((MRMarker tuple: #( 5 2 )) -> 'MRMarker tuple: #( 5 2 )') }
]

{ #category : 'description' }
MRScatterPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #marker)
		option: MRMarker circle send: #marker:;
		option: MRMarker square send: #marker:;
		option: MRMarker triangleUp send: #marker:;
		option: MRMarker diamond send: #marker:;
		default: MRMarker circle;
		help: 'Draw each point as a circle, a square, a triangle or a diamond.'.
	(aBuilder number: #markerSize:)
		default: 6;
		minimum: 1;
		maximum: 30;
		step: 1;
		showing: #( 6 12 );
		help: 'Set the size of the markers, in points.'.
	(aBuilder color: #color:)
		showing: {
			Color orange.
			Color gray };
		help: 'Draw every point in this color. Without it, the points take the next color of the palette of their chart.'.
	(aBuilder color: #markerEdgeColor:)
		showing: { Color black };
		help: 'Draw the edges of the markers in another color than their faces.'.
	(aBuilder number: #markerEdgeWidth:)
		default: 1.5;
		minimum: 0;
		maximum: 5;
		step: 0.5;
		showing: #( 0 3 );
		help: 'Set the width of the edges of the markers, in points; 0 draws none.'.
	(aBuilder boolean: #showsSizeLegend)
		label: 'Size legend';
		option: true send: #showSizeLegend;
		option: false send: #hideSizeLegend;
		default: false;
		baseExample: MRScatterPlotSeabornExamples class >> #baseSeabornMpgWeights;
		help: 'For a bubble plot (sizeValues:), add round size values with a marker of their size to the legend.'.
	self textPositionParameterOn: aBuilder baseExample: self class >> #basePlanets.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRScatterPlot class >> points: aCollectionOfPoints [
	"Answer a scatter plot of aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }."

	^ self new
		  setXValues: (aCollectionOfPoints collect: [ :each | each x ]) yValues: (aCollectionOfPoints collect: [ :each | each y ]);
		  yourself
]

{ #category : 'instance creation' }
MRScatterPlot class >> xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [
	"Answer a scatter plot of the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size."

	aCollectionOfNumbers size = anotherCollectionOfNumbers size ifFalse: [ ^ self error: 'x and y must be the same size' ].
	^ self new
		  setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing' }
MRScatterPlot >> annotations [
	"Answer the label of each of my points when I was given texts."

	^ self labelsAt: (x with: y collect: [ :eachX :eachY | eachX @ eachY ]) texts: texts position: textPosition
]

{ #category : 'private - computing' }
MRScatterPlot >> areaOf: aSizeValue [
	"Answer the area, in points squared, of a marker showing aSizeValue."

	| limits fraction |
	limits := self sizeLimits.
	fraction := limits first = limits last
		            ifTrue: [ 1 ]
		            ifFalse: [ aSizeValue - limits first / (limits last - limits first) ].
	^ smallestArea + (fraction * (largestArea - smallestArea))
]

{ #category : 'configuring' }
MRScatterPlot >> automaticSizeLimits [
	"Give the smallest and largest areas to my lowest and highest size values, the default."

	sizeLimits := #(  ).
	self refresh
]

{ #category : 'private - checking' }
MRScatterPlot >> checkSize: aCollection of: aString [

	aCollection size = x size ifFalse: [
		self error: ('{1} {2} for {3} points' format: {
			 aCollection size.
			 aString.
			 x size }) ]
]

{ #category : 'accessing - options' }
MRScatterPlot >> color: aColor [
	"Draw every point in aColor, instead of the color my chart gives me from its palette."

	color := aColor.
	colorValues := #(  ).
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> colorMap: aPaletteOrBlock [
	"Set what maps my color values to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color."

	colorScale colorMap: aPaletteOrBlock.
	self refresh
]

{ #category : 'composites' }
MRScatterPlot >> colorOfPoints [
	"Answer the color of my markers when they have one, else the first color my chart gave me."

	(color isNil or: [ (color isKindOf: Color) not ]) ifTrue: [ ^ super colorOfPoints ].
	^ color
]

{ #category : 'axes' }
MRScatterPlot >> colorScale [
	"Answer what maps my color values to colors."

	^ colorScale
]

{ #category : 'accessing - options' }
MRScatterPlot >> colorValues: aCollectionOfNumbers [
	"Color each point by its number, one per point, mapped through my color map; a color bar of my chart can tell them (`MRChart>>addColorBarFor:`)."

	self checkSize: aCollectionOfNumbers of: 'color values'.
	colorValues := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> colorValuesFrom: aNumber to: anotherNumber [
	"Map aNumber to the start of my color map and anotherNumber to its end; numbers beyond them are clipped. By default, the smallest and largest color values."

	colorScale
		vMin: aNumber;
		vMax: anotherNumber.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> colors: aCollectionOfColors [
	"Draw each point in its own color, one per point."

	self checkSize: aCollectionOfColors of: 'colors'.
	color := aCollectionOfColors asArray.
	colorValues := #(  ).
	self refresh
]

{ #category : 'private - computing' }
MRScatterPlot >> compute [

	offsets := x with: y collect: [ :eachX :eachY | eachX @ eachY ].
	sizes := self hasSizeValues
		         ifTrue: [ sizeValues collect: [ :each | self areaOf: each ] ]
		         ifFalse: [ (1 to: offsets size) collect: [ :index | (self setting: markerSize at: index) squared ] ].
	values := self hasValues
		          ifTrue: [ colorValues ]
		          ifFalse: [ Array new: offsets size ].
	self hasValues ifTrue: [ colorScale fitTo: colorValues ].
	faceColors := (1 to: offsets size) collect: [ :index | self faceColorAt: index ]
]

{ #category : 'private - drawing' }
MRScatterPlot >> drawingOrder [
	"Answer the indexes of my points in the order they are drawn: as given, or the largest first when their sizes show values, so that small bubbles are not hidden."

	| indexes |
	indexes := (1 to: offsets size) asArray.
	self hasSizeValues ifFalse: [ ^ indexes ].
	^ indexes asSortedCollection: [ :a :b | (sizes at: a) >= (sizes at: b) ]
]

{ #category : 'private - computing' }
MRScatterPlot >> edgeColorAt: anIndex [
	"Answer the edge color of a point, or nil without edge. An unfilled marker is drawn with its face color."

	| edge |
	marker isFilled ifFalse: [ ^ faceColors at: anIndex ].
	edge := self setting: markerEdgeColor at: anIndex.
	edge ifNil: [ ^ faceColors at: anIndex ].
	edge isTransparent ifTrue: [ ^ nil ].
	^ self colorOf: edge
]

{ #category : 'private - computing' }
MRScatterPlot >> faceColorAt: anIndex [

	self hasValues ifTrue: [ ^ self colorOf: (colorScale colorFor: (colorValues at: anIndex)) ].
	color ifNil: [ ^ self colorOf: defaultColors first ].
	^ self colorOf: (self setting: color at: anIndex)
]

{ #category : 'testing' }
MRScatterPlot >> hasSizeValues [
	"Answer whether the sizes of my points show values (see sizeValues:)."

	^ sizeValues isNotEmpty
]

{ #category : 'private - computing' }
MRScatterPlot >> hasValues [
	"Answer whether my points are colored by numbers mapped through my color map."

	^ colorValues isNotEmpty
]

{ #category : 'options' }
MRScatterPlot >> hideMarkerEdges [
	"Draw the markers without edges."

	markerEdgeColor := Color transparent.
	self refresh
]

{ #category : 'configuring' }
MRScatterPlot >> hideSizeLegend [
	"Leave the size values out of my legend entries, the default."

	showsSizeLegend := false.
	self refresh
]

{ #category : 'initialization' }
MRScatterPlot >> initialize [

	super initialize.
	x := #(  ).
	y := #(  ).
	marker := MRMarker circle.
	markerSize := self class defaultMarkerSize.
	colorValues := #(  ).
	colorScale := MRColorScale new.
	markerEdgeWidth := 1.5.
	offsets := #(  ).
	sizes := #(  ).
	values := #(  ).
	faceColors := #(  ).
	texts := #(  ).
	textPosition := #topCenter.
	sizeValues := #(  ).
	smallestArea := 40.
	largestArea := 400.
	sizeLimits := #(  ).
	showsSizeLegend := false
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> largestArea [

	^ largestArea
]

{ #category : 'axes' }
MRScatterPlot >> legendEntries [
	"Answer my label with a marker of my first point, then, when I show my size legend, each value of sizeLegendValues with a grey marker of its size."

	| entries |
	offsets isEmpty ifTrue: [ ^ #(  ) ].
	entries := OrderedCollection new.
	label ifNotNil: [ entries add: label asString -> self newSwatch ].
	(showsSizeLegend and: [ self hasSizeValues ]) ifTrue: [
		self sizeLegendValues do: [ :each |
			| swatch |
			swatch := self newSwatchOfArea: (self areaOf: each).
			swatch
				background: (Color gray alpha: 0.6);
				border: (BlBorder paint: Color gray width: 1).
			entries add: each printString -> swatch ] ].
	^ entries asArray
]

{ #category : 'accessing - options' }
MRScatterPlot >> marker: aMarker [
	"Set the marker of all points, such as MRMarker circle."

	self checkMarker: aMarker.
	marker := aMarker.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> markerEdgeColor: aColor [
	"Draw the edge of every marker in aColor. By default the edge has the color of its face."

	markerEdgeColor := aColor.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> markerEdgeColors: aCollectionOfColors [
	"Draw the edge of each marker in its own color, one per point."

	self checkSize: aCollectionOfColors of: 'marker edge colors'.
	markerEdgeColor := aCollectionOfColors asArray.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> markerEdgeWidth: aNumber [
	"Set the width of the edge of every marker, in points (1.5 by default)."

	markerEdgeWidth := aNumber.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> markerEdgeWidths: aCollectionOfNumbers [
	"Set the width of the edge of each marker, in points, one per point."

	self checkSize: aCollectionOfNumbers of: 'marker edge widths'.
	markerEdgeWidth := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> markerSize: aNumber [
	"Set the size of every marker, in points (6 by default)."

	markerSize := aNumber.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> markerSizes: aCollectionOfNumbers [
	"Set the size of each marker, in points, one per point."

	self checkSize: aCollectionOfNumbers of: 'marker sizes'.
	markerSize := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'private - drawing' }
MRScatterPlot >> newPatches [

	^ self drawingOrder
		  collect: [ :index |
			  | patch |
			  patch := MRMarkerPatch new
				           plotter: self;
				           index: index;
				           dataPoint: (offsets at: index);
				           area: (sizes at: index);
				           amount: (values at: index);
				           marker: marker;
				           yourself.
			  patch updateShape.
			  self style: patch.
			  patch ]
		  as: Array
]

{ #category : 'private - drawing' }
MRScatterPlot >> newSwatch [

	^ self newSwatchOfArea: (self hasSizeValues
		   ifTrue: [ self class defaultMarkerSize squared ]
		   ifFalse: [ self class defaultMarkerSize squared min: sizes first ])
]

{ #category : 'private - drawing' }
MRScatterPlot >> newSwatchOfArea: anArea [

	| swatch |
	swatch := MRMarkerPatch new
		          index: 1;
		          area: anArea;
		          marker: marker;
		          yourself.
	swatch
		updateShape;
		extent: (marker extentWithSide: swatch side).
	self style: swatch.
	^ swatch
]

{ #category : 'accessing - results' }
MRScatterPlot >> offsets [
	"Answer the points shown, in data coordinates."

	^ offsets
]

{ #category : 'composites' }
MRScatterPlot >> pairsOfValues [
	"Answer my x values and my y values, for the marginal plots of a composite chart."

	^ { x. y }
]

{ #category : 'initialization' }
MRScatterPlot >> setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [

	x := aCollectionOfNumbers asArray.
	y := anotherCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'configuring' }
MRScatterPlot >> showSizeLegend [
	"Add to my legend entries a few round size values with a marker of their size, in grey, below my own entry."

	showsSizeLegend := true.
	self refresh
]

{ #category : 'axes' }
MRScatterPlot >> showsNumbersByColors [
	"Answer whether my points are colored by numbers (see colorValues:)."

	^ self hasValues
]

{ #category : 'testing' }
MRScatterPlot >> showsSizeLegend [

	^ showsSizeLegend
]

{ #category : 'private - drawing' }
MRScatterPlot >> sizeLegendValues [
	"Answer three to five round values between my size limits, shown in the size legend."

	| limits step magnitude first |
	limits := self sizeLimits.
	limits first = limits last ifTrue: [ ^ { limits first } ].
	magnitude := 10 raisedTo: (limits last - limits first / 4) log floor.
	step := #( 1 2 5 10 ) * magnitude detect: [ :each | limits last - limits first / each <= 4 ].
	first := (limits first / step) ceiling * step.
	^ (first to: limits last by: step) asArray
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> sizeLimits [
	"Answer the size values given my smallest and largest areas."

	sizeLimits isEmpty ifFalse: [ ^ sizeLimits ].
	sizeValues isEmpty ifTrue: [ ^ #( 0 1 ) ].
	^ {
		  sizeValues min.
		  sizeValues max }
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> sizeLimits: aPairOfNumbers [
	"Set the size values given the smallest and the largest areas, instead of the lowest and highest of mine: give the same limits to the bubble plots of one chart so that their sizes compare."

	sizeLimits := aPairOfNumbers asArray.
	self refresh
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> sizeValues [

	^ sizeValues
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> sizeValues: aCollectionOfNumbers [
	"Show a third variable by the size of the points, one value per point, making me a bubble plot: the area of each marker grows linearly with its value, from my smallest area for the lowest value to my largest one for the highest (see smallestArea:largestArea: and sizeLimits:). markerSize: and markerSizes: are then ignored."

	self checkSize: aCollectionOfNumbers of: 'size values'.
	sizeValues := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> smallestArea [

	^ smallestArea
]

{ #category : 'accessing - sizes' }
MRScatterPlot >> smallestArea: aSmallArea largestArea: aLargeArea [
	"Set the areas, in points squared, of the markers of the lowest and the highest size values (40 and 400 by default, as seaborn's sizes=(40, 400))."

	smallestArea := aSmallArea.
	largestArea := aLargeArea.
	self refresh
]

{ #category : 'private - style' }
MRScatterPlot >> style: aPatch [
	"Give aPatch the colors of its point and the interaction handlers of the patches."

	| face edge |
	face := faceColors at: aPatch index.
	edge := self edgeColorAt: aPatch index.
	aPatch background: ((marker isFilled and: [ marker isText not ])
		 ifTrue: [ face ]
		 ifFalse: [ Color transparent ]).
	marker isText ifTrue: [ aPatch paintText: face ].
	aPatch border: ((edge isNil or: [ marker isText ])
		 ifTrue: [ BlBorder empty ]
		 ifFalse: [ BlBorder paint: edge width: (self setting: markerEdgeWidth at: aPatch index) * self class pixelsPerPoint ]).
	patchHandlers do: [ :each | self addHandler: each to: aPatch ]
]

{ #category : 'accessing - texts' }
MRScatterPlot >> textPosition: aSymbol [
	"Write my texts at this position around their point: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition)."

	MRPointLabel checkPosition: aSymbol.
	textPosition := aSymbol.
	self refresh
]

{ #category : 'accessing - texts' }
MRScatterPlot >> texts: aCollectionOfStrings [
	"Write these texts next to my points, one per point, at my text position (Plotly's text)."

	self checkSize: aCollectionOfStrings of: 'texts'.
	texts := aCollectionOfStrings asArray.
	self refresh
]
