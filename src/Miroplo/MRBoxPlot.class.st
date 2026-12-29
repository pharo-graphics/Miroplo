"
I am a box plot of one or several datasets in a `MRChart`: for each dataset, a box from the first to the third quartile crossed by the median, whiskers to the most extreme data within 1.5 interquartile ranges, caps at their ends, and the fliers beyond them as markers. I get the numbers from `MRBoxStatistics` and draw them with `MRPolygonPatch` lines and boxes and `MRMarkerPatch` fliers and means.

## Examples

```
MRBoxPlot exampleBoxPlotDemo.
MRBoxPlot exampleInteraction.
MRBoxPlot examplePlotType.
MRBoxPlotSeabornExamples exampleTitanicDodged
```

## Design Rationale

- A letter-value plot (seaborn's boxenplot) is not a class of its own: `showLetterValues` draws, instead of whiskers, one box per letter value of Tukey (the fourths, that is the quartiles, then the eighths, sixteenths...: each leaves half of the remaining tails out), each narrower and lighter than the one inside it, and as fliers the values beyond the last one (`MRBoxStatistics>>letterValuesTo:`); their number grows with the size of each dataset (Tukey's rule, `automaticLetterValueDepth`) unless `letterValueDepth:` fixes it. `showWhiskers` comes back to the default.
- I speak the vocabulary of the plotters of the Studio: `displayedAsAreas` / `displayedAsOutlines`, `beHorizontal` / `beVertical`, show/hide pairs (`showNotches`, `showMeans`, `showFliers`, `showCaps`, `showBoxes` and their `hide…`), `meansAsLines` / `meansAsMarkers`, `positionLabels:`, `dodgedAt:among:` and the line styles of `TMRLineStyled`. My settings are Booleans and objects, never Symbols.
- How far the whiskers reach is an `MRWhiskers` object chosen by `whiskersAtInterquartileRanges:`, `whiskersAtPercentiles:to:` or `whiskersAtExtrema`.
- Styles are messages: `color:` (face and edge), `faceColor:`, `edgeColor:` (outline, whiskers, caps), `medianColor:`, `meanColor:`, `flierColor:`, `flierFaceColor:`, `flierSize:`, `flierMarker:`, `lineWidth:`, `whiskerLineWidth:`. The defaults are those of matplotlib: black outlines and whiskers, the face in the color my chart gives me, the median and the mean in the second and third colors of the palette.
- I keep the patches of each part apart (`parts` at `#boxes`, `#medians`, `#whiskers`, `#caps`, `#fliers`, `#means`) and draw them in that layered order: whiskers and caps under the boxes, medians and means over them.
- I work in (position @ value) and swap the coordinates once, in `oriented:`, so horizontal boxes need no other code.
- I put a tick at each position (`managedTicksOn:`) and require half a unit around the extreme positions (`requiredValuesOn:`), which autoscaling does not go past. Ticks fixed with `xTicks:` win.

## Usage

