"
I am a stack plot of a `MRChart`: layers drawn on top of each other over the same x values, each one filled from the top of the previous layer to its own top. The running sums of the layers are my `stacks`; the curve the first layer starts from is my `baselineValues`, chosen by `stackedOnZero` (the default), `centered`, `wiggled` or `weightedWiggled` (`MRStackBaseline`). I draw one closed `MRPolygonPatch` per layer, its `dataset` being the index of the layer.

## Examples

```
MRStackPlot examplePlotType.
MRStackPlot exampleWorldPopulation.
MRStackPlot exampleStreamGraph.
MRStackPlot exampleBaselines.
MRStackPlot exampleInteraction
```

## Design Rationale

- A layer is the area between two curves, so its polygon has the vertices of a `MRFillBetweenPlot` filling everywhere: its start on the bottom curve, along the top curve, its end, and back along the bottom curve.
- The baselines are objects (`MRStackBaseline`), not Symbols: `stackedOnZero` stacks on 0; `centered` centers the stack on 0; `wiggled` minimizes the sum of the squared slopes of the layers, which gives streamgraphs; `weightedWiggled` does the same, weighting each slope by the size of its layer.
- `normalizedAsPercents` scales the layers at each x so that they sum to 100, as `MRHistogramPlot>>normalizedAsPercents`.
- `beHorizontal` lays the stack along the y axis, keeping the vocabulary: x stays the independent variable.
- Each layer takes the next color of the palette of my chart; `colors:` gives one color per layer, repeated when there are fewer colors than layers. Layers have no outline unless `edgeColor:` is given, and `alpha:` makes them transparent; `displayedAsOutlines` draws only their outlines, in their colors, and the line style messages of `TMRLineStyled` style the outlines.
- `label:` takes one label per layer (nil for none); a single string labels the first layer only.
- Like all patches, my polygons are drawn above the grid.

## Usage

1. `MRStackPlot class>>xValues:layers:` creates me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette per layer.
2. My chart reads my polygons (`patches`) for autoscaling and my `legendEntries` (one filled rectangle per labeled layer).

## Implementation Notes

- Not supported yet: hatches, and baselines given as a curve.
- I take colors of the palette even when `colors:` is given, because my chart gives them to me before I am configured.

## Invariants and Assumptions

