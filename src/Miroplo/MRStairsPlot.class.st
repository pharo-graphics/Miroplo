"
I am a step curve of a `MRChart`: one horizontal step per value, between two consecutive `binEdges`, joined by vertical risers. I suit data that is constant over intervals, such as a histogram computed beforehand. I draw one `MRPolygonPatch`: an open outline, or a closed and filled polygon after `displayedAsAreas`.

## Examples

```
MRStairsPlot examplePlotType.
MRStairsPlot exampleStairsDemo.
MRStairsPlot exampleInteraction
```

## Design Rationale

- Unlike a line through points, my values hold over intervals: there is one more edge than values, and the edges default to 0, 1, 2, ...
- `bottom:` sets where the outline starts and ends: a number (0 by default), one value per step for a bottom that varies (the outline then comes back along it), or nil for no vertical lines at both ends. Autoscaling adds no margin beyond the lowest bottom value, so steps stand on the axis as bars do.
- `color:` colors what I show: the outline when I am not filled, the fill when I am. A filled curve has no outline unless `lineWidth:` is given; `faceColor:` and `edgeColor:` set the fill and the outline one at a time.
- `beHorizontal` puts the edges on the y axis, keeping the same vocabulary.
- Like all patches, I am drawn above the grid.

## Usage

1. `MRStairsPlot class>>values:` (edges 0, 1, 2, ...) and `MRStairsPlot class>>values:binEdges:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. My chart reads my polygon (`patches`) for autoscaling and my `legendEntries` (a rectangle drawn as my outline or fill).

## Implementation Notes

- My vertices follow the outline of a step patch: with a number as bottom, (e0, b), (e0, v1), (e1, v1), (e1, v2), ... (en, vn), (en, b); some vertices repeat, which draws nothing more.
- I have one slot and setter per option, hence many slots.
- Not supported yet: hatches, NaN values splitting the curve.

## Invariants and Assumptions

- There is one more edge than values, and a bottom collection has one value per step; `values:binEdges:` changes both at once.
"
Class {
	#name : 'MRStairsPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'values',
		'color',
		'faceColor',
		'edgeColor',
		'lineWidth',
		'lineStyle',
		'isHorizontal',
		'bottom',
		'isFilled',
		'binEdges'
	],
	#category : 'Miroplo-Stairs',
	#package : 'Miroplo',
	#tag : 'Stairs'
}

{ #category : 'base examples' }
MRStairsPlot class >> baseEightSteps [
	"Eight steps between the edges 0 to 8."

	<baseExample>
	^ MRStairsPlot values: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 )
]

{ #category : 'base examples' }
MRStairsPlot class >> baseStepHistogram [
	"The counts of 5000 normal samples drawn as steps on their 20 bin edges."

	<baseExample>
	^ MRStairsPlot values: MRStairsPlot stepHistogramCounts binEdges: MRStairsPlot stepHistogramEdges
]

{ #category : 'private - demo' }
MRStairsPlot class >> curveStepsOf: aBlock label: aString [
	"Answer steps of the values of aBlock at the middles of the bins 0 to 12, without bottom, labeled aString."

	^ (self values: ((0 to: 11) collect: [ :index | aBlock value: index + (1 / 2) ]) binEdges: (0 to: 12))
		  openEnds;
		  label: aString;
		  yourself
]

{ #category : 'examples' }
MRStairsPlot class >> exampleInteraction [
	"Interaction handlers on step curves: hover one to thicken it, click it to see its name in the title."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart title: 'Click a step curve'.
	{
		self instanceSineSteps.
		self instanceCosineSteps.
		self instanceHalfSineSteps } do: [ :stairs |
			chart addPlotter: stairs.
			stairs
				whenPatch: BlMouseEnterEvent do: [ :event :polygon | polygon border: (BlBorder paint: polygon border paint width: 4) ];
				whenPatch: BlMouseLeaveEvent do: [ :event :polygon | stairs paint: polygon ];
				whenPatch: BlClickEvent do: [ :event :polygon | chart title: ('clicked: {1}' format: { stairs legendEntries first key }) ] ].
	chart legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Stairs interaction'
]

{ #category : 'examples' }
MRStairsPlot class >> examplePlotType [
	"Reproduce the plot type stairs(values): eight steps in a chart of fixed limits and ticks, with a grid."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceEightSteps.
	chart
		xLimits: #( 0 8 );
		xTicks: (1 to: 7);
		yLimits: #( 0 8 );
		yTicks: (1 to: 7);
		grid: true.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'stairs(values)'
]

{ #category : 'examples' }
MRStairsPlot class >> exampleStairsDemo [
	"Reproduce the gallery 'Stairs Demo': step histograms with a modified bottom or none, filled and horizontal steps, and steps over given edges in fixed limits."

	<example>
	| figure |
	figure := MRFigure rows: 3 columns: 1.
	figure extent: 600 @ 900.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceStepHistogram;
			 addPlotter: self instanceStepHistogramOnABottom;
			 addPlotter: self instanceStepHistogramWithoutBottom;
			 title: 'Step Histograms';
			 legend;
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceFilledSteps;
			 addPlotter: self instanceHorizontalSteps;
			 title: 'Filled histogram';
			 legend;
			 yourself);
		chartAtRow: 3 column: 1 put: (MRChart new
			 addPlotter: self instancePyramidSteps;
			 xLimits: #( 0 7 );
			 yLimits: #( -1 5 );
			 title: 'MRStairsPlot plotter';
			 legend;
			 yourself).
	^ figure show: 'stairs_demo'
]

{ #category : 'instances' }
MRStairsPlot class >> instanceCosineSteps [
	"Answer steps following a cosine on 12 bins, without bottom, labeled cos."

	<sampleInstance>
	^ self curveStepsOf: [ :each | (each / 2) cos ] label: 'cos'
]

{ #category : 'instances' }
MRStairsPlot class >> instanceEightSteps [
	"Plot types: stairs(values), eight steps drawn 2.5 points wide."

	<sampleInstance>
	^ (self values: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 ))
		  lineWidth: 2.5;
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instanceFilledSteps [
	"Gallery: Stairs Demo (stairs_demo), second chart: filled steps of heights 1 to 5 between the edges 0 to 5 (see `MRStairsPlot>>displayedAsAreas`)."

	<sampleInstance>
	^ (self values: (1 to: 5))
		  displayedAsAreas;
		  label: 'Filled histogram w/ automatic edges';
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instanceHalfSineSteps [
	"Answer steps following half a sine on 12 bins, without bottom, labeled half sin."

	<sampleInstance>
	^ self curveStepsOf: [ :each | (each / 2) sin / 2 ] label: 'half sin'
]

{ #category : 'instances' }
MRStairsPlot class >> instanceHorizontalSteps [
	"Gallery: Stairs Demo (stairs_demo), second chart: steps along the y axis over the edges 2 to 7 (see `MRStairsPlot>>beHorizontal`)."

	<sampleInstance>
	^ (self values: ((1 to: 5) collect: [ :each | each * 0.3 ]) binEdges: (2 to: 7))
		  beHorizontal;
		  label: 'Histogram w/ horizontal orientation';
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instancePyramidSteps [
	"Gallery: Stairs Demo (stairs_demo), third chart: steps of heights 1, 2, 3, 2 and 1 over the edges 1 to 6."

	<sampleInstance>
	^ (self values: #( 1 2 3 2 1 ) binEdges: (1 to: 6))
		  label: 'Plotter added to the chart';
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instanceSineSteps [
	"Answer steps following a sine on 12 bins, without bottom, labeled sin."

	<sampleInstance>
	^ self curveStepsOf: [ :each | (each / 2) sin ] label: 'sin'
]

{ #category : 'instances' }
MRStairsPlot class >> instanceStepHistogram [
	"Gallery: Stairs Demo (stairs_demo), first chart: the counts of 5000 normal samples drawn as a step histogram on their 20 edges."

	<sampleInstance>
	^ (self stepHistogramShiftedBy: 0)
		  label: 'Simple histogram';
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instanceStepHistogramOnABottom [
	"Gallery: Stairs Demo (stairs_demo), first chart: the same step histogram shifted by 5, standing on a bottom at 50 (see `MRStairsPlot>>bottom:`)."

	<sampleInstance>
	^ (self stepHistogramShiftedBy: 5)
		  bottom: 50;
		  label: 'Modified bottom';
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instanceStepHistogramWithoutBottom [
	"Gallery: Stairs Demo (stairs_demo), first chart: the same step histogram shifted by 10, without bottom, so without its outer edges."

	<sampleInstance>
	^ (self stepHistogramShiftedBy: 10)
		  openEnds;
		  label: 'No edges';
		  yourself
]

{ #category : 'instances' }
MRStairsPlot class >> instanceSteps [
	"Answer steps of heights 1, 3, 2 and 4 between the edges 0 to 4."

	<sampleInstance>
	^ self values: #( 1 3 2 4 )
]

{ #category : 'description' }
MRStairsPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #shape)
		option: #outlines send: #displayedAsOutlines;
		option: #areas send: #displayedAsAreas;
		default: #outlines;
		help: 'Draw only the outline of the steps, or fill the area between them and the bottom.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Put the bin edges on the x axis, or lay the steps along the x axis with the edges on the y axis.'.
	(aBuilder number: #bottom:)
		default: 0;
		step: 1;
		showing: #( 0 2 );
		baseExample: self class >> #baseEightSteps;
		help: 'Start and end the outline at this value: the steps stand on it.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the outline solid, with dashes, dots, or both.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0.5;
		maximum: 10;
		step: 0.5;
		showing: #( 1 3 );
		help: 'Set the width of the outline, in points. Filled steps have no outline unless it is given.'.
	(aBuilder color: #color:)
		showing: {
			Color orange.
			Color gray };
		help:
			'Set the color of the outline, or of the fill when the steps are filled. Without it, the steps take the next color of the palette of their chart.'.
	(aBuilder color: #edgeColor:)
		showing: { Color black };
		help: 'Set the color of the outline only, also when the steps are filled.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRStairsPlot class >> stepHistogramCounts [
	"Answer the counts of 5000 normal samples (mean 5, deviation 3) in the bins of the step histograms of the gallery stairs demo."

	| random |
	random := Random seed: 0.
	^ MRHistogramBinning
		  countsOf: ((1 to: 5000) collect: [ :each | random nextNormalMean: 5 deviation: 3 ])
		  weights: MRNoWeights new
		  in: self stepHistogramEdges
]

{ #category : 'private - demo' }
MRStairsPlot class >> stepHistogramEdges [
	"Answer the 20 edges of the step histograms of the gallery stairs demo, from 0 to 10."

	^ self linspaceFrom: 0 to: 10 count: 20
]

{ #category : 'private - demo' }
MRStairsPlot class >> stepHistogramShiftedBy: aNumber [
	"Answer the step histogram of the gallery stairs demo, its edges shifted by aNumber."

	^ self values: self stepHistogramCounts binEdges: (self stepHistogramEdges collect: [ :each | each + aNumber ])
]

{ #category : 'instance creation' }
MRStairsPlot class >> values: aCollectionOfNumbers [
	"Answer steps of the heights aCollectionOfNumbers between the edges 0, 1, 2, ..."

	^ self new
		  values: aCollectionOfNumbers;
		  yourself
]

{ #category : 'instance creation' }
MRStairsPlot class >> values: aCollectionOfNumbers binEdges: anotherCollectionOfNumbers [
	"Answer steps of the heights aCollectionOfNumbers between the bin edges anotherCollectionOfNumbers, one more than the heights."

	^ self new
		  values: aCollectionOfNumbers binEdges: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'options' }
MRStairsPlot >> beHorizontal [
	"Put my edges on the y axis and my values on the x axis, keeping the same vocabulary."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRStairsPlot >> beVertical [
	"Put my edges on the x axis and my values on the y axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - data' }
MRStairsPlot >> binEdges [
	"Answer the edges of the bins: the given ones, or 0, 1, 2, ... one more than the values. As MRHistogramPlot>>binEdges."

	^ binEdges ifNil: [ (0 to: values size) asArray ]
]

{ #category : 'accessing - data' }
MRStairsPlot >> binEdges: aCollection [
	"Set the edges of the bins, one more than the values. As MRHistogramPlot>>binEdges:."

	binEdges := aCollection asArray.
	self refresh
]

{ #category : 'accessing - options' }
MRStairsPlot >> bottom [
	"Answer where my outline starts and ends: a number, one value per step, or nil."

	^ bottom
]

{ #category : 'accessing - options' }
MRStairsPlot >> bottom: aNumberOrCollection [
	"Set where the outline starts and ends: a number (0 by default), or one value per step for a varying bottom. As MRHistogramPlot>>bottom:."

	bottom := aNumberOrCollection.
	self refresh
]

{ #category : 'accessing - style' }
MRStairsPlot >> color [

	^ color
]

{ #category : 'accessing' }
MRStairsPlot >> color: aColor [
	"Set the color of the outline, or of the fill when I am filled."

	color := aColor.
	self refresh
]

{ #category : 'private - computing' }
MRStairsPlot >> compute [
	"Check that there is one more edge than values, and one bottom value per step when the bottom is a collection."

	self binEdges size = (values size + 1) ifFalse: [
		^ self error: ('{1} edges for {2} values: there must be one more edge than values' format: {
			   self binEdges size.
			   values size }) ].
	((self isMany: bottom) and: [ bottom size ~= values size ]) ifTrue: [
		^ self error: ('the bottom has {1} values for {2} steps' format: {
			   bottom size.
			   values size }) ]
]

{ #category : 'options' }
MRStairsPlot >> defaultLineWidth [
	"Draw an outline of 1 point when I am not filled, and none when I am, the default."

	lineWidth := nil.
	self refresh
]

{ #category : 'options' }
MRStairsPlot >> displayedAsAreas [
	"Fill the area between the steps and my bottom. As MRHistogramPlot>>displayedAsAreas."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRStairsPlot >> displayedAsOutlines [
	"Draw only the outline of the steps, the default. As MRHistogramPlot>>displayedAsOutlines."

	isFilled := false.
	self refresh
]

{ #category : 'accessing - style' }
MRStairsPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing' }
MRStairsPlot >> edgeColor: aColor [
	"Set the color of the outline."

	edgeColor := aColor.
	self refresh
]

{ #category : 'accessing - style' }
MRStairsPlot >> faceColor [

	^ faceColor
]

{ #category : 'accessing' }
MRStairsPlot >> faceColor: aColor [
	"Set the fill color, used when I am filled."

	faceColor := aColor.
	self refresh
]

{ #category : 'initialization' }
MRStairsPlot >> initialize [

	super initialize.
	values := #(  ).
	bottom := 0.
	isHorizontal := false.
	isFilled := false.
	lineStyle := #solid
]

{ #category : 'testing' }
MRStairsPlot >> isFilled [
	"Answer whether the area under my steps is filled (see displayedAsAreas)."

	^ isFilled
]

{ #category : 'accessing - options' }
MRStairsPlot >> isHorizontal [
	"Answer whether my edges are on the y axis (see beHorizontal)."

	^ isHorizontal
]

{ #category : 'axes' }
MRStairsPlot >> legendEntries [
	"Answer my label with a rectangle filled and outlined as my steps."

	(label isNil or: [ patches isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> (BlElement new
		    extent: 20 @ 10;
		    in: [ :swatch | self paint: swatch ];
		    yourself)) }
]

{ #category : 'accessing - style' }
MRStairsPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRStairsPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRStairsPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the outline in points."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRStairsPlot >> newPatches [
	"Answer my outline: an open polygon, or a closed one when I am filled."

	| polygon |
	values isEmpty ifTrue: [ ^ #(  ) ].
	polygon := MRPolygonPatch new
		           plotter: self;
		           dataset: 1;
		           closed: isFilled;
		           dataVertices: (self vertices collect: [ :each | self oriented: each ]);
		           yourself.
	self paint: polygon.
	patchHandlers do: [ :each | self addHandler: each to: polygon ].
	^ { polygon }
]

{ #category : 'options' }
MRStairsPlot >> openEnds [
	"Leave the ends of the outline open, without vertical lines down to a bottom."

	bottom := nil.
	self refresh
]

{ #category : 'private - computing' }
MRStairsPlot >> oriented: aPoint [
	"Answer aPoint, given as (edge @ value), in data coordinates: swapped when I am horizontal."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRStairsPlot >> outlineColor [
	"Answer the color of my outline: the edge color, else my color when I am not filled (it is the fill color when I am), else the color my chart gave me."

	edgeColor ifNotNil: [ ^ edgeColor ].
	(isFilled not and: [ color isNotNil ]) ifTrue: [ ^ color ].
	^ defaultColors first
]

{ #category : 'private - style' }
MRStairsPlot >> outlineWidth [
	"Answer the width of my outline in points: the given one, else 1 when I am not filled and 0 (no outline) when I am."

	lineWidth ifNotNil: [ ^ lineWidth ].
	^ isFilled
		  ifTrue: [ 0 ]
		  ifFalse: [ 1 ]
]

{ #category : 'private - style' }
MRStairsPlot >> paint: anElement [
	"Give anElement my fill (transparent unless I am filled) and my outline."

	anElement background: (isFilled
		 ifTrue: [ self paintOf: (faceColor ifNil: [ color ifNil: [ defaultColors first ] ]) ]
		 ifFalse: [ Color transparent ]).
	self outlineWidth isZero ifTrue: [ ^ self ].
	anElement border: (self strokeColor: (self paintOf: self outlineColor) width: self outlineWidth style: lineStyle)
]

{ #category : 'private - style' }
MRStairsPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'axes' }
MRStairsPlot >> stickyValuesOn: anAxis [
	"Answer the lowest value of my bottom on my value axis: autoscaling adds no margin beyond it."

	| valueAxis |
	valueAxis := isHorizontal
		             ifTrue: [ #x ]
		             ifFalse: [ #y ].
	(bottom isNil or: [ anAxis ~= valueAxis ]) ifTrue: [ ^ #(  ) ].
	^ (self isMany: bottom)
		  ifTrue: [ { bottom min } ]
		  ifFalse: [ { bottom } ]
]

{ #category : 'options' }
MRStairsPlot >> unitBins [
	"Put the edges of the bins at 0, 1, 2, ..., the default."

	binEdges := nil.
	self refresh
]

{ #category : 'accessing - data' }
MRStairsPlot >> values [
	"Answer the heights of the steps, one per bin."

	^ values
]

{ #category : 'accessing - data' }
MRStairsPlot >> values: aCollectionOfNumbers [
	"Set the heights of the steps, one per bin."

	values := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'accessing - data' }
MRStairsPlot >> values: aCollectionOfNumbers binEdges: aCollectionOrNil [
	"Set the heights of the steps and the edges of their bins at once."

	values := aCollectionOfNumbers asArray.
	binEdges := aCollectionOrNil ifNotNil: [ aCollectionOrNil asArray ].
	self refresh
]

{ #category : 'private - computing' }
MRStairsPlot >> vertices [
	"Answer the vertices of my outline, as (edge @ value) before orientation: up from the bottom, along each step, and down to the bottom; along the bottom back when it varies, or without the vertical ends when there is none."

	| xs ys bottoms |
	xs := self binEdges flatCollect: [ :each |
		      {
			      each.
			      each } ].
	ys := values flatCollect: [ :each |
		      {
			      each.
			      each } ].
	bottom ifNil: [ ys := { ys first } , ys , { ys last } ].
	(self isMany: bottom)
		ifTrue: [
			bottoms := (bottom flatCollect: [ :each |
				            {
					            each.
					            each } ]) reversed.
			ys := { bottoms last } , ys , {
				      bottoms first.
				      bottoms first } , bottoms , { bottoms last }.
			xs := xs , xs reversed ]
		ifFalse: [ bottom ifNotNil: [ ys := { bottom } , ys , { bottom } ] ].
	^ xs with: ys collect: [ :edge :value | edge @ value ]
]