1. `MRBoxPlot class>>values:` gives me a collection of numbers (one box) or a collection of such collections (one box per collection), and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`). `MRBoxPlot class>>groups:labels:` answers one dodged box plot per group, as seaborn's hue.
2. My setters rebuild me: `compute` asks `MRBoxStatistics` for the statistics of each dataset, `newPatches` builds the parts.
3. `statistics` answers them, one per dataset; each patch knows its `dataset` index, so a handler given to `whenPatch:do:` finds the box it belongs to.

## Implementation Notes

- The notched box is a ten-vertex polygon narrowed to half its width at the median, between `confidenceLow` and `confidenceHigh`.
- Default widths are 0.15 times the span of the positions, clipped between 0.15 and 0.5. A dodged box plot draws its boxes 1/count as wide, shifted from the position (`drawnPositionAt:`).

## Invariants and Assumptions

- Each dataset has at least one number. `positions:` and per-dataset settings have one entry per dataset.
"
Class {
	#name : 'MRBoxPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'datasets',
		'statistics',
		'positions',
		'widths',
		'capWidths',
		'whiskers',
		'parts',
		'flierMarker',
		'isHorizontal',
		'faceColor',
		'edgeColor',
		'medianColor',
		'meanColor',
		'flierColor',
		'flierFaceColor',
		'flierSize',
		'lineWidth',
		'lineStyle',
		'whiskerLineWidth',
		'dodgeIndex',
		'dodgeCount',
		'showsMeansAsLines',
		'showsFliers',
		'showsMeans',
		'showsBoxes',
		'showsCaps',
		'isNotched',
		'positionLabels',
		'isFilled',
		'showsLetterValues',
		'letterValueDepth',
		'hasFixedLetterValueDepth'
	],
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'examples' }
MRBoxPlot class >> baseOutliers [
	"One box of the gallery data: values between 0 and 100, a peak at 50, and outliers on both sides."

	<baseExample>
	^ self outlierDemoBox
]

{ #category : 'examples' }
MRBoxPlot class >> baseThreeBoxes [
	"Three boxes of normal samples of growing spread."

	<baseExample>
	| random |
	random := Random seed: 3.
	^ MRBoxPlot values:
		  ((1 to: 3) collect: [ :each | (1 to: 200) collect: [ :index | random nextNormalMean: each deviation: each / 2 ] ])
]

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

{ #category : 'instance creation' }
MRBoxPlot class >> groups: someGroups labels: someStrings [
	"Answer one filled box plot per group of someGroups, dodged side by side at the positions 1, 2, 3, ... labeled someStrings: each group holds one collection of numbers per position. Add them all to a chart, which gives each the next color of its palette. As seaborn's hue."

	^ someGroups withIndexCollect: [ :each :index |
		  (self values: each)
			  widths: 0.8;
			  displayedAsAreas;
			  dodgedAt: index among: someGroups size;
			  positionLabels: someStrings;
			  yourself ]
]

{ #category : 'instances' }
MRBoxPlot class >> instanceBasic [
	"Gallery: Boxplots (boxplot_demo), first chart: a basic box plot of data with outliers."

	<sampleInstance>
	^ self outlierDemoBox
]

{ #category : 'instances' }
MRBoxPlot class >> instanceDiamondFliers [
	"Gallery: Boxplots (boxplot_demo), third chart: the same data with the outliers drawn as filled green diamonds (see `MRBoxPlot>>flierMarker:`)."

	<sampleInstance>
	^ self outlierDemoBox
		  flierMarker: MRMarker diamond;
		  flierColor: (MRQualitativePalette set1 colorAt: 3);
		  flierFaceColor: (MRQualitativePalette set1 colorAt: 3);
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
		  displayedAsAreas;
		  hideFliers;
		  faceColor: color;
		  edgeColor: light;
		  medianColor: light;
		  lineWidth: 0.5;
		  whiskerLineWidth: 1.5;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceHorizontal [
	"Gallery: Boxplots (boxplot_demo), fifth chart: the same data in a horizontal box, the outliers drawn as filled red squares (see `MRBoxPlot>>beHorizontal`)."

	<sampleInstance>
	^ self outlierDemoBox
		  flierMarker: MRMarker square;
		  flierColor: (MRQualitativePalette set1 colorAt: 1);
		  flierFaceColor: (MRQualitativePalette set1 colorAt: 1);
		  beHorizontal;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceLabeledBoxes [
	"Answer the three filled boxes of `MRBoxPlot class>>instanceThreeBoxes`, with their means and the names A, B and C as position labels, so that handlers can tell their parts and statistics."

	<sampleInstance>
	^ self instanceThreeBoxes
		  displayedAsAreas;
		  showMeans;
		  positionLabels: self labeledBoxNames;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceNotched [
	"Gallery: Boxplots (boxplot_demo), second chart: the same data in a notched box, narrowed around the median (see `MRBoxPlot>>showNotches`)."

	<sampleInstance>
	^ self outlierDemoBox
		  showNotches;
		  yourself
]

{ #category : 'instances' }
MRBoxPlot class >> instanceShortWhiskers [
	"Gallery: Boxplots (boxplot_demo), sixth chart: the horizontal box with whiskers reaching 0.75 times the interquartile range, so that more values are outliers (see `MRBoxPlot>>whiskersAtInterquartileRanges:`)."

	<sampleInstance>
	^ self instanceHorizontal
		  whiskersAtInterquartileRanges: 0.75;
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
		  hideFliers;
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

{ #category : 'description' }
MRBoxPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for box plots."

	(aBuilder choice: #display)
		option: #outlines send: #displayedAsOutlines;
		option: #areas send: #displayedAsAreas;
		default: #outlines;
		help: 'Draw only the outline of the boxes, or fill them with their face color.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stand the boxes up, or lay them along the x axis.'.
	(aBuilder choice: #summary)
		option: #whiskers send: #showWhiskers;
		option: #letterValues send: #showLetterValues;
		default: #whiskers;
		help: 'Draw a box and whiskers, or a box per letter value (fourths, eighths, sixteenths...) as seaborn''s boxenplot.'.
	(aBuilder number: #letterValueDepth:)
		default: 4;
		minimum: 1;
		maximum: 8;
		step: 1;
		showing: #( 2 6 );
		baseExample: MRBoxPlotSeabornExamples class >> #baseSeabornTitanicLetterValues;
		help: 'Draw this many letter values for every dataset, instead of a number growing with its size.'.
	(aBuilder number: #whiskersAtInterquartileRanges:)
		default: 1.5;
		minimum: 0;
		maximum: 5;
		step: 0.25;
		showing: #( 0.75 3 );
		help: 'Make the whiskers reach this many interquartile ranges beyond the quartiles; more values are fliers with less.'.
	(aBuilder choice: #notches)
		option: #hidden send: #hideNotches;
		option: #shown send: #showNotches;
		default: #hidden;
		help: 'Narrow the boxes around their medians over the confidence interval of the median, or not.'.
	(aBuilder choice: #fliers)
		option: #shown send: #showFliers;
		option: #hidden send: #hideFliers;
		default: #shown;
		help: 'Draw the values beyond the whiskers as markers, or not.'.
	(aBuilder choice: #caps)
		option: #shown send: #showCaps;
		option: #hidden send: #hideCaps;
		default: #shown;
		help: 'Draw a cap at the end of each whisker, or not.'.
	(aBuilder choice: #boxes)
		option: #shown send: #showBoxes;
		option: #hidden send: #hideBoxes;
		default: #shown;
		help: 'Draw the boxes, or only their whiskers, medians, means and fliers.'.
	(aBuilder choice: #means)
		option: #hidden send: #hideMeans;
		option: #shown send: #showMeans;
		default: #hidden;
		help: 'Draw the mean of each box, or not.'.
	(aBuilder choice: #meanStyle)
		option: #markers send: #meansAsMarkers;
		option: #lines send: #meansAsLines;
		default: #markers;
		help: 'Draw the shown means as triangles, or as dashed lines across the boxes.'.
	(aBuilder number: #widths:)
		default: 0.5;
		minimum: 0.1;
		maximum: 1.5;
		step: 0.1;
		showing: #( 0.3 0.9 );
		help: 'Set the width of the boxes, in data units.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw the faces and the edges of the boxes in this color.'.
	(aBuilder color: #faceColor:)
		showing: { Color gray };
		help: 'Fill the boxes with this color, when they are displayed as areas.'.
	(aBuilder color: #edgeColor:)
		showing: { Color black };
		help: 'Draw the outlines of the boxes, the whiskers and the caps in this color.'.
	(aBuilder color: #medianColor:)
		showing: { Color red };
		help: 'Draw the medians in this color.'.
	(aBuilder color: #flierColor:)
		showing: { Color red };
		help: 'Outline the fliers in this color.'.
	(aBuilder number: #flierSize:)
		default: 6;
		minimum: 1;
		maximum: 20;
		step: 1;
		showing: #( 3 10 );
		help: 'Set the size of the flier markers, in points.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1 3 );
		help: 'Set the width of the outlines and the medians, in points.'.
	(aBuilder number: #whiskerLineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1 3 );
		help: 'Set the width of the whiskers and the caps, in points.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the lines solid, with dashes, dots, or both.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRBoxPlot class >> values: aCollection [
	"Answer boxes of the data aCollection (a collection of numbers for one box, or one collection per box) at the positions 1, 2, 3, ..."

	^ self new
		  values: aCollection;
		  yourself
]

{ #category : 'private - computing' }
MRBoxPlot >> addLetterValuePartsOf: aStatistics dataset: anIndex [
	"Add the boxes of the letter values of the dataset anIndex, the outermost first so that the inner ones are drawn over it, then its median and the values beyond its last letter value."

	| position half depth letterValues color |
	position := self drawnPositionAt: anIndex.
	half := (self widths at: anIndex) / dodgeCount / 2.
	depth := self letterValueDepthOf: aStatistics.
	letterValues := aStatistics letterValuesTo: depth.
	color := self faceColorAt: anIndex.
	depth to: 1 by: -1 do: [ :k |
		| boxHalf box ends |
		ends := letterValues at: k.
		boxHalf := half * (1 - (k - 1 / (depth + 1))).
		box := self
			       newPolygon: {
				       (position - boxHalf @ ends first).
				       (position + boxHalf @ ends first).
				       (position + boxHalf @ ends last).
				       (position - boxHalf @ ends last) }
			       closed: true
			       dataset: anIndex.
		box
			background: (self paintOf: (color mixed: 1 - (k - 1 / depth * 0.85) with: Color white));
			border: (self strokeOf: Color white width: lineWidth).
		(parts at: #boxes) add: box ].
	(parts at: #medians) add: (self
		 newLine: {
			 (position - half @ aStatistics median).
			 (position + half @ aStatistics median) }
		 stroke: (self strokeOf: self medianColorOrDefault width: lineWidth * 1.5)
		 dataset: anIndex).
	showsFliers ifTrue: [
		(parts at: #fliers) addAll:
			((aStatistics fliersBeyondLetterValuesTo: depth) collect: [ :each | self newFlierAt: position @ each dataset: anIndex ]) ]
]

{ #category : 'private - computing' }
MRBoxPlot >> addPartsOf: aStatistics dataset: anIndex [
	"Add the patches of the box anIndex to my parts, in (position @ value) coordinates: a box and whiskers, or its letter-value boxes."

	showsLetterValues ifTrue: [ ^ self addLetterValuePartsOf: aStatistics dataset: anIndex ].
	self addWhiskerPartsOf: aStatistics dataset: anIndex
]

{ #category : 'private - computing' }
MRBoxPlot >> addWhiskerPartsOf: aStatistics dataset: anIndex [
	"Add the box, whiskers, caps, median, mean and fliers of the dataset anIndex to my parts, in (position @ value) coordinates."

	| position width half capHalf medianHalf whiskerStroke |
	position := self drawnPositionAt: anIndex.
	width := (self widths at: anIndex) / dodgeCount.
	half := width / 2.
	capHalf := (capWidths ifNil: [ width / 2 ] ifNotNil: [ (self setting: capWidths at: anIndex) / dodgeCount ]) / 2.
	medianHalf := isNotched
		              ifTrue: [ half / 2 ]
		              ifFalse: [ half ].
	whiskerStroke := self strokeOf: (self edgeColorAt: anIndex) width: self whiskerLineWidth.
	(parts at: #whiskers)
		add: (self
			 newLine: {
				 (position @ aStatistics q1).
				 (position @ aStatistics whiskerLow) }
			 stroke: whiskerStroke
			 dataset: anIndex);
		add: (self
			 newLine: {
				 (position @ aStatistics q3).
				 (position @ aStatistics whiskerHigh) }
			 stroke: whiskerStroke
			 dataset: anIndex).
	showsCaps ifTrue: [
		(parts at: #caps)
			add: (self
				 newLine: {
					 (position - capHalf @ aStatistics whiskerLow).
					 (position + capHalf @ aStatistics whiskerLow) }
				 stroke: whiskerStroke
				 dataset: anIndex);
			add: (self
				 newLine: {
					 (position - capHalf @ aStatistics whiskerHigh).
					 (position + capHalf @ aStatistics whiskerHigh) }
				 stroke: whiskerStroke
				 dataset: anIndex) ].
	showsBoxes ifTrue: [
		(parts at: #boxes) add: (self
			 newBoxOf: aStatistics
			 at: position
			 half: half
			 dataset: anIndex) ].
	(parts at: #medians) add: (self
		 newLine: {
			 (position - medianHalf @ aStatistics median).
			 (position + medianHalf @ aStatistics median) }
		 stroke: (self strokeOf: self medianColorOrDefault width: lineWidth)
		 dataset: anIndex).
	showsMeans ifTrue: [
		(parts at: #means) add: (self
			 newMeanOf: aStatistics
			 at: position
			 half: half
			 dataset: anIndex) ].
	showsFliers ifTrue: [
		(parts at: #fliers) addAll: (aStatistics fliers collect: [ :each | self newFlierAt: position @ each dataset: anIndex ]) ]
]

{ #category : 'configuring' }
MRBoxPlot >> automaticLetterValueDepth [
	"Draw for each dataset as many letter values as Tukey's rule gives for its size (about 8 values left in each tail), the default."

	hasFixedLetterValueDepth := false.
	self refresh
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
MRBoxPlot >> capWidths [

	^ capWidths
]

{ #category : 'accessing' }
MRBoxPlot >> capWidths: aNumberOrCollection [
	"Set the width of the caps in data units (half the width of the boxes by default)."

	capWidths := aNumberOrCollection.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> color: aColorOrCollection [
	"Set the face and the edge color of the boxes: one for all boxes or one per box."

	faceColor := aColorOrCollection.
	edgeColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRBoxPlot >> compute [

	statistics := datasets collect: [ :each | MRBoxStatistics of: each whiskers: whiskers ]
]

{ #category : 'private - style' }
MRBoxPlot >> cycleColor [
	"Answer the color my chart gave me from its palette, or the first color of my palette before I am in a chart."

	^ defaultColors ifNil: [ self paletteColorAt: 1 ] ifNotNil: [ :colors | colors first ]
]

{ #category : 'options' }
MRBoxPlot >> displayedAsAreas [
	"Fill the boxes with their face color, the color of my chart's palette by default."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> displayedAsOutlines [
	"Draw only the outline of the boxes, the default."

	isFilled := false.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> dodgeCount [

	^ dodgeCount
]

{ #category : 'accessing' }
MRBoxPlot >> dodgeIndex [

	^ dodgeIndex
]

{ #category : 'options' }
MRBoxPlot >> dodgedAt: anIndex among: aCount [
	"Make me the box plot anIndex of aCount drawn side by side at the same positions: each takes 1/aCount of the width, shifted so that the group is centered on the position. As seaborn's hue."

	dodgeIndex := anIndex.
	dodgeCount := aCount.
	self refresh
]

{ #category : 'private - computing' }
MRBoxPlot >> drawnPositionAt: anIndex [
	"Answer where the box anIndex is drawn: its position, shifted when I am dodged among other box plots."

	^ (self positions at: anIndex) + (dodgeIndex - (dodgeCount + 1 / 2) * (self widths at: anIndex) / dodgeCount)
]

{ #category : 'accessing' }
MRBoxPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing' }
MRBoxPlot >> edgeColor: aColorOrCollection [
	"Set the color of the outline of the boxes, of the whiskers and of the caps: one for all boxes or one per box (black by default)."

	edgeColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - style' }
MRBoxPlot >> edgeColorAt: anIndex [

	^ self setting: edgeColor at: anIndex
]

{ #category : 'accessing' }
MRBoxPlot >> faceColor [

	^ faceColor
]

{ #category : 'accessing' }
MRBoxPlot >> faceColor: aColorOrCollection [
	"Set the color filling the boxes when they are displayed as areas: one for all boxes or one per box (the color of my chart's palette by default)."

	faceColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - style' }
MRBoxPlot >> faceColorAt: anIndex [

	^ self setting: (faceColor ifNil: [ self cycleColor ]) at: anIndex
]

{ #category : 'accessing' }
MRBoxPlot >> flierColor [

	^ flierColor
]

{ #category : 'accessing' }
MRBoxPlot >> flierColor: aColor [
	"Set the color of the outline of the fliers (black by default)."

	flierColor := aColor.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> flierFaceColor [

	^ flierFaceColor
]

{ #category : 'accessing' }
MRBoxPlot >> flierFaceColor: aColor [
	"Set the color filling the fliers (none by default)."

	flierFaceColor := aColor.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> flierMarker [

	^ flierMarker
]

{ #category : 'accessing' }
MRBoxPlot >> flierMarker: aMarker [
	"Set the marker of the fliers, such as MRMarker diamond; MRMarker circle by default."

	self checkMarker: aMarker.
	flierMarker := aMarker.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> flierSize [

	^ flierSize
]

{ #category : 'accessing' }
MRBoxPlot >> flierSize: aNumberOfPoints [
	"Set the size of the flier markers, in points (6 by default)."

	flierSize := aNumberOfPoints.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> hideBoxes [
	"Draw only the whiskers, the caps, the medians, the means and the fliers."

	showsBoxes := false.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> hideCaps [
	"Draw the whiskers without caps."

	showsCaps := false.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> hideFliers [
	"Draw no value beyond the whiskers."

	showsFliers := false.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> hideMeans [
	"Draw no mean, the default."

	showsMeans := false.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> hideNotches [
	"Draw straight boxes, the default."

	isNotched := false.
	self refresh
]

{ #category : 'initialization' }
MRBoxPlot >> initialize [

	super initialize.
	datasets := #(  ).
	statistics := #(  ).
	whiskers := MRBoxStatistics defaultWhiskers.
	isNotched := false.
	isHorizontal := false.
	isFilled := false.
	showsMeans := false.
	showsMeansAsLines := false.
	showsFliers := true.
	showsCaps := true.
	showsBoxes := true.
	flierMarker := MRMarker circle.
	flierSize := 6.
	edgeColor := Color black.
	flierColor := Color black.
	lineWidth := 1.
	lineStyle := #solid.
	dodgeIndex := 1.
	dodgeCount := 1.
	parts := Dictionary new.
	showsLetterValues := false.
	letterValueDepth := 1.
	hasFixedLetterValueDepth := false
]

{ #category : 'accessing' }
MRBoxPlot >> isFilled [

	^ isFilled
]

{ #category : 'accessing' }
MRBoxPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'accessing' }
MRBoxPlot >> isNotched [

	^ isNotched
]

{ #category : 'axes' }
MRBoxPlot >> legendEntries [
	"Answer my label with a rectangle painted as my first box."

	(label isNil or: [ statistics isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> (BlElement new
		    extent: 20 @ 10;
		    in: [ :swatch | self paintBox: swatch dataset: 1 ];
		    yourself)) }
]

{ #category : 'configuring' }
MRBoxPlot >> letterValueDepth: anInteger [
	"Draw anInteger letter values for every dataset, instead of a number depending on its size (see automaticLetterValueDepth)."

	letterValueDepth := anInteger.
	hasFixedLetterValueDepth := true.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> letterValueDepthOf: aStatistics [
	"Answer the number of letter values drawn for the dataset of aStatistics."

	hasFixedLetterValueDepth ifTrue: [ ^ letterValueDepth ].
	^ aStatistics automaticLetterValueDepth
]

{ #category : 'accessing' }
MRBoxPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing' }
MRBoxPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRBoxPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the outlines of the boxes, of the medians and, unless whiskerLineWidth: says otherwise, of the whiskers and caps, in points (1 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'axes' }
MRBoxPlot >> managedTicksOn: anAxis [
	"Answer a tick at each of my positions on my position axis, labeled by my position labels, else by the position."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ nil ].
	^ self positions
		  with: (positionLabels ifNil: [ (MRTickLocator labelsFor: self positions) asArray ]) asArray
		  collect: [ :position :text | position -> text asString ]
]

{ #category : 'accessing' }
MRBoxPlot >> meanColor [

	^ meanColor
]

{ #category : 'accessing' }
MRBoxPlot >> meanColor: aColor [
	"Set the color of the means (the third color of my chart's palette by default)."

	meanColor := aColor.
	self refresh
]

{ #category : 'private - style' }
MRBoxPlot >> meanColorOrDefault [

	^ meanColor ifNil: [ self paletteColorAt: 3 ]
]

{ #category : 'options' }
MRBoxPlot >> meansAsLines [
	"Draw the shown means as dashed lines across the boxes."

	showsMeansAsLines := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> meansAsMarkers [
	"Draw the shown means as triangles, the default."

	showsMeansAsLines := false.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> medianColor [

	^ medianColor
]

{ #category : 'accessing' }
MRBoxPlot >> medianColor: aColor [
	"Set the color of the medians (the second color of my chart's palette by default)."

	medianColor := aColor.
	self refresh
]

{ #category : 'private - style' }
MRBoxPlot >> medianColorOrDefault [

	^ medianColor ifNil: [ self paletteColorAt: 2 ]
]

{ #category : 'private - computing' }
MRBoxPlot >> newBoxOf: aStatistics at: aPosition half: aHalfWidth dataset: anIndex [

	| left right inner points |
	left := aPosition - aHalfWidth.
	right := aPosition + aHalfWidth.
	inner := aHalfWidth / 2.
	points := isNotched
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
	^ (self newPolygon: points closed: true dataset: anIndex)
		  in: [ :box | self paintBox: box dataset: anIndex ];
		  yourself
]

{ #category : 'private - computing' }
MRBoxPlot >> newFlierAt: aPoint dataset: anIndex [

	^ self
		  paintMarker: (self
			   newMarker: flierMarker
			   at: aPoint
			   size: flierSize
			   dataset: anIndex)
		  face: flierFaceColor
		  edge: flierColor
]

{ #category : 'private - computing' }
MRBoxPlot >> newLine: somePoints stroke: aBorder dataset: anIndex [

	^ (self newPolygon: somePoints closed: false dataset: anIndex)
		  background: Color transparent;
		  border: aBorder;
		  yourself
]

{ #category : 'private - computing' }
MRBoxPlot >> newMarker: aMarker at: aPoint size: aNumberOfPoints dataset: anIndex [

	| patch |
	patch := MRMarkerPatch new
		         plotter: self;
		         dataset: anIndex;
		         index: anIndex;
		         dataPoint: (self oriented: aPoint);
		         area: aNumberOfPoints squared;
		         marker: aMarker;
		         yourself.
	patch updateShape.
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRBoxPlot >> newMeanOf: aStatistics at: aPosition half: aHalfWidth dataset: anIndex [
	"Answer the mean of a box: a dashed line across it, or a triangle."

	| color |
	color := self meanColorOrDefault.
	^ showsMeansAsLines
		  ifTrue: [
			  self
				  newLine: {
					  (aPosition - aHalfWidth @ aStatistics mean).
					  (aPosition + aHalfWidth @ aStatistics mean) }
				  stroke: (self strokeColor: (self paintOf: color) width: lineWidth style: #dashed)
				  dataset: anIndex ]
		  ifFalse: [
			  self
				  paintMarker: (self
					   newMarker: MRMarker triangleUp
					   at: aPosition @ aStatistics mean
					   size: 6
					   dataset: anIndex)
				  face: color
				  edge: color ]
]

{ #category : 'private - computing' }
MRBoxPlot >> newPatches [
	"Build the parts of each box, then answer them in drawing order: whiskers and caps below the boxes, medians and means above them, fliers last."

	| roles |
	roles := #( #whiskers #caps #boxes #medians #means #fliers ).
	parts := Dictionary new.
	roles do: [ :each | parts at: each put: OrderedCollection new ].
	statistics withIndexDo: [ :stats :index | self addPartsOf: stats dataset: index ].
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

{ #category : 'private - computing' }
MRBoxPlot >> oriented: aPoint [
	"Answer aPoint, given as (position @ value), in data coordinates: swapped for horizontal boxes."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRBoxPlot >> paintBox: anElement dataset: anIndex [
	"Fill anElement with the face color of the box anIndex when my boxes are areas, and outline it in its edge color."

	anElement
		background: (isFilled
			 ifTrue: [ self paintOf: (self faceColorAt: anIndex) ]
			 ifFalse: [ Color transparent ]);
		border: (self strokeOf: (self edgeColorAt: anIndex) width: lineWidth)
]

{ #category : 'private - style' }
MRBoxPlot >> paintMarker: aPatch face: aFaceColor edge: anEdgeColor [

	aPatch
		background: (aPatch marker isFilled
			 ifTrue: [ self paintOf: aFaceColor ]
			 ifFalse: [ Color transparent ]);
		border: (BlBorder paint: (self paintOf: anEdgeColor) width: self class pixelsPerPoint).
	^ aPatch
]

{ #category : 'accessing' }
MRBoxPlot >> parts [
	"Answer my patches by role: #boxes, #medians, #whiskers, #caps, #fliers and #means."

	^ parts
]

{ #category : 'axes' }
MRBoxPlot >> positionAxis [
	"Answer the axis along which my boxes are placed: #x for vertical boxes, #y for horizontal ones."

	^ isHorizontal
		  ifTrue: [ #y ]
		  ifFalse: [ #x ]
]

{ #category : 'accessing' }
MRBoxPlot >> positionLabels [

	^ positionLabels
]

{ #category : 'accessing' }
MRBoxPlot >> positionLabels: someStrings [
	"Label my positions with someStrings, one per position, instead of their numbers."

	positionLabels := someStrings.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> positions [
	"Answer where the boxes are on the position axis: the given positions, or 1, 2, 3, ..."

	^ positions ifNil: [ (1 to: datasets size) asArray ]
]

{ #category : 'accessing' }
MRBoxPlot >> positions: aCollectionOfNumbers [
	"Set where the boxes are on the position axis, one per box (1, 2, 3, ... by default)."

	aCollectionOfNumbers size = datasets size ifFalse: [ ^ self error: 'One position per box is needed' ].
	positions := aCollectionOfNumbers asArray.
	self refresh
]

{ #category : 'axes' }
MRBoxPlot >> requiredValuesOn: anAxis [
	"Answer half a unit around my extreme positions on my position axis, so that even a single box looks right."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ {
		  (self positions min - 0.5).
		  (self positions max + 0.5) }
]

{ #category : 'private - style' }
MRBoxPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> showBoxes [
	"Draw the boxes, the default."

	showsBoxes := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> showCaps [
	"Draw a cap at the end of each whisker, the default."

	showsCaps := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> showFliers [
	"Draw the values beyond the whiskers as markers, the default."

	showsFliers := true.
	self refresh
]

{ #category : 'configuring' }
MRBoxPlot >> showLetterValues [
	"Draw, instead of whiskers, a box per letter value of each dataset (Tukey's fourths, eighths, sixteenths...), each narrower and lighter than the one inside it, and as fliers the values beyond the last one: a letter-value plot (seaborn's boxenplot)."

	showsLetterValues := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> showMeans [
	"Draw the mean of each box, as a marker or a line (see `meansAsLines`)."

	showsMeans := true.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> showNotches [
	"Narrow the boxes around their medians, over the confidence interval of the median."

	isNotched := true.
	self refresh
]

{ #category : 'configuring' }
MRBoxPlot >> showWhiskers [
	"Draw a box and whiskers per dataset, the default."

	showsLetterValues := false.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> showsBoxes [

	^ showsBoxes
]

{ #category : 'accessing' }
MRBoxPlot >> showsCaps [

	^ showsCaps
]

{ #category : 'accessing' }
MRBoxPlot >> showsFliers [

	^ showsFliers
]

{ #category : 'testing' }
MRBoxPlot >> showsLetterValues [

	^ showsLetterValues
]

{ #category : 'accessing' }
MRBoxPlot >> showsMeans [

	^ showsMeans
]

{ #category : 'accessing' }
MRBoxPlot >> showsMeansAsLines [

	^ showsMeansAsLines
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

{ #category : 'private - style' }
MRBoxPlot >> strokeOf: aColor width: aNumberOfPoints [
	"Answer the stroke of a line of aColor, aNumberOfPoints wide, in my line style."

	^ self strokeColor: (self paintOf: aColor) width: aNumberOfPoints style: lineStyle
]

{ #category : 'accessing' }
MRBoxPlot >> values [

	^ datasets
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
MRBoxPlot >> whiskerLineWidth [
	"Answer the width of the whiskers and caps, in points: the line width unless set."

	^ whiskerLineWidth ifNil: [ lineWidth ]
]

{ #category : 'accessing' }
MRBoxPlot >> whiskerLineWidth: aNumberOfPoints [
	"Set the width of the whiskers and caps, in points (the line width by default)."

	whiskerLineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'accessing' }
MRBoxPlot >> whiskers [

	^ whiskers
]

{ #category : 'options' }
MRBoxPlot >> whiskersAtExtrema [
	"Make the whiskers reach the smallest and largest values: no value is a flier."

	whiskers := MRExtremaWhiskers new.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> whiskersAtInterquartileRanges: aNumber [
	"Make the whiskers reach aNumber interquartile ranges beyond the quartiles (1.5 by default, Tukey)."

	whiskers := MRInterquartileWhiskers factor: aNumber.
	self refresh
]

{ #category : 'options' }
MRBoxPlot >> whiskersAtPercentiles: aLowPercentile to: aHighPercentile [
	"Make the whiskers reach two percentiles of the values, between 0 and 100."

	whiskers := MRPercentileWhiskers from: aLowPercentile to: aHighPercentile.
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
