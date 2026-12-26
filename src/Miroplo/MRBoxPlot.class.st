"
I am a box plot of one or several datasets in a `MRChart`: for each dataset, a box from the first to the third quartile crossed by the median, whiskers to the most extreme data within 1.5 interquartile ranges, caps at their ends, and the fliers beyond them as markers. I get the numbers from `MRBoxStatistics` and draw them with `MRPolygonPatch` lines and boxes and `MRMarkerPatch` fliers and means.

## Examples

```
MRBoxPlot exampleBoxPlotDemo.
MRBoxPlot exampleInteraction.
MRBoxPlot examplePlotType
```

## Design Rationale

- My settings are `notch:`, `whiskers:` (a factor of the interquartile range or a pair of percentiles), `positions:`, `widths:`, `capWidths:`, `beHorizontal` / `beVertical`, `flierMarker:` (an `MRMarker` such as `MRMarker diamond`), `fillBoxes:`, `showMeans:`, `meanLine:`, `showFliers:`, `showCaps:`, `showBox:`, `tickLabels:`.
- Styles are dictionaries over defaults (`boxProperties:`, `medianProperties:`, `whiskerProperties:`, `capProperties:`, `flierProperties:` and `meanProperties:`): keys such as `#color`, `#faceColor`, `#edgeColor`, `#lineWidth`, `#lineStyle`, `#marker`, `#markerSize`. The defaults are a black box and whiskers, the face, the median and the mean in the first, second and third colors of the palette of my chart.
- I keep the patches of each part apart (`parts` at `#boxes`, `#medians`, `#whiskers`, `#caps`, `#fliers`, `#means`) and draw them in that layered order: whiskers and caps under the boxes, medians and means over them.
- I work in (position @ value) and swap the coordinates once, in `oriented:`, so horizontal boxes need no other code.
- I put a tick at each position (`managedTicksOn:`) and require half a unit around the extreme positions (`requiredValuesOn:`), which autoscaling does not go past. Ticks fixed with `xTicks:` win.
- I take no color of the palette in turn (`colorCount` is 0).

## Usage

1. `MRBoxPlot>>values:` gives me a collection of numbers (one box) or a collection of such collections (one box per collection), and `MRChart>>addPlotter:` adds me to a chart, as `MRBoxPlot class>>exampleBoxPlotDemo` does with six box plots of the same data (see `MRPlotter`).
2. My setters rebuild me: `compute` asks `MRBoxStatistics` for the statistics of each dataset, `newPatches` builds the parts.
3. `statistics` answers them, one per dataset; each patch knows its `dataset` index, so a handler given to `whenPatch:do:` finds the box it belongs to.

## Implementation Notes

- The notched box is a ten-vertex polygon narrowed to half its width at the median, between `confidenceLow` and `confidenceHigh`.
- Default widths are 0.15 times the span of the positions, clipped between 0.15 and 0.5.

## Invariants and Assumptions

