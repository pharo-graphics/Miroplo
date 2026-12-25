"
I am a scatter plot of a `MRChart`. I show one `MRMarkerPatch` per point, whose `MRMarker`, size and color may vary from point to point: the numbers of `c:` are mapped to colors through a color map.

## Examples

```
MRScatterPlot exampleScatter.
MRScatterPlot exampleScatterWithLegend.
MRScatterPlot exampleMarkers.
MRScatterPlot exampleInteraction.
MRScatterPlot exampleColoredPoints
```

## Design Rationale

- My setters are `s:` (size in points squared, 36 by default), `c:` (a color, one per point, or numbers), `marker:`, `colorMap:`, `vMin:`, `vMax:`, `alpha:`, `lineWidths:`, `edgeColors:` (nil, the face color, by default; `Color transparent` for no edge; a color or one per point) and `label:`. My results are `offsets` and `patches`.
- Alpha applies to the faces and to the edges, and an unfilled marker ('+', 'x', an asterisk) is drawn with the face color.
- Numbers of `c:` are mapped to colors by a `MRColorScale`: placed between `vMin` and `vMax` (their smallest and largest by default), clipped, then mapped by the color map, a `MRInterpolatedPalette` (`MRInterpolatedPalette class>>viridis` by default) or a block.

## Usage

1. `MRScatterPlot class>>xValues:yValues:` creates me, and `MRChart>>addPlotter:` adds me to a chart, as `MRScatterPlot class>>exampleScatterWithLegend` does with three scatters (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells the numbers of `c:` with a `MRColorBar`.
3. My patches answer their `index`, `dataPoint`, `area` and `amount` (the number of `c:`), which interaction handlers given to `whenPatch:do:` use.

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
		's',
		'c',
		'marker',
		'offsets',
		'sizes',
		'values',
		'lineWidths',
		'faceColors',
		'edgeColors',
		'colorScale'
	],
	#category : 'Miroplo-Scatter',
	#package : 'Miroplo',
	#tag : 'Scatter'
}