- Each layer has one value per x; `xValues:layers:` changes the data at once. A single collection of numbers is one layer.
"
Class {
	#name : 'MRStackPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'x',
		'ys',
		'baseline',
		'colors',
		'edgeColor',
		'lineWidth',
		'baselineValues',
		'stacks',
		'isHorizontal',
		'isFilled',
		'isNormalized',
		'lineStyle'
	],
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'base examples' }
MRStackPlot class >> baseOutlinedLayers [
	"The same three layers, outlined in black."

	<baseExample>
	^ (MRStackPlot xValues: (1 to: 6) layers: #( #( 1 2 3 2 3 4 ) #( 2 2 1 2 3 2 ) #( 1 1 2 2 1 1 ) ))
		  edgeColor: Color black;
		  yourself
]

{ #category : 'base examples' }
MRStackPlot class >> baseThreeLayers [
	"Three labeled layers stacked over six x values."

	<baseExample>
	^ (MRStackPlot xValues: (1 to: 6) layers: #( #( 1 2 3 2 3 4 ) #( 2 2 1 2 3 2 ) #( 1 1 2 2 1 1 ) ))
		  label: #( 'first' 'second' 'third' );
		  yourself
]

{ #category : 'base examples' }
MRStackPlot class >> baseWorldPopulation [
	"The population of each continent from 1950 to 2018, in billions."

	<baseExample>
	^ (MRStackPlot
		   xValues: #( 1950 1960 1970 1980 1990 2000 2010 2018 )
		   layers: #( #( 0.228 0.284 0.365 0.477 0.631 0.814 1.044 1.275 ) #( 0.340 0.425 0.519 0.619 0.727 0.840 0.943 1.006 ) #( 1.394 1.686 2.120 2.625 3.202 3.714 4.169 4.560 ) #( 0.220 0.253 0.276 0.295 0.310 0.303 0.294 0.293 ) #( 0.012 0.015 0.019 0.022 0.026 0.031 0.036 0.039 ) ))
		  label: #( 'Africa' 'the Americas' 'Asia' 'Europe' 'Oceania' );
		  yourself
]

{ #category : 'examples' }
MRStackPlot class >> exampleBaselines [
	"Show the same three layers stacked on each baseline: stackedOnZero, centered, wiggled and weightedWiggled."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 2.
	{
		(#stackedOnZero -> self instanceZeroBaseline).
		(#centered -> self instanceSymmetricBaseline).
		(#wiggled -> self instanceStreamGraph).
		(#weightedWiggled -> self instanceWeightedWiggleBaseline) } withIndexDo: [ :each :index |
			figure chartAtRow: index - 1 // 2 + 1 column: index - 1 \\ 2 + 1 put: (MRChart new
				 addPlotter: each value;
				 title: each key;
				 yourself) ].
	^ figure show: 'stackplot baselines'
]

{ #category : 'examples' }
MRStackPlot class >> exampleInteraction [
	"Interaction handlers on the layers of a stack plot: hover a continent to outline it, click it to see its population in 2018."

	<example>
	| figure chart stack |
	figure := MRFigure new.
	chart := MRChart new.
	chart title: 'Click a continent'.
	stack := chart addPlotter: self instanceWorldPopulation.
	chart legend.
	stack
		whenPatch: BlMouseEnterEvent
		do: [ :event :polygon | polygon border: (BlBorder paint: ((MRSequentialPalette greys: 9) colorAt: 9) width: 2) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :polygon | polygon border: BlBorder empty ];
		whenPatch: BlClickEvent do: [ :event :polygon |
			chart title: ('{1}: {2} billion people in 2018' format: {
				 (stack labelAt: polygon dataset).
				 ((stack stacks at: polygon dataset) last - (polygon dataset = 1
					   ifTrue: [ stack baselineValues last ]
					   ifFalse: [ (stack stacks at: polygon dataset - 1) last ]) printShowingDecimalPlaces: 3) }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Stack interaction'
]

{ #category : 'examples' }
MRStackPlot class >> examplePlotType [
	"Reproduce the plot type stackplot(x, y): three layers in a chart of fixed limits and ticks, with a grid."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceThreeLayers.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'stackplot(x, y)'
]

{ #category : 'examples' }
MRStackPlot class >> exampleStreamGraph [
	"Reproduce the second figure of the gallery 'Stackplots and streamgraphs': a streamgraph."

	<example>
	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: (MRChart new
		 addPlotter: self instanceStreamGraph;
		 yourself).
	^ figure show: 'stackplot_demo streamgraph'
]

{ #category : 'examples' }
MRStackPlot class >> exampleWorldPopulation [
	"Reproduce the first figure of the gallery 'Stackplots and streamgraphs': the world population by continent."

	<example>
	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: (MRChart new
		 addPlotter: self instanceWorldPopulation;
		 legend;
		 title: 'World population';
		 yourself).
	^ figure show: 'stackplot_demo'
]

{ #category : 'private - demo' }
MRStackPlot class >> gaussianMixtureOver: someXs random: aRandom [
	"Answer the sum of five gaussians of random amplitudes, centers and widths over someXs, as the streamgraph of the gallery stackplot_demo builds its layers."

	| span values |
	span := someXs last - someXs first.
	values := Array new: someXs size withAll: 0.
	5 timesRepeat: [
		| amplitude center scale |
		amplitude := 1 / (0.1 + aRandom next).
		center := span * (2 * aRandom next - 0.5).
		scale := 10 / (0.1 + aRandom next) / span.
		values := values with: someXs collect: [ :value :each | value + (amplitude * (scale * (each - center)) squared negated exp) ] ].
	^ values
]

{ #category : 'instances' }
MRStackPlot class >> instanceLayers [
	"Answer three labeled layers stacked on zero."

	<sampleInstance>
	^ (self xValues: (1 to: 6) layers: #( #( 1 2 3 2 3 4 ) #( 2 2 1 2 3 2 ) #( 1 1 2 2 1 1 ) ))
		  label: #( 'first' 'second' 'third' );
		  yourself
]

{ #category : 'instances' }
MRStackPlot class >> instanceStreamGraph [
	"Gallery: Stackplots and streamgraphs (stackplot_demo), second figure: three random mixtures of gaussians stacked on the wiggle baseline (see `MRStackPlot>>wiggled`)."

	<sampleInstance>
	^ self streamOnBaseline: #wiggled
]

{ #category : 'instances' }
MRStackPlot class >> instanceSymmetricBaseline [
	"Answer the streamgraph layers stacked symmetrically around zero (#centered)."

	<sampleInstance>
	^ self streamOnBaseline: #centered
]

{ #category : 'instances' }
MRStackPlot class >> instanceThreeLayers [
	"Plot types: stackplot(x, y), three layers over x = 0, 2, 4, 6, 8."

	<sampleInstance>
	^ self xValues: (self arangeFrom: 0 to: 10 by: 2) layers: #( #( 1 1.25 2 2.75 3 ) #( 1 1 1 1 1 ) #( 2 1 2 1 2 ) )
]

{ #category : 'instances' }
MRStackPlot class >> instanceWeightedWiggleBaseline [
	"Answer the streamgraph layers on the #weightedWiggled baseline, which minimizes the slope of the layers weighted by their size."

	<sampleInstance>
	^ self streamOnBaseline: #weightedWiggled
]

{ #category : 'instances' }
MRStackPlot class >> instanceWorldPopulation [
	"Gallery: Stackplots and streamgraphs (stackplot_demo), first figure: the population of each continent from 1950 to 2018, in billions, one labeled layer per continent."

	<sampleInstance>
	^ (self xValues: #( 1950 1960 1970 1980 1990 2000 2010 2018 ) layers: (self worldPopulation collect: [ :each | each value ]))
		  label: (self worldPopulation collect: [ :each | each key ]);
		  alpha: 0.8;
		  yourself
]

{ #category : 'instances' }
MRStackPlot class >> instanceZeroBaseline [
	"Answer the streamgraph layers stacked on zero, the default baseline."

	<sampleInstance>
	^ self streamOnBaseline: #stackedOnZero
]

{ #category : 'description' }
MRStackPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #baseline)
		option: #zero send: #stackedOnZero;
		option: #centered send: #centered;
		option: #wiggle send: #wiggled;
		option: #weightedWiggle send: #weightedWiggled;
		default: #zero;
		baseExample: self class >> #baseWorldPopulation;
		help: 'Stack the layers on 0, center the stack on 0, or start it on the curve that keeps the layers flattest (a streamgraph), weighting each layer by its size or not.'.
	(aBuilder choice: #normalization)
		option: #values send: #normalizedAsValues;
		option: #percents send: #normalizedAsPercents;
		default: #values;
		baseExample: self class >> #baseWorldPopulation;
		help: 'Stack the values as given, or scale them at each x so that they sum to 100: the share of each layer.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stack the layers up, or lay the stack along the y axis.'.
	(aBuilder choice: #shape)
		option: #areas send: #displayedAsAreas;
		option: #outlines send: #displayedAsOutlines;
		default: #areas;
		help: 'Fill each layer, or draw only its outline in its color.'.
	(aBuilder color: #edgeColor:)
		showing: { Color black };
		help: 'Outline every layer in this color. Without it, filled layers have no outline.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1 3 );
		baseExample: self class >> #baseOutlinedLayers;
		help: 'Set the width of the outlines, in points; 0 removes them.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		baseExample: self class >> #baseOutlinedLayers;
		help: 'Draw the outlines solid, with dashes, dots, or both.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRStackPlot class >> streamLayers [
	"Answer the three layers of the streamgraph demos, random mixtures of gaussians over `streamX`."

	| random |
	random := Random seed: 19680801.
	^ (1 to: 3) collect: [ :each | self gaussianMixtureOver: self streamX random: random ]
]

{ #category : 'private - demo' }
MRStackPlot class >> streamOnBaseline: aSelector [
	"Answer the layers of the streamgraph demos stacked on the baseline aSelector."

	^ (self xValues: self streamX layers: self streamLayers)
		  perform: aSelector;
		  yourself
]

{ #category : 'private - demo' }
MRStackPlot class >> streamX [
	"Answer the x of the streamgraph demos: 0 to 100."

	^ self linspaceFrom: 0 to: 100 count: 101
]

{ #category : 'private - demo' }
MRStackPlot class >> worldPopulation [
	"Answer the population of each continent from 1950 to 2018, in billions, as associations from the continent to its values."

	^ {
		  ('Africa' -> #( 0.228 0.284 0.365 0.477 0.631 0.814 1.044 1.275 )).
		  ('the Americas' -> #( 0.340 0.425 0.519 0.619 0.727 0.840 0.943 1.006 )).
		  ('Asia' -> #( 1.394 1.686 2.120 2.625 3.202 3.714 4.169 4.560 )).
		  ('Europe' -> #( 0.220 0.253 0.276 0.295 0.310 0.303 0.294 0.293 )).
		  ('Oceania' -> #( 0.012 0.015 0.019 0.022 0.026 0.031 0.036 0.039 )) }
]

{ #category : 'instance creation' }
MRStackPlot class >> xValues: aCollection layers: aCollectionOfCollections [
	"Answer the layers aCollectionOfCollections (one value per x each) stacked over aCollection."

	^ self new
		  xValues: aCollection layers: aCollectionOfCollections;
		  yourself
]

{ #category : 'results' }
MRStackPlot >> baselineValues [
	"Answer the curve the first layer starts from, one value per x."

	^ baselineValues
]

{ #category : 'options' }
MRStackPlot >> beHorizontal [
	"Lay the stack along the y axis: the x values on y, the layers stacked along x."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRStackPlot >> beVertical [
	"Stack the layers up along the y axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'options - baseline' }
MRStackPlot >> centered [
	"Center the stack on 0: its first layer starts at minus half the total."

	baseline := MRCenteredBaseline new.
	self refresh
]

{ #category : 'private - style' }
MRStackPlot >> colorAt: anIndex [
	"Answer the fill color of a layer: my colors, repeated when there are fewer than layers, else the color my chart gave it."

	| palette |
	palette := colors ifNil: [ defaultColors ].
	(self isMany: palette) ifFalse: [ ^ palette ].
	^ palette at: anIndex - 1 \\ palette size + 1
]

{ #category : 'axes' }
MRStackPlot >> colorCount [
	"Answer one color of the palette per layer."

	^ self layers size
]

{ #category : 'accessing - style' }
MRStackPlot >> colors [

	^ colors
]

{ #category : 'accessing' }
MRStackPlot >> colors: aColorOrCollection [
	"Set the fill colors of the layers, one color for all or one per layer, repeated when there are fewer colors than layers. Without it, each layer takes the next color of the palette of my chart."

	colors := aColorOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRStackPlot >> compute [
	"Check that each layer has one value per x, then stack the layers, normalized when asked, on my baseline."

	| layers running sums |
	self layers withIndexDo: [ :each :index |
		each size ~= x size ifTrue: [
			^ self error: ('layer {1} has {2} values for {3} x values' format: {
				   index.
				   each size.
				   x size }) ] ].
	layers := self shownLayers.
	layers isEmpty ifTrue: [
		baselineValues := Array new: x size withAll: 0.
		^ stacks := #(  ) ].
	running := Array new: x size withAll: 0.
	sums := layers collect: [ :each | running := running with: each collect: [ :sum :value | sum + value ] ].
	baselineValues := baseline valuesOf: layers sums: sums.
	stacks := sums collect: [ :each | each with: baselineValues collect: [ :sum :shift | sum + shift ] ]
]

{ #category : 'options' }
MRStackPlot >> displayedAsAreas [
	"Fill each layer, the default. As MRHistogramPlot>>displayedAsAreas."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRStackPlot >> displayedAsOutlines [
	"Draw only the outline of each layer, in its color unless I have an edge color. As MRHistogramPlot>>displayedAsOutlines."

	isFilled := false.
	self refresh
]

{ #category : 'accessing - style' }
MRStackPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing' }
MRStackPlot >> edgeColor: aColor [
	"Outline each layer with aColor."

	edgeColor := aColor.
	self refresh
]

{ #category : 'initialization' }
MRStackPlot >> initialize [

	super initialize.
	x := #(  ).
	ys := #(  ).
	baseline := MRZeroBaseline new.
	isHorizontal := false.
	isFilled := true.
	isNormalized := false.
	lineWidth := 1.
	lineStyle := #solid.
	baselineValues := #(  ).
	stacks := #(  )
]

{ #category : 'testing' }
MRStackPlot >> isFilled [
	"Answer whether my layers are filled (see displayedAsAreas)."

	^ isFilled
]

{ #category : 'testing' }
MRStackPlot >> isHorizontal [
	"Answer whether my x values are on the y axis (see beHorizontal)."

	^ isHorizontal
]

{ #category : 'testing' }
MRStackPlot >> isNormalized [
	"Answer whether my layers are scaled to sum to 100 at each x (see normalizedAsPercents)."

	^ isNormalized
]

{ #category : 'private - style' }
MRStackPlot >> labelAt: anIndex [
	"Answer the label of a layer: the one at anIndex when my label is a collection, else my label for the first layer only."

	(self isMany: label) ifTrue: [ ^ label at: anIndex ifAbsent: [ nil ] ].
	anIndex = 1 ifFalse: [ ^ nil ].
	^ label
]

{ #category : 'accessing - data' }
MRStackPlot >> layers [
	"Answer my layers as arrays: one collection of numbers is a single layer."

	ys isEmpty ifTrue: [ ^ #(  ) ].
	ys first isNumber ifTrue: [ ^ { ys asArray } ].
	^ ys asArray collect: [ :each | each asArray ]
]

{ #category : 'axes' }
MRStackPlot >> legendEntries [
	"Answer, for each layer with a label, its label and a rectangle filled as the layer."

	^ (1 to: stacks size) select: [ :index | (self labelAt: index) isNotNil ] thenCollect: [ :index |
		  (self labelAt: index) asString -> (BlElement new
			   extent: 20 @ 10;
			   in: [ :swatch | self paint: swatch layer: index ];
			   yourself) ]
]

{ #category : 'accessing - style' }
MRStackPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRStackPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRStackPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the outlines, in points (1 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRStackPlot >> newPatches [
	"Answer one closed polygon per layer, from the top of the previous layer (or the baseline) to its own top."

	| bottoms |
	x isEmpty ifTrue: [ ^ #(  ) ].
	bottoms := baselineValues.
	^ stacks withIndexCollect: [ :tops :index |
		  | polygon |
		  polygon := self newPolygonFor: index tops: tops bottoms: bottoms.
		  bottoms := tops.
		  polygon ]
]

{ #category : 'private - patches' }
MRStackPlot >> newPolygonFor: anIndex tops: someTops bottoms: someBottoms [
	"Answer the closed polygon of a layer: its start on the bottom curve, along the top curve, its end on the bottom curve, and back along it; oriented, styled and with my handlers."

	| polygon vertices |
	vertices := { (x first @ someBottoms first) } , (x with: someTops collect: [ :eachX :each | eachX @ each ])
	            , { (x last @ someBottoms last) } , (x reversed with: someBottoms reversed collect: [ :eachX :each | eachX @ each ]).
	polygon := MRPolygonPatch new
		           plotter: self;
		           dataset: anIndex;
		           closed: true;
		           dataVertices: (isHorizontal
			            ifTrue: [ vertices collect: [ :each | each y @ each x ] ]
			            ifFalse: [ vertices ]);
		           yourself.
	self paint: polygon layer: anIndex.
	patchHandlers do: [ :each | self addHandler: each to: polygon ].
	^ polygon
]

{ #category : 'options' }
MRStackPlot >> noEdges [
	"Draw no outline around the layers, the default."

	edgeColor := nil.
	self refresh
]

{ #category : 'options - normalization' }
MRStackPlot >> normalizedAsPercents [
	"Scale the layers at each x so that they sum to 100: each layer shows its share of the total. As MRHistogramPlot>>normalizedAsPercents."

	isNormalized := true.
	self refresh
]

{ #category : 'options - normalization' }
MRStackPlot >> normalizedAsValues [
	"Stack the layers as given, the default."

	isNormalized := false.
	self refresh
]

{ #category : 'private - style' }
MRStackPlot >> paint: anElement layer: anIndex [
	"Give anElement the fill of a layer, transparent when I am displayed as outlines, and its outline: in my edge color when I have one, else in the color of the layer when I am displayed as outlines."

	| edge |
	anElement background: (isFilled
		 ifTrue: [ self paintOf: (self colorAt: anIndex) ]
		 ifFalse: [ Color transparent ]).
	edge := edgeColor ifNil: [
		        isFilled
			        ifTrue: [ nil ]
			        ifFalse: [ self colorAt: anIndex ] ].
	(edge isNil or: [ lineWidth isZero ]) ifTrue: [ ^ self ].
	anElement border: (self strokeColor: (self paintOf: edge) width: lineWidth style: lineStyle)
]

{ #category : 'private - style' }
MRStackPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'private - computing' }
MRStackPlot >> shownLayers [
	"Answer my layers, scaled to sum to 100 at each x when I am normalized; an x where they sum to 0 stays 0."

	| layers totals |
	layers := self layers.
	(isNormalized and: [ layers isNotEmpty ]) ifFalse: [ ^ layers ].
	totals := (1 to: x size) collect: [ :column | (layers collect: [ :each | each at: column ]) sum ].
	^ layers collect: [ :layer |
		  layer with: totals collect: [ :value :total |
			  total isZero
				  ifTrue: [ 0 ]
				  ifFalse: [ value * 100 / total ] ] ]
]

{ #category : 'options - baseline' }
MRStackPlot >> stackedOnZero [
	"Stack the layers on 0, the default."

	baseline := MRZeroBaseline new.
	self refresh
]

{ #category : 'results' }
MRStackPlot >> stacks [
	"Answer the top of each layer, one value per x: the running sums of the layers, shifted by my baseline."

	^ stacks
]

{ #category : 'options - baseline' }
MRStackPlot >> weightedWiggled [
	"Start the stack on the curve minimizing the slopes of the layers weighted by their size: a streamgraph where large layers stay flat."

	baseline := MRWeightedWiggleBaseline new.
	self refresh
]

{ #category : 'options - baseline' }
MRStackPlot >> wiggled [
	"Start the stack on the curve minimizing the sum of the squared slopes of the layers: a streamgraph."

	baseline := MRWiggleBaseline new.
	self refresh
]

{ #category : 'accessing - data' }
MRStackPlot >> xValues [

	^ x
]

{ #category : 'accessing' }
MRStackPlot >> xValues: aCollection layers: aCollectionOfCollections [
	"Set the x values and the layers to stack: one collection of numbers per layer, one number per x. A single collection of numbers is one layer."

	x := aCollection asArray.
	ys := aCollectionOfCollections.
	self refresh
]