- Each dataset has at least one number. `positions:` and per-dataset settings have one entry per dataset.
"
Class {
	#name : 'MRBoxPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'datasets',
		'statistics',
		'positions',
		'widths',
		'capWidths',
		'whiskers',
		'notch',
		'showMeans',
		'meanLine',
		'showFliers',
		'showCaps',
		'showBox',
		'tickLabels',
		'parts',
		'meanProperties',
		'medianProperties',
		'flierProperties',
		'capProperties',
		'boxProperties',
		'whiskerProperties',
		'fillBoxes',
		'flierMarker',
		'isHorizontal'
	],
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'examples' }
MRBoxPlot class >> exampleBoxPlotDemo [
	"Show the six variants of the gallery Boxplots: basic, notched, other flier symbols, no fliers, horizontal, shorter whiskers."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 3.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceBasic;
			 title: 'basic plot';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceNotched;
			 title: 'notched plot';
			 yourself);
		chartAtRow: 1 column: 3 put: (MRChart new
			 addPlotter: self instanceDiamondFliers;
			 title: (String cr join: #( 'change outlier' 'point symbols' ));
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceWithoutFliers;
			 title: (String cr join: #( 'don''t show' 'outlier points' ));
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: self instanceHorizontal;
			 title: 'horizontal boxes';
			 yourself);
		chartAtRow: 2 column: 3 put: (MRChart new
			 addPlotter: self instanceShortWhiskers;
			 title: 'change whisker length';
			 yourself).
	^ figure show: 'boxplot_demo'
]

{ #category : 'examples' }
MRBoxPlot class >> exampleInteraction [
	"Show three boxes reacting to the mouse: hovering outlines a part, clicking shows the statistics of its box in the title."

	<example>
	| figure chart boxPlot |
	figure := MRFigure new.
	chart := MRChart new.
	boxPlot := chart addPlotter: self instanceLabeledBoxes.
	chart title: 'Click a box'.
	boxPlot
		whenPatch: BlMouseEnterEvent do: [ :event :patch |
			patch userData at: #border put: patch border.
			patch border: (BlBorder paint: (MRQualitativePalette set1 colorAt: 1) width: 2) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :patch | patch userData at: #border ifPresent: [ :border | patch border: border ] ];
		whenPatch: BlClickEvent do: [ :event :patch |
			| stats |
			stats := boxPlot statistics at: patch dataset.
			chart title: ('{1}: median {2}, quartiles {3} and {4}, mean {5}' format: {
				 (self labeledBoxNames at: patch dataset).
				 (stats median printShowingDecimalPlaces: 2).
				 (stats q1 printShowingDecimalPlaces: 2).
				 (stats q3 printShowingDecimalPlaces: 2).
				 (stats mean printShowingDecimalPlaces: 2) }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'boxplot interaction'
]

{ #category : 'examples' }
MRBoxPlot class >> examplePlotType [
	"Show the figure of the box plot type page: three filled boxes in a chart of fixed limits, with a grid. The x ticks are the ones of the boxes, under them."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceFilledBoxes.
	chart
		xLimits: #( 0 8 );
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'boxplot'
]

{ #category : 'private - demo' }
MRBoxPlot class >> filledFlierPropertiesOf: anIndex [
	"Answer flier properties filling and outlining the fliers with a color of the palette set1."

	| color |
	color := MRQualitativePalette set1 colorAt: anIndex.
	^ {
		  (#markerFaceColor -> color).
		  (#markerEdgeColor -> color) } asDictionary
]

{ #category : 'instances' }
MRBoxPlot class >> instanceBasic [
	"Gallery: Boxplots (boxplot_demo), first chart: a basic box plot of data with outliers."

	<sampleInstance>
	^ self outlierDemoBox
]

{ #category : 'instances' }
MRBoxPlot class >> instanceDiamondFliers [
	"Gallery: Boxplots (boxplot_demo), third chart: the same data with the outliers drawn as filled diamonds (see `MRBoxPlot>>flierMarker:`)."

	<sampleInstance>
	^ self outlierDemoBox
		  flierMarker: MRMarker diamond;
		  flierProperties: (self filledFlierPropertiesOf: 3);
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceFilledBoxes [
	"Plot types: boxplot(X), three filled boxes of normal samples at 2, 4 and 6, without fliers, with light medians and edges."

	<sampleInstance>
	| random columns color light |
	random := Random seed: 10.
	columns := #( #( 3 1.25 ) #( 5 1 ) #( 4 1.25 ) ) collect: [ :meanAndDeviation |
		           (1 to: 100) collect: [ :each | random nextNormalMean: meanAndDeviation first deviation: meanAndDeviation last ] ].
	color := MRPalette default colorAt: 1.
	light := (MRSequentialPalette greys: 9) colorAt: 1.
	^ self new
		  values: columns;
		  positions: #( 2 4 6 );
		  widths: 1.5;
		  fillBoxes: true;
		  showFliers: false;
		  medianProperties: {
			  (#color -> light).
			  (#lineWidth -> 0.5) } asDictionary;
		  boxProperties: {
			  (#faceColor -> color).
			  (#edgeColor -> light).
			  (#lineWidth -> 0.5) } asDictionary;
		  whiskerProperties: {
			  (#color -> color).
			  (#lineWidth -> 1.5) } asDictionary;
		  capProperties: {
			  (#color -> color).
			  (#lineWidth -> 1.5) } asDictionary;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceHorizontal [
	"Gallery: Boxplots (boxplot_demo), fifth chart: the same data in a horizontal box, the outliers drawn as filled squares (see `MRBoxPlot>>beHorizontal`)."

	<sampleInstance>
	^ self outlierDemoBox
		  flierMarker: MRMarker square;
		  flierProperties: (self filledFlierPropertiesOf: 1);
		  beHorizontal;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceLabeledBoxes [
	"Answer the three filled boxes of `MRBoxPlot class>>instanceThreeBoxes`, with their means and the names A, B and C as tick labels, so that handlers can tell their parts and statistics."

	<sampleInstance>
	^ self instanceThreeBoxes
		  fillBoxes: true;
		  showMeans: true;
		  tickLabels: self labeledBoxNames;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceNotched [
	"Gallery: Boxplots (boxplot_demo), second chart: the same data in a notched box, narrowed around the median (see `MRBoxPlot>>notch:`)."

	<sampleInstance>
	^ self outlierDemoBox
		  notch: true;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceShortWhiskers [
	"Gallery: Boxplots (boxplot_demo), sixth chart: the horizontal box with whiskers reaching 0.75 times the interquartile range, so that more values are outliers (see `MRBoxPlot>>whiskers:`)."

	<sampleInstance>
	^ self instanceHorizontal
		  whiskers: 0.75;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceThreeBoxes [
	"Answer a box plot of three normal samples."

	<sampleInstance>
	| random |
	random := Random seed: 10.
	^ self new
		  values: (#( 3 5 4 ) collect: [ :mean | (1 to: 100) collect: [ :each | random nextNormalMean: mean deviation: 1 ] ]);
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceWithoutFliers [
	"Gallery: Boxplots (boxplot_demo), fourth chart: the same data without the outliers."

	<sampleInstance>
	^ self outlierDemoBox
		  showFliers: false;
		  yourself
]

{ #category : 'private - demo' }
MRBoxPlot class >> labeledBoxNames [
	"Answer the names of the boxes of the interaction demo, one per box."

	^ #( 'A' 'B' 'C' )
]

{ #category : 'private - demo' }
MRBoxPlot class >> outlierDemoBox [
	"Answer a box plot of the data of the gallery box plot demo, with the default settings."

	^ self new
		  values: self outlierDemoData;
		  yourself
]

{ #category : 'private - demo' }
MRBoxPlot class >> outlierDemoData [
	"Answer the data of the gallery box plot demo: 50 values spread between 0 and 100, 25 values at 50, and 10 outliers above 100 and 10 below 0."

	| random |
	random := self demoRandom.
	^ ((1 to: 50) collect: [ :each | random next * 100 ]) , (Array new: 25 withAll: 50)
	  , ((1 to: 10) collect: [ :each | random next * 100 + 100 ]) , ((1 to: 10) collect: [ :each | random next * -100 ])
]

{ #category : 'private - computing' }
MRBoxPlot >> addPartsOf: aStatistics at: aPosition width: aWidth dataset: anIndex [

	| half capHalf medianHalf |
	half := aWidth / 2.
	capHalf := (capWidths ifNil: [ aWidth / 2 ] ifNotNil: [ self setting: capWidths at: anIndex ]) / 2.
	medianHalf := notch
		              ifTrue: [ half / 2 ]
		              ifFalse: [ half ].
	(parts at: #whiskers)
		add: (self
			 newLine: {
				 (aPosition @ aStatistics q1).
				 (aPosition @ aStatistics whiskerLow) }
			 properties: (self properties: whiskerProperties defaults: self defaultWhiskerProperties)
			 dataset: anIndex);
		add: (self
			 newLine: {
				 (aPosition @ aStatistics q3).
				 (aPosition @ aStatistics whiskerHigh) }
			 properties: (self properties: whiskerProperties defaults: self defaultWhiskerProperties)
			 dataset: anIndex).
	showCaps ifTrue: [
		(parts at: #caps)
			add: (self
				 newLine: {
					 (aPosition - capHalf @ aStatistics whiskerLow).
					 (aPosition + capHalf @ aStatistics whiskerLow) }
				 properties: (self properties: capProperties defaults: self defaultCapProperties)
				 dataset: anIndex);
			add: (self
				 newLine: {
					 (aPosition - capHalf @ aStatistics whiskerHigh).
					 (aPosition + capHalf @ aStatistics whiskerHigh) }
				 properties: (self properties: capProperties defaults: self defaultCapProperties)
				 dataset: anIndex) ].
	showBox ifTrue: [
		(parts at: #boxes) add: (self
			 newBoxOf: aStatistics
			 at: aPosition
			 half: half
			 dataset: anIndex) ].
	(parts at: #medians) add: (self
		 newLine: {
			 (aPosition - medianHalf @ aStatistics median).
			 (aPosition + medianHalf @ aStatistics median) }
		 properties: (self properties: medianProperties defaults: self defaultMedianProperties)
		 dataset: anIndex).
	showMeans ifTrue: [
		(parts at: #means) add: (self
			 newMeanOf: aStatistics
			 at: aPosition
			 half: half
			 dataset: anIndex) ].
	self hasFliers ifTrue: [
		(parts at: #fliers) addAll:
			(aStatistics fliers collect: [ :each | self newMarkerAt: aPosition @ each properties: self flierStyle dataset: anIndex ]) ]
]

{ #category : 'options' }
MRBoxPlot >> beHorizontal [
	"Lay the boxes along the x axis, their positions on the y axis."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> beVertical [
	"Stand the boxes up, their positions on the x axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> boxProperties: aDictionary [
	"Set the style of the boxes: #color or #edgeColor, #faceColor, #lineWidth (points), #lineStyle."

	boxProperties := aDictionary.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> capProperties: aDictionary [
	"Set the style of the caps: #color, #lineWidth (points), #lineStyle."

	capProperties := aDictionary.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> capWidths: aNumberOrCollection [
	"Set the width of the caps in data units (half the width of the boxes by default)."

	capWidths := aNumberOrCollection.
	self refresh
]

{ #category : 'axes' }
MRBoxPlot >> colorCount [
	"Answer 0: my default colors are fixed colors of the palette (the first three), not the next ones."

	^ 0
]

{ #category : 'private - computing' }
MRBoxPlot >> compute [

	statistics := datasets collect: [ :each | MRBoxStatistics of: each whiskers: whiskers ]
]

{ #category : 'private - style' }
MRBoxPlot >> defaultBoxProperties [
	"Answer the style of the boxes; the face, the first color of my palette, is drawn when the boxes are filled."

	^ (self solidLinePropertiesOf: Color black)
		  at: #faceColor put: (self paletteColorAt: 1);
		  yourself
]

{ #category : 'private - style' }
MRBoxPlot >> defaultCapProperties [

	^ self solidLinePropertiesOf: Color black
]

{ #category : 'private - style' }
MRBoxPlot >> defaultFlierProperties [
	"Answer the style of the fliers: unfilled black markers."

	^ {
		  (#markerFaceColor -> Color transparent).
		  (#markerEdgeColor -> Color black).
		  (#markerSize -> 6).
		  (#markerEdgeWidth -> 1) } asDictionary
]

{ #category : 'private - style' }
MRBoxPlot >> defaultMeanProperties [
	"Answer the style of the means: triangles, or a dashed line, in the third color of my palette."

	| color |
	color := self paletteColorAt: 3.
	^ {
		  (#marker -> MRMarker triangleUp).
		  (#markerFaceColor -> color).
		  (#markerEdgeColor -> color).
		  (#markerSize -> 6).
		  (#markerEdgeWidth -> 1).
		  (#color -> color).
		  (#lineWidth -> 1).
		  (#lineStyle -> #dashed) } asDictionary
]

{ #category : 'private - style' }
MRBoxPlot >> defaultMedianProperties [
	"Answer the style of the medians: a solid line in the second color of my palette."

	^ self solidLinePropertiesOf: (self paletteColorAt: 2)
]

{ #category : 'private - style' }
MRBoxPlot >> defaultWhiskerProperties [

	^ self solidLinePropertiesOf: Color black
]

{ #category : 'accessing' }
MRBoxPlot >> fillBoxes: aBoolean [
	"Fill the boxes (with the face color of the box properties, the first color of the palette by default) instead of drawing only their outline."

	fillBoxes := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> flierMarker [

	^ flierMarker
]

{ #category : 'accessing' }
MRBoxPlot >> flierMarker: aMarker [
	"Set the marker of the fliers, such as MRMarker diamond; MRMarker circle by default. showFliers: false hides them."

	self checkMarker: aMarker.
	flierMarker := aMarker.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> flierProperties: aDictionary [
	"Set the style of the fliers: #markerFaceColor, #markerEdgeColor, #markerSize and #markerEdgeWidth (points). flierMarker: sets their marker."

	flierProperties := aDictionary.
	self refresh
]

{ #category : 'private - style' }
MRBoxPlot >> flierStyle [
	"Answer the style of the fliers: my flier properties, with my flier marker."

	^ (self properties: flierProperties defaults: self defaultFlierProperties)
		  at: #marker put: flierMarker;
		  yourself
]

{ #category : 'private - computing' }
MRBoxPlot >> hasFliers [

	^ showFliers
]

{ #category : 'initialization' }
MRBoxPlot >> initialize [

	super initialize.
	datasets := #(  ).
	statistics := #(  ).
	whiskers := MRBoxStatistics defaultWhiskers.
	notch := false.
	isHorizontal := false.
	fillBoxes := false.
	showMeans := false.
	meanLine := false.
	showFliers := true.
	showCaps := true.
	showBox := true.
	flierMarker := MRMarker circle.
	boxProperties := Dictionary new.
	medianProperties := Dictionary new.
	whiskerProperties := Dictionary new.
	capProperties := Dictionary new.
	flierProperties := Dictionary new.
	meanProperties := Dictionary new.
	parts := Dictionary new
]

{ #category : 'accessing' }
MRBoxPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'axes' }
MRBoxPlot >> legendEntries [
	"Answer my label with a filled box when my boxes are filled, otherwise with my median line."

	(label isNil or: [ statistics isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> self newSwatch) }
]

{ #category : 'axes' }
MRBoxPlot >> managedTicksOn: anAxis [
	"Answer a tick at each of my positions on my position axis, labeled by my tick labels or the position."

	| labels |
	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ nil ].
	labels := tickLabels ifNil: [ MRTickLocator labelsFor: self positions ].
	^ self positions with: labels asArray collect: [ :position :text | position -> text asString ]
]

{ #category : 'accessing' }
MRBoxPlot >> meanLine: aBoolean [
	"Show the means as dashed lines across the boxes instead of markers (when showMeans: true)."

	meanLine := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> meanProperties: aDictionary [
	"Set the style of the means: the marker keys of flierProperties:, or #color, #lineWidth and #lineStyle for mean lines."

	meanProperties := aDictionary.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> medianProperties: aDictionary [
	"Set the style of the medians: #color, #lineWidth (points), #lineStyle."

	medianProperties := aDictionary.
	self refresh
]

{ #category : 'private - computing' }
MRBoxPlot >> newBoxOf: aStatistics at: aPosition half: aHalfWidth dataset: anIndex [

	| left right inner points style box |
	left := aPosition - aHalfWidth.
	right := aPosition + aHalfWidth.
	inner := aHalfWidth / 2.
	points := notch
		          ifTrue: [
			          {
				          (left @ aStatistics q1).
				          (right @ aStatistics q1).
				          (right @ aStatistics confidenceLow).
				          (aPosition + inner @ aStatistics median).
				          (right @ aStatistics confidenceHigh).
				          (right @ aStatistics q3).
				          (left @ aStatistics q3).
				          (left @ aStatistics confidenceHigh).
				          (aPosition - inner @ aStatistics median).
				          (left @ aStatistics confidenceLow) } ]
		          ifFalse: [
			          {
				          (left @ aStatistics q1).
				          (right @ aStatistics q1).
				          (right @ aStatistics q3).
				          (left @ aStatistics q3) } ].
	style := self properties: boxProperties defaults: self defaultBoxProperties.
	box := self newPolygon: points closed: true dataset: anIndex.
	box
		background: (fillBoxes
			 ifTrue: [ self paintOf: (style at: #faceColor) ]
			 ifFalse: [ Color transparent ]);
		border: (self
			 strokeColor: (self paintOf: (style at: #edgeColor ifAbsent: [ style at: #color ]))
			 width: (style at: #lineWidth)
			 style: (self class lineStyleOf: (style at: #lineStyle))).
	^ box
]

{ #category : 'private - computing' }
MRBoxPlot >> newLine: somePoints properties: aStyle dataset: anIndex [

	| line |
	line := self newPolygon: somePoints closed: false dataset: anIndex.
	line
		background: Color transparent;
		border: (self
			 strokeColor: (self paintOf: (aStyle at: #color))
			 width: (aStyle at: #lineWidth)
			 style: (self class lineStyleOf: (aStyle at: #lineStyle))).
	^ line
]

{ #category : 'private - computing' }
MRBoxPlot >> newMarkerAt: aPoint properties: aStyle dataset: anIndex [

	| marker patch |
	marker := aStyle at: #marker.
	patch := MRMarkerPatch new
		         plotter: self;
		         dataset: anIndex;
		         index: anIndex;
		         dataPoint: (self oriented: aPoint);
		         area: (aStyle at: #markerSize) squared;
		         marker: marker;
		         yourself.
	patch updateShape.
	patch
		background: (marker isFilled
			 ifTrue: [ self paintOf: (aStyle at: #markerFaceColor) ]
			 ifFalse: [ Color transparent ]);
		border:
			(BlBorder paint: (self paintOf: (aStyle at: #markerEdgeColor)) width: (aStyle at: #markerEdgeWidth) * self class pixelsPerPoint).
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRBoxPlot >> newMeanOf: aStatistics at: aPosition half: aHalfWidth dataset: anIndex [

	| style |
	style := self properties: meanProperties defaults: self defaultMeanProperties.
	^ meanLine
		  ifTrue: [
			  self
				  newLine: {
					  (aPosition - aHalfWidth @ aStatistics mean).
					  (aPosition + aHalfWidth @ aStatistics mean) }
				  properties: style
				  dataset: anIndex ]
		  ifFalse: [ self newMarkerAt: aPosition @ aStatistics mean properties: style dataset: anIndex ]
]

{ #category : 'private - computing' }
MRBoxPlot >> newPatches [
	"Build the parts of each box, then answer them in drawing order: whiskers and caps below the boxes, medians and means above them, fliers last."

	| roles positionList widthList |
	roles := #( #whiskers #caps #boxes #medians #means #fliers ).
	parts := Dictionary new.
	roles do: [ :each | parts at: each put: OrderedCollection new ].
	positionList := self positions.
	widthList := self widths.
	statistics withIndexDo: [ :stats :index |
		self
			addPartsOf: stats
			at: (positionList at: index)
			width: (widthList at: index)
			dataset: index ].
	roles do: [ :each | parts at: each put: (parts at: each) asArray ].
	^ roles flatCollect: [ :each | parts at: each ]
]

{ #category : 'private - computing' }
MRBoxPlot >> newPolygon: somePoints closed: aBoolean dataset: anIndex [
	"Answer a patch through somePoints, given as (position @ value)."

	| patch |
	patch := MRPolygonPatch new
		         plotter: self;
		         dataset: anIndex;
		         closed: aBoolean;
		         dataVertices: (somePoints collect: [ :each | self oriented: each ]);
		         yourself.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'axes' }
MRBoxPlot >> newSwatch [

	| style |
	fillBoxes ifTrue: [
		style := self properties: boxProperties defaults: self defaultBoxProperties.
		^ BlElement new
			  extent: 20 @ 10;
			  background: (self paintOf: (style at: #faceColor));
			  border: (BlBorder
				   paint: (self paintOf: (style at: #edgeColor ifAbsent: [ style at: #color ]))
				   width: (style at: #lineWidth) * self class pixelsPerPoint);
			  yourself ].
	style := self properties: medianProperties defaults: self defaultMedianProperties.
	^ BlElement new
		  geometry: (BlLineGeometry from: 0 @ 5 to: 20 @ 5);
		  border: (self
			   strokeColor: (self paintOf: (style at: #color))
			   width: (style at: #lineWidth)
			   style: (self class lineStyleOf: (style at: #lineStyle)));
		  extent: 20 @ 10;
		  yourself
]

{ #category : 'accessing' }
MRBoxPlot >> notch: aBoolean [
	"Draw notched boxes, whose notches show the confidence interval of the median."

	notch := aBoolean.
	self refresh
]

{ #category : 'private - computing' }
MRBoxPlot >> oriented: aPoint [
	"Answer aPoint, given as (position @ value), in data coordinates: swapped for horizontal boxes."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'accessing' }
MRBoxPlot >> parts [
	"Answer my patches by role: #boxes, #medians, #whiskers, #caps, #fliers and #means."

	^ parts
]

{ #category : 'axes' }
MRBoxPlot >> positionAxis [

	^ isHorizontal
		  ifTrue: [ #y ]
		  ifFalse: [ #x ]
]

{ #category : 'accessing' }
MRBoxPlot >> positions [

	^ positions ifNil: [ (1 to: datasets size) asArray ]
]

{ #category : 'accessing' }
MRBoxPlot >> positions: aCollectionOfNumbers [
	"Set where the boxes are on the position axis, one per box (1, 2, 3, ... by default)."

	aCollectionOfNumbers size = datasets size ifFalse: [ ^ self error: 'One position per box is needed' ].
	positions := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'private - computing' }
MRBoxPlot >> properties: aDictionary defaults: someDefaults [
	"Answer someDefaults overridden by aDictionary."

	^ someDefaults copy
		  addAll: aDictionary;
		  yourself
]

{ #category : 'axes' }
MRBoxPlot >> requiredValuesOn: anAxis [
	"Answer half a unit around my extreme positions on my position axis, so that even a single box looks right."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ {
		  (self positions min - 0.5).
		  (self positions max + 0.5) }
]

{ #category : 'accessing' }
MRBoxPlot >> showBox: aBoolean [

	showBox := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> showCaps: aBoolean [

	showCaps := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> showFliers: aBoolean [

	showFliers := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> showMeans: aBoolean [

	showMeans := aBoolean.
	self refresh
]

{ #category : 'private - style' }
MRBoxPlot >> solidLinePropertiesOf: aColor [

	^ {
		  (#color -> aColor).
		  (#lineWidth -> 1).
		  (#lineStyle -> #solid) } asDictionary
]

{ #category : 'accessing' }
MRBoxPlot >> statistics [
	"Answer the statistics of each box (`MRBoxStatistics`)."

	^ statistics
]

{ #category : 'axes' }
MRBoxPlot >> stickyValuesOn: anAxis [
	"Answer the values my required ones on my position axis: autoscaling adds no margin beyond them."

	^ self requiredValuesOn: anAxis
]

{ #category : 'accessing' }
MRBoxPlot >> tickLabels: aCollectionOfStrings [
	"Set the labels of the ticks at the positions of the boxes (the positions by default)."

	tickLabels := aCollectionOfStrings.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> values: aCollection [
	"Set the data: a collection of numbers for one box, or one collection of numbers per box."

	datasets := (aCollection isNotEmpty and: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> whiskerProperties: aDictionary [
	"Set the style of the whiskers: #color, #lineWidth (points), #lineStyle."

	whiskerProperties := aDictionary.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> whiskers: aNumberOrPair [
	"Set how far the whiskers reach: a number of interquartile ranges from the box (1.5 by default), or the two percentiles where they end."

	whiskers := aNumberOrPair.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> widths [
	"Answer the width of each box: the given ones, or 0.15 times the distance between the extreme positions, kept between 0.15 and 0.5."

	| default |
	widths ifNotNil: [ ^ (1 to: datasets size) collect: [ :index | self setting: widths at: index ] ].
	default := self positions ifEmpty: [ 0.5 ] ifNotEmpty: [ :all | (all max - all min * 0.15 max: 0.15) min: 0.5 ].
	^ Array new: datasets size withAll: default
]

{ #category : 'accessing' }
MRBoxPlot >> widths: aNumberOrCollection [
	"Set the width of the boxes in data units, for all boxes or one per box."

	widths := aNumberOrCollection.
	self refresh
]

{ #category : 'deprecated' }
MRBoxPlot >> x: aCollection [

	self
		deprecated: 'Use #values:, as the shared vocabulary of plotters keeps x for x values.'
		on: '2026-12-26'
		in: #Pharo15
		transformWith: '`@receiver x: `@argument' -> '`@receiver values: `@argument'.
	self values: aCollection
]