{ #category : 'accessing' }
MRScatterPlot class >> defaultSize [
	"Answer the marker size in points squared when none is given: the square of the default marker size, 6 points."

	^ 36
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
		  c: (self next: 50 from: random);
		  s: 150;
		  lineWidths: 0;
		  yourself
]

{ #category : 'instances' }
MRScatterPlot class >> instanceColoredPoints [
	"Answer a scatter of five points colored by a number through viridis, with growing sizes."

	<sampleInstance>
	^ (self xValues: #( 1 2 3 4 5 ) yValues: #( 2 4 3 5 1 ))
		  c: #( 1 2 3 4 5 );
		  s: #( 20 40 80 160 320 );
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
	"Gallery: Marker examples (scatter_star_poly): 10 random points of 80 square points, colored by their distance to the origin, with the default marker."

	<sampleInstance>
	| random x y distances |
	random := self demoRandom.
	x := self next: 10 from: random.
	y := self next: 10 from: random.
	distances := x with: y collect: [ :eachX :eachY | (eachX squared + eachY squared) sqrt ].
	^ (self xValues: x yValues: y)
		  s: 80;
		  c: distances;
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
	"Gallery: Scatter plot (scatter): 50 random points with random sizes (radii up to 15 points) and colors, half transparent."

	<sampleInstance>
	| random x y colors sizes |
	random := self demoRandom.
	x := self next: 50 from: random.
	y := self next: 50 from: random.
	colors := self next: 50 from: random.
	sizes := (self next: 50 from: random) collect: [ :each | (30 * each) squared ].
	^ (self xValues: x yValues: y)
		  s: sizes;
		  c: colors;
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
	sizes := (self next: count from: random) collect: [ :each | 200.0 * each ].
	^ (self xValues: x yValues: y)
		  s: sizes;
		  label: aString;
		  alpha: 0.3;
		  lineWidths: 0;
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

{ #category : 'instance creation' }
MRScatterPlot class >> xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [
	"Answer a scatter plot of the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size."

	aCollectionOfNumbers size = anotherCollectionOfNumbers size ifFalse: [ ^ self error: 'x and y must be the same size' ].
	^ self new
		  setX: aCollectionOfNumbers y: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing - options' }
MRScatterPlot >> c: aColorOrCollection [
	"Set the color of the markers: one color, one per point, or one number per point mapped through my color map."

	c := aColorOrCollection.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> colorMap: aPaletteOrBlock [
	"Set what maps the numbers of c to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color."

	colorScale colorMap: aPaletteOrBlock.
	self refresh
]

{ #category : 'axes' }
MRScatterPlot >> colorScale [
	"Answer what maps the numbers of c to colors."

	^ colorScale
]

{ #category : 'private - computing' }
MRScatterPlot >> compute [

	offsets := x with: y collect: [ :eachX :eachY | eachX @ eachY ].
	sizes := (1 to: offsets size) collect: [ :index | self setting: (s ifNil: [ self class defaultSize ]) at: index ].
	values := self hasValues
		          ifTrue: [ c asArray ]
		          ifFalse: [ Array new: offsets size ].
	self hasValues ifTrue: [ colorScale fitTo: c ].
	faceColors := (1 to: offsets size) collect: [ :index | self faceColorAt: index ]
]

{ #category : 'private - computing' }
MRScatterPlot >> edgeColorAt: anIndex [
	"Answer the edge color of a point, or nil without edge. An unfilled marker is drawn with its face color."

	| edge |
	marker isFilled ifFalse: [ ^ faceColors at: anIndex ].
	edge := self setting: edgeColors at: anIndex.
	edge ifNil: [ ^ faceColors at: anIndex ].
	edge isTransparent ifTrue: [ ^ nil ].
	^ self colorOf: edge
]

{ #category : 'accessing - options' }
MRScatterPlot >> edgeColors: anObject [
	"Set the edge color of the markers, one for all or one per point. Without it (nil) the edge has the face color; `Color transparent` draws no edge."

	edgeColors := anObject.
	self refresh
]

{ #category : 'private - computing' }
MRScatterPlot >> faceColorAt: anIndex [

	c ifNil: [ ^ self colorOf: defaultColors first ].
	self hasValues ifTrue: [ ^ self colorOf: (colorScale colorFor: (c at: anIndex)) ].
	^ self colorOf: (self setting: c at: anIndex)
]

{ #category : 'private - computing' }
MRScatterPlot >> hasValues [
	"Answer whether c gives numbers to map through the colormap."

	^ c isCollection and: [ c isString not and: [ c isNotEmpty and: [ c first isNumber ] ] ]
]

{ #category : 'initialization' }
MRScatterPlot >> initialize [

	super initialize.
	x := #(  ).
	y := #(  ).
	marker := MRMarker circle.
	colorScale := MRColorScale new.
	lineWidths := 1.5.
	offsets := #(  ).
	sizes := #(  ).
	values := #(  ).
	faceColors := #(  )
]

{ #category : 'axes' }
MRScatterPlot >> legendEntries [
	"Answer my label with a marker of my first point."

	(label isNil or: [ offsets isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'accessing - options' }
MRScatterPlot >> lineWidths: aNumberOrCollection [
	"Set the width of the marker edges in points, for all points or one per point."

	lineWidths := aNumberOrCollection.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> marker: aMarker [
	"Set the marker of all points, such as MRMarker circle."

	(aMarker isKindOf: MRMarker) ifFalse: [ ^ self error: 'A marker must be an MRMarker, such as MRMarker circle' ].
	marker := aMarker.
	self refresh
]

{ #category : 'private - computing' }
MRScatterPlot >> newPatches [

	^ (1 to: offsets size) collect: [ :index |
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
]

{ #category : 'private - style' }
MRScatterPlot >> newSwatch [

	| swatch |
	swatch := MRMarkerPatch new
		          index: 1;
		          area: (self class defaultSize min: sizes first);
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

{ #category : 'accessing - options' }
MRScatterPlot >> s: aNumberOrCollection [
	"Set the marker size in points squared, for all points or one per point."

	s := aNumberOrCollection.
	self refresh
]

{ #category : 'initialization' }
MRScatterPlot >> setX: aCollectionOfNumbers y: anotherCollectionOfNumbers [

	x := aCollectionOfNumbers asArray.
	y := anotherCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'axes' }
MRScatterPlot >> showsNumbersByColors [
	"Answer whether c gives numbers."

	^ self hasValues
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
		 ifFalse: [ BlBorder paint: edge width: (self setting: lineWidths at: aPatch index) * self class pixelsPerPoint ]).
	patchHandlers do: [ :each | self addHandler: each to: aPatch ]
]

{ #category : 'accessing - options' }
MRScatterPlot >> vMax: aNumber [
	"Set the number of c mapped to the end of the colormap (the largest one by default)."

	colorScale vMax: aNumber.
	self refresh
]

{ #category : 'accessing - options' }
MRScatterPlot >> vMin: aNumber [
	"Set the number of c mapped to the start of the colormap (the smallest one by default)."

	colorScale vMin: aNumber.
	self refresh
]
