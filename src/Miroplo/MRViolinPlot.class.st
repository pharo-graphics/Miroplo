"
I am a violin plot of a `MRChart`: for each dataset, a body showing the estimated density of its values on both sides of its position, with lines at its extrema, an inner box (quartiles, whiskers and median) and, on demand, at its mean, median and quantiles. Where a `MRBoxPlot` summarizes a dataset by its quartiles, I show the shape of its distribution, such as two groups of values. A `MRViolinStatistics` per dataset computes what I draw; I draw it with `MRPolygonPatch`es that `parts` gives by role.

## Examples

```
MRViolinPlot examplePlotType.
MRViolinPlot exampleViolinPlotBasics.
MRViolinPlot exampleSplitViolins.
MRViolinPlot exampleInteraction
```

## Design Rationale

- Each body is scaled on its own: its highest density is half its width (`widths:`, 0.5 by default) away from its position. Bodies show shapes, not densities that could be compared across violins.
- The body spans the values of the dataset, from its minimum to its maximum, extended by `cut:` kernel widths (0 by default; seaborn uses 2).
- `showInnerBox`, the default as in seaborn and Roassal, draws a narrow box from the first to the third quartile, whiskers out to 1.5 interquartile ranges (`MRBoxStatistics`) and the median in white; `hideInnerBox` removes it.
- A body is outlined in its own color, or in `bodyEdgeColor:` with `bodyLineWidth:` and my line style.
- `MRViolinPlot class>>groups:labels:` answers one violin plot per group, each `dodgedAt:among:` the others around the same positions, labeled by `positionLabels:`: seaborn's hue and Roassal's added violin plots.
- `displayedAsLowHalf` or `displayedAsHighHalf` draws only half of each violin (two Booleans, not a Symbol), so that two `MRViolinPlot`s at the same positions compare two groups side by side.
- All violins share one color of the palette of their chart: the bodies are filled with it at 0.3 opacity (`alpha:` changes it) and the lines are drawn with it opaque. `faceColor:`, `edgeColor:` (the lines) and `color:` (both) take one color, or one per violin, as `MRFillBetweenPlot`; the line style messages of `TMRLineStyled` style the lines.
- The extrema are shown by default, the means, medians and quantiles are not: `showExtrema`/`hideExtrema`, `showMeans`/`hideMeans`, `showMedians`/`hideMedians` and `quantiles:` choose them.
- The bandwidth of the density estimates is an `MRBandwidth`: `bandwidthByScott` (the default), `bandwidthBySilverman` or `bandwidthFactor:`, as `MRDensityPlot`. `quantiles:` takes fractions for all violins, or one collection of fractions per violin.

## Usage

1. `MRViolinPlot class>>values:` (positions 1, 2, 3, ...) and `MRViolinPlot class>>values:positions:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. Each setter recomputes my statistics and rebuilds my patches.
3. My chart reads my patches for autoscaling and my `legendEntries` (a rectangle filled as my bodies).

## Implementation Notes

- My patches are drawn bodies first, then the lines: means, maxima, minima, bars, medians and quantiles, then the inner boxes: whiskers, boxes and medians.
- I have one slot and setter per option, hence many slots.
- Not supported yet: the shaded bands of Roassal's `showBands`.

## Invariants and Assumptions

- There is one position and, when widths are a collection, one width per dataset; set the data before them.
- Each dataset has at least two different values, otherwise its density cannot be estimated.
"
Class {
	#name : 'MRViolinPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'datasets',
		'statistics',
		'positions',
		'widths',
		'quantiles',
		'points',
		'bandwidth',
		'faceColor',
		'parts',
		'lineWidth',
		'isHorizontal',
		'showsLowHalf',
		'showsMeans',
		'showsMedians',
		'showsExtrema',
		'edgeColor',
		'showsHighHalf',
		'lineStyle',
		'showsInnerBox',
		'cut',
		'bodyEdgeColor',
		'bodyLineWidth',
		'dodgeIndex',
		'dodgeCount',
		'positionLabels'
	],
	#category : 'Miroplo-Violin',
	#package : 'Miroplo',
	#tag : 'Violin'
}

{ #category : 'base examples' }
MRViolinPlot class >> baseSixSpreads [
	"Six violins of 100 normal values of mean 0 and deviations 1, 2, 4, 5, 7 and 8, at those positions."

	<baseExample>
	^ MRViolinPlot values: MRViolinPlot basicsData positions: #( 1 2 4 5 7 8 )
]

{ #category : 'base examples' }
MRViolinPlot class >> baseThreeViolins [
	"Three violins of growing spread."

	<baseExample>
	| random |
	random := Random seed: 3.
	^ MRViolinPlot values: ((1 to: 3) collect: [ :each |
			   (1 to: 200) collect: [ :index | random nextNormalMean: each deviation: each / 2 ] ])
]

{ #category : 'private - demo' }
MRViolinPlot class >> basicsData [
	"Answer the data of the gallery violin plot basics: 100 normal samples of mean 0 for each deviation 1, 2, 4, 5, 7 and 8."

	| random |
	random := Random seed: 19680801.
	^ #( 1 2 4 5 7 8 ) collect: [ :each |
		  self
			  normalSamples: 100
			  mean: 0
			  deviation: each
			  random: random ]
]

{ #category : 'private - demo' }
MRViolinPlot class >> customViolins: anInteger horizontal: aBoolean [
	"Answer the violins anInteger (1, 2 or 4) of the gallery violin plot basics, vertical or horizontal."

	| violins |
	violins := self values: self basicsData positions: #( 1 2 4 5 7 8 ).
	aBoolean ifTrue: [ violins beHorizontal ].
	anInteger = 1 ifTrue: [
		violins
			points: 20;
			widths: 0.3;
			showMeans;
			showMedians ].
	anInteger = 2 ifTrue: [
		violins
			points: 40;
			widths: 0.5;
			showMeans;
			showMedians;
			bandwidthBySilverman ].
	anInteger = 4 ifTrue: [
		violins
			points: 60;
			widths: 0.7;
			showMeans;
			showMedians;
			quantiles: #( #( 0.1 ) #(  ) #(  ) #( 0.175 0.954 ) #( 0.75 ) #( 0.25 ) );
			bandwidthFactor: 0.5 ].
	^ violins
]

{ #category : 'examples' }
MRViolinPlot class >> exampleInteraction [
	"Interaction handlers on violins: hover one to make it opaque, click it to see its median in the title."

	<example>
	| figure chart violins isBody |
	figure := MRFigure new.
	chart := MRChart new.
	chart title: 'Click a violin'.
	violins := chart addPlotter: self instanceThreeViolins.
	isBody := [ :patch | (violins parts at: #bodies) includes: patch ].
	violins
		whenPatch: BlMouseEnterEvent
		do: [ :event :patch | (isBody value: patch) ifTrue: [ patch background: (patch background paint color alpha: 0.8) ] ];
		whenPatch: BlMouseLeaveEvent
		do: [ :event :patch | (isBody value: patch) ifTrue: [ violins paintBody: patch dataset: patch dataset ] ];
		whenPatch: BlClickEvent do: [ :event :patch |
			chart title: ('violin {1}: median {2}' format: {
				 patch dataset.
				 ((violins statistics at: patch dataset) median printShowingDecimalPlaces: 2) }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Violin interaction'
]

{ #category : 'examples' }
MRViolinPlot class >> examplePlotType [
	"Reproduce the plot type violinplot(D): three wide violins in a chart of fixed limits. The x ticks are the ones of the violins, under them."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceWideViolins.
	chart
		xLimits: #( 0 8 );
		yLimits: #( 0 8 );
		yTicks: (1 to: 7).
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'violinplot(D)'
]

{ #category : 'examples' }
MRViolinPlot class >> exampleSplitViolins [
	"Compare two groups with half violins on each side of the same positions."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceLowHalves;
		addPlotter: self instanceHighHalves;
		title: 'Split violins';
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Split violins'
]

{ #category : 'examples' }
MRViolinPlot class >> exampleViolinPlotBasics [
	"Reproduce the gallery 'Violin plot basics': points, widths, means, medians, bandwidths and quantiles, vertical and horizontal."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 3.
	figure extent: 1000 @ 600.
	{
		{
			1.
			self instanceCustomOne.
			self instanceHorizontalCustomOne }.
		{
			2.
			self instanceCustomTwo.
			self instanceHorizontalCustomTwo }.
		{
			4.
			self instanceCustomFour.
			self instanceHorizontalCustomFour } } withIndexDo: [ :each :column |
			| title |
			title := 'Custom violin {1}' format: { each first }.
			figure
				chartAtRow: 1 column: column put: (MRChart new
					 addPlotter: each second;
					 title: title;
					 yourself);
				chartAtRow: 2 column: column put: (MRChart new
					 addPlotter: each third;
					 title: title;
					 yourself) ].
	^ figure show: 'violinplot'
]

{ #category : 'instance creation' }
MRViolinPlot class >> groups: someGroups labels: someStrings [
	"Answer one violin plot per group of someGroups, dodged side by side at the positions 1, 2, 3, ... labeled someStrings: each group holds one collection of numbers per position. Add them all to a chart, which gives each the next color of its palette. As Roassal's added violin plots and seaborn's hue."

	^ someGroups withIndexCollect: [ :each :index |
		  (self values: each)
			  widths: 0.8;
			  dodgedAt: index among: someGroups size;
			  positionLabels: someStrings;
			  yourself ]
]

{ #category : 'private - demo' }
MRViolinPlot class >> halvesOf: someDatasets label: aString [
	"Answer the violins of someDatasets with their medians and without extrema, labeled aString."

	^ (self values: someDatasets)
		  hideExtrema;
		  showMedians;
		  label: aString;
		  yourself
]

{ #category : 'instances' }
MRViolinPlot class >> instanceCustomFour [
	"Gallery: Violin plot basics (violinplot), custom violin 4: 60 points, 0.7 wide, a bandwidth factor of 0.5 and quantiles (see `MRViolinPlot>>quantiles:`)."

	<sampleInstance>
	^ self customViolins: 4 horizontal: false
]

{ #category : 'instances' }
MRViolinPlot class >> instanceCustomOne [
	"Gallery: Violin plot basics (violinplot), custom violin 1: 20 points, 0.3 wide, with means and medians."

	<sampleInstance>
	^ self customViolins: 1 horizontal: false
]

{ #category : 'instances' }
MRViolinPlot class >> instanceCustomTwo [
	"Gallery: Violin plot basics (violinplot), custom violin 2: 40 points, 0.5 wide, the Silverman bandwidth."

	<sampleInstance>
	^ self customViolins: 2 horizontal: false
]

{ #category : 'instances' }
MRViolinPlot class >> instanceHighHalves [
	"Answer four half violins on the high side of their positions, the group after of the split violins demo."

	<sampleInstance>
	^ (self halvesOf: self splitGroups last label: 'after')
		  displayedAsHighHalf;
		  yourself
]

{ #category : 'instances' }
MRViolinPlot class >> instanceHorizontalCustomFour [
	"Gallery: Violin plot basics (violinplot), custom violin 4 drawn horizontally."

	<sampleInstance>
	^ self customViolins: 4 horizontal: true
]

{ #category : 'instances' }
MRViolinPlot class >> instanceHorizontalCustomOne [
	"Gallery: Violin plot basics (violinplot), custom violin 1 drawn horizontally."

	<sampleInstance>
	^ self customViolins: 1 horizontal: true
]

{ #category : 'instances' }
MRViolinPlot class >> instanceHorizontalCustomTwo [
	"Gallery: Violin plot basics (violinplot), custom violin 2 drawn horizontally."

	<sampleInstance>
	^ self customViolins: 2 horizontal: true
]

{ #category : 'instances' }
MRViolinPlot class >> instanceLowHalves [
	"Answer four half violins on the low side of their positions, the group before of the split violins demo (see `MRViolinPlot>>displayedAsLowHalf`)."

	<sampleInstance>
	^ (self halvesOf: self splitGroups first label: 'before')
		  displayedAsLowHalf;
		  yourself
]

{ #category : 'instances' }
MRViolinPlot class >> instanceThreeViolins [
	"Answer three violins of growing spread, with their medians."

	<sampleInstance>
	| random |
	random := Random seed: 3.
	^ (self values: ((1 to: 3) collect: [ :each |
		    self
			    normalSamples: 200
			    mean: each
			    deviation: each / 2
			    random: random ]))
		  showMedians;
		  yourself
]

{ #category : 'instances' }
MRViolinPlot class >> instanceViolins [
	"Answer two violins, with their medians."

	<sampleInstance>
	| random |
	random := Random seed: 42.
	^ (self values: {
		   (self
			    normalSamples: 200
			    mean: 0
			    deviation: 1
			    random: random).
		   (self
			    normalSamples: 200
			    mean: 2
			    deviation: 2
			    random: random) })
		  showMedians;
		  yourself
]

{ #category : 'instances' }
MRViolinPlot class >> instanceWideViolins [
	"Plot types: violinplot(D), three violins 2 wide at 2, 4 and 6, without lines, nearly opaque."

	<sampleInstance>
	| random |
	random := Random seed: 10.
	^ (self
		   values: {
			   (self
				    normalSamples: 200
				    mean: 3
				    deviation: 0.75
				    random: random).
			   (self
				    normalSamples: 200
				    mean: 5
				    deviation: 1
				    random: random).
			   (self
				    normalSamples: 200
				    mean: 4
				    deviation: 0.75
				    random: random) }
		   positions: #( 2 4 6 ))
		  widths: 2;
		  hideExtrema;
		  alpha: 0.9;
		  yourself
]

{ #category : 'private - demo' }
MRViolinPlot class >> normalSamples: anInteger mean: aMean deviation: aDeviation random: aRandom [
	"Answer anInteger samples of a normal distribution drawn from aRandom."

	^ (1 to: anInteger) collect: [ :each | aRandom nextNormalMean: aMean deviation: aDeviation ]
]

{ #category : 'description' }
MRViolinPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #halves)
		option: #both send: #displayedAsBothHalves;
		option: #low send: #displayedAsLowHalf;
		option: #high send: #displayedAsHighHalf;
		default: #both;
		help: 'Draw both halves of each violin, or only the half below or above its position, for split violins.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stand the violins up, or lay them along the x axis.'.
	(aBuilder choice: #extrema)
		option: #shown send: #showExtrema;
		option: #hidden send: #hideExtrema;
		default: #shown;
		help: 'Draw lines at the minimum and maximum of each violin and a bar between them, or not.'.
	(aBuilder choice: #medians)
		option: #hidden send: #hideMedians;
		option: #shown send: #showMedians;
		default: #hidden;
		help: 'Draw a line at the median of each violin, or not.'.
	(aBuilder choice: #innerBox)
		option: #shown send: #showInnerBox;
		option: #hidden send: #hideInnerBox;
		default: #shown;
		help: 'Draw inside each violin a box from its first to its third quartile, with whiskers and its median, or not.'.
	(aBuilder number: #cut:)
		default: 0;
		minimum: 0;
		maximum: 5;
		step: 0.5;
		showing: #( 0 2 );
		help: 'Extend each body beyond its extreme values by this many kernel widths; 0 stops it at the values.'.
	(aBuilder color: #bodyEdgeColor:)
		showing: { Color black };
		help: 'Outline the bodies in this color, in the line style.'.
	(aBuilder number: #bodyLineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 0 3 );
		help: 'Set the width of the outline of the bodies, in points.'.
	(aBuilder choice: #means)
		option: #hidden send: #hideMeans;
		option: #shown send: #showMeans;
		default: #hidden;
		help: 'Draw a line at the mean of each violin, or not.'.
	(aBuilder choice: #bandwidth)
		option: #scott send: #bandwidthByScott;
		option: #silverman send: #bandwidthBySilverman;
		default: #scott;
		help: 'Give the kernels of the density estimates the width of Scott''s rule or of Silverman''s rule.'.
	(aBuilder number: #bandwidthFactor:)
		default: 0.3;
		minimum: 0.05;
		maximum: 2;
		step: 0.05;
		showing: #( 0.1 1 );
		help: 'Give the kernels the width of the standard deviation times this factor: smaller shows more details.'.
	(aBuilder number: #widths:)
		default: 0.5;
		minimum: 0.1;
		maximum: 1.5;
		step: 0.1;
		showing: #( 0.3 0.9 );
		help: 'Set the largest width of the violins, in data units.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw the bodies and the lines in this color.'.
	(aBuilder color: #faceColor:)
		showing: { Color gray };
		help: 'Fill the bodies with this color.'.
	(aBuilder color: #edgeColor:)
		showing: { Color black };
		help: 'Draw the lines (extrema, means, medians, quantiles) in this color.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1.5 4 );
		help: 'Set the width of the lines, in points.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the lines solid, with dashes, dots, or both.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRViolinPlot class >> splitGroups [
	"Answer the data of the split violins demo: the four datasets before, then the four datasets after, drawn from the same generator."

	| random before after |
	random := Random seed: 7.
	before := (1 to: 4) collect: [ :each |
		          self
			          normalSamples: 150
			          mean: each
			          deviation: 1
			          random: random ].
	after := (1 to: 4) collect: [ :each |
		         self
			         normalSamples: 150
			         mean: each + 1
			         deviation: 0.6
			         random: random ].
	^ {
		  before.
		  after }
]

{ #category : 'instance creation' }
MRViolinPlot class >> values: aCollection [
	"Answer violins of the data aCollection (a collection of numbers for one violin, or one collection per violin) at the positions 1, 2, 3, ..."

	^ self new
		  values: aCollection;
		  yourself
]

{ #category : 'instance creation' }
MRViolinPlot class >> values: aCollection positions: someNumbers [
	"Answer violins of the data aCollection (a collection of numbers for one violin, or one collection per violin) at the positions someNumbers, one per violin."

	^ (self values: aCollection)
		  positions: someNumbers;
		  yourself
]

{ #category : 'private - computing' }
MRViolinPlot >> addInnerBoxOf: aStatistics at: aPosition halfWidth: aNumber dataset: anIndex [
	"Add the inner box of a violin: its whiskers, a box from its first to its third quartile, a tenth of the width of the violin, on the drawn side of the position, and its median in white."

	| box span color |
	box := aStatistics boxStatistics.
	span := self lineSpanAt: aPosition halfWidth: aNumber / 5.
	color := self setting: (edgeColor ifNil: [ defaultColors first ]) at: anIndex.
	(parts at: #innerWhiskers) add: (self
		 newLineFrom: (span first + span last / 2) @ box whiskerLow
		 to: (span first + span last / 2) @ box whiskerHigh
		 dataset: anIndex).
	(parts at: #innerBoxes) add: (self
		 newPatch: (MRPolygonPatch new closed: true)
		 through: {
				 (span first @ box q1).
				 (span last @ box q1).
				 (span last @ box q3).
				 (span first @ box q3) }
		 dataset: anIndex
		 style: [ :patch | patch background: color ]).
	(parts at: #innerMedians) add: (self
		 newPatch: (MRPolygonPatch new closed: false)
		 through: {
				 (span first @ box median).
				 (span last @ box median) }
		 dataset: anIndex
		 style: [ :patch | patch border: (self strokeColor: Color white width: 1.5 style: #solid) ])
]

{ #category : 'private - computing' }
MRViolinPlot >> addPartsOf: aStatistics dataset: anIndex [
	"Add the body of the violin anIndex, the lines that are shown and its inner box."

	| position halfWidth span line |
	position := self drawnPositionAt: anIndex.
	halfWidth := (self setting: widths at: anIndex) / dodgeCount / 2.
	(parts at: #bodies) add: (self
		 newBodyOf: aStatistics
		 at: position
		 halfWidth: halfWidth
		 dataset: anIndex).
	span := self lineSpanAt: position halfWidth: halfWidth.
	line := [ :role :value | (parts at: role) add: (self newLineFrom: span first @ value to: span last @ value dataset: anIndex) ].
	showsMeans ifTrue: [ line value: #means value: aStatistics mean ].
	showsExtrema ifTrue: [
		line value: #maxima value: aStatistics maximum.
		line value: #minima value: aStatistics minimum.
		(parts at: #bars) add: (self newLineFrom: position @ aStatistics minimum to: position @ aStatistics maximum dataset: anIndex) ].
	showsMedians ifTrue: [ line value: #medians value: aStatistics median ].
	aStatistics quantiles do: [ :each | line value: #quantiles value: each ].
	showsInnerBox ifTrue: [ self addInnerBoxOf: aStatistics at: position halfWidth: halfWidth dataset: anIndex ]
]

{ #category : 'accessing' }
MRViolinPlot >> bandwidth [
	"Answer the `MRBandwidth` of the kernels of my density estimates."

	^ bandwidth
]

{ #category : 'options - bandwidth' }
MRViolinPlot >> bandwidthByScott [
	"Give the kernels of the density estimates the width of Scott's rule, the default (see `MRBandwidth`)."

	bandwidth := MRScottBandwidth new.
	self refresh
]

{ #category : 'options - bandwidth' }
MRViolinPlot >> bandwidthBySilverman [
	"Give the kernels of the density estimates the width of Silverman's rule."

	bandwidth := MRSilvermanBandwidth new.
	self refresh
]

{ #category : 'options - bandwidth' }
MRViolinPlot >> bandwidthFactor: aNumber [
	"Give the kernels of the density estimates the width of the sample standard deviation times aNumber."

	bandwidth := MRFactorBandwidth new factor: aNumber.
	self refresh
]

{ #category : 'options' }
MRViolinPlot >> beHorizontal [
	"Lay the violins along the x axis, their values on it and their positions on the y axis."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRViolinPlot >> beVertical [
	"Stand the violins up, their values on the y axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'private - style' }
MRViolinPlot >> bodyColorAt: anIndex [

	^ (self setting: (faceColor ifNil: [ defaultColors first ]) at: anIndex) alpha: (alpha ifNil: [ 0.3 ])
]

{ #category : 'accessing - style' }
MRViolinPlot >> bodyEdgeColor [

	^ bodyEdgeColor
]

{ #category : 'accessing - style' }
MRViolinPlot >> bodyEdgeColor: aColorOrCollection [
	"Outline the bodies in this color, one for all violins or one per violin, in my line style. Without it, a body is outlined in its own color."

	bodyEdgeColor := aColorOrCollection.
	self refresh
]

{ #category : 'accessing - style' }
MRViolinPlot >> bodyLineWidth [

	^ bodyLineWidth
]

{ #category : 'accessing - style' }
MRViolinPlot >> bodyLineWidth: aNumberOfPoints [
	"Set the width of the outline of the bodies, in points (1 by default); 0 removes it."

	bodyLineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'accessing - style' }
MRViolinPlot >> color: aColorOrCollection [
	"Set the color of the bodies and of the lines: one for all violins or one per violin."

	faceColor := aColorOrCollection.
	edgeColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRViolinPlot >> compute [

	| fractions |
	statistics := datasets withIndexCollect: [ :each :index |
		              fractions := (quantiles isNotEmpty and: [ quantiles first isNumber ])
			                           ifTrue: [ quantiles ]
			                           ifFalse: [ quantiles at: index ifAbsent: [ #(  ) ] ].
		              MRViolinStatistics
			              of: each
			              points: points
			              bandwidth: bandwidth
			              quantiles: fractions
			              cut: cut ]
]

{ #category : 'accessing' }
MRViolinPlot >> cut [

	^ cut
]

{ #category : 'accessing' }
MRViolinPlot >> cut: aNumber [
	"Extend each body beyond its smallest and largest values by aNumber kernel widths, where the density goes on: 0, the default, stops it at the values; seaborn uses 2."

	cut := aNumber.
	self refresh
]

{ #category : 'options - halves' }
MRViolinPlot >> displayedAsBothHalves [
	"Draw both halves of each violin, the default."

	showsLowHalf := true.
	showsHighHalf := true.
	self refresh
]

{ #category : 'options - halves' }
MRViolinPlot >> displayedAsHighHalf [
	"Draw only the half of each violin above or right of its position."

	showsLowHalf := false.
	showsHighHalf := true.
	self refresh
]

{ #category : 'options - halves' }
MRViolinPlot >> displayedAsLowHalf [
	"Draw only the half of each violin below or left of its position: with another plot displayed as high halves at the same positions, it makes split violins."

	showsLowHalf := true.
	showsHighHalf := false.
	self refresh
]

{ #category : 'options - groups' }
MRViolinPlot >> dodgedAt: anIndex among: aCount [
	"Make me the violin plot anIndex of aCount drawn side by side at the same positions: each takes 1/aCount of the width, shifted from the position so that the group is centered on it. As seaborn's hue and Roassal's added violin plots."

	dodgeIndex := anIndex.
	dodgeCount := aCount.
	self refresh
]

{ #category : 'private - computing' }
MRViolinPlot >> drawnPositionAt: anIndex [
	"Answer where the violin anIndex is drawn: its position, shifted when I am dodged among other violin plots."

	^ (self positions at: anIndex) + ((dodgeIndex - (dodgeCount + 1 / 2)) * (self setting: widths at: anIndex) / dodgeCount)
]

{ #category : 'accessing - style' }
MRViolinPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing - style' }
MRViolinPlot >> edgeColor: aColorOrCollection [
	"Set the color of the lines (extrema, means, medians and quantiles): one for all violins or one per violin."

	edgeColor := aColorOrCollection.
	self refresh
]

{ #category : 'accessing - style' }
MRViolinPlot >> faceColor [

	^ faceColor
]

{ #category : 'accessing' }
MRViolinPlot >> faceColor: aColorOrCollection [
	"Set the color of the bodies: one for all violins or one per violin."

	faceColor := aColorOrCollection.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> hideExtrema [
	"Draw neither the extrema nor the bar between them."

	showsExtrema := false.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> hideInnerBox [
	"Draw no box inside the violins."

	showsInnerBox := false.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> hideMeans [
	"Draw no line at the means, the default."

	showsMeans := false.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> hideMedians [
	"Draw no line at the medians, the default."

	showsMedians := false.
	self refresh
]

{ #category : 'initialization' }
MRViolinPlot >> initialize [

	super initialize.
	datasets := #(  ).
	statistics := #(  ).
	widths := 0.5.
	isHorizontal := false.
	showsLowHalf := true.
	showsHighHalf := true.
	showsMeans := false.
	showsExtrema := true.
	showsMedians := false.
	showsInnerBox := true.
	quantiles := #(  ).
	points := 100.
	cut := 0.
	bandwidth := MRScottBandwidth new.
	lineStyle := #solid.
	bodyLineWidth := 1.
	dodgeIndex := 1.
	dodgeCount := 1
]

{ #category : 'accessing' }
MRViolinPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'axes' }
MRViolinPlot >> legendEntries [
	"Answer my label with a rectangle filled as my bodies."

	(label isNil or: [ statistics isEmpty ]) ifTrue: [ ^ #(  ) ].
	^ { (label asString -> (BlElement new
		    extent: 20 @ 10;
		    in: [ :swatch | self paintBody: swatch dataset: 1 ];
		    yourself)) }
]

{ #category : 'private - computing' }
MRViolinPlot >> lineSpanAt: aPosition halfWidth: aNumber [
	"Answer where the lines across a violin start and end on the position axis: half the width of the violin centered on it, or from its position to its edge when only one half is drawn."

	showsHighHalf ifFalse: [
		^ {
			  (aPosition - aNumber).
			  aPosition } ].
	showsLowHalf ifFalse: [
		^ {
			  aPosition.
			  (aPosition + aNumber) } ].
	^ {
		  (aPosition - (aNumber / 2)).
		  (aPosition + (aNumber / 2)) }
]

{ #category : 'accessing - style' }
MRViolinPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRViolinPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRViolinPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the lines in points (1.5 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'axes' }
MRViolinPlot >> managedTicksOn: anAxis [
	"Answer a tick at each of my positions on my position axis, labeled by my position labels, else by the position."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ nil ].
	^ self positions with: (positionLabels ifNil: [ (MRTickLocator labelsFor: self positions) asArray ]) collect: [ :position :text | position -> text asString ]
]

{ #category : 'private - patches' }
MRViolinPlot >> newBodyOf: aStatistics at: aPosition halfWidth: aNumber dataset: anIndex [
	"Answer the body of a violin: a polygon up one side of the density estimate, scaled so that its highest density is aNumber away from aPosition, and down the other side."

	| scale lows highs |
	scale := aNumber / aStatistics densities max.
	lows := aStatistics coordinates with: aStatistics densities collect: [ :value :density |
		        (showsLowHalf
			         ifTrue: [ aPosition - (density * scale) ]
			         ifFalse: [ aPosition ]) @ value ].
	highs := aStatistics coordinates with: aStatistics densities collect: [ :value :density |
		         (showsHighHalf
			          ifTrue: [ aPosition + (density * scale) ]
			          ifFalse: [ aPosition ]) @ value ].
	^ self
		  newPatch: (MRPolygonPatch new closed: true)
		  through: lows , highs reversed
		  dataset: anIndex
		  style: [ :patch | self paintBody: patch dataset: anIndex ]
]

{ #category : 'private - patches' }
MRViolinPlot >> newLineFrom: aPoint to: anotherPoint dataset: anIndex [
	"Answer a line between two points given as (position @ value)."

	^ self
		  newPatch: (MRPolygonPatch new closed: false)
		  through: {
			  aPoint.
			  anotherPoint }
		  dataset: anIndex
		  style: [ :patch | self paintLine: patch dataset: anIndex ]
]

{ #category : 'private - patches' }
MRViolinPlot >> newPatch: aPolygon through: somePoints dataset: anIndex style: aBlock [

	aPolygon
		plotter: self;
		dataset: anIndex;
		dataVertices: (somePoints collect: [ :each | self oriented: each ]).
	aBlock value: aPolygon.
	patchHandlers do: [ :each | self addHandler: each to: aPolygon ].
	^ aPolygon
]

{ #category : 'private - computing' }
MRViolinPlot >> newPatches [
	"Build the parts of each violin, then answer them in drawing order: the bodies, the lines above them, then the inner boxes."

	| roles |
	roles := #( #bodies #means #maxima #minima #bars #medians #quantiles #innerWhiskers #innerBoxes #innerMedians ).
	parts := Dictionary new.
	roles do: [ :each | parts at: each put: OrderedCollection new ].
	statistics withIndexDo: [ :each :index | self addPartsOf: each dataset: index ].
	roles do: [ :each | parts at: each put: (parts at: each) asArray ].
	^ roles flatCollect: [ :each | parts at: each ]
]

{ #category : 'private - computing' }
MRViolinPlot >> oriented: aPoint [
	"Answer aPoint, given as (position @ value), in data coordinates: swapped when I am horizontal."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRViolinPlot >> paintBody: anElement dataset: anIndex [
	"Fill anElement with the face color of the violin anIndex, made transparent by my alpha (0.3 by default), and outline it in my body edge color, in my line style, else in the same color."

	| color |
	color := self bodyColorAt: anIndex.
	anElement background: color.
	bodyLineWidth isZero ifTrue: [ ^ anElement border: BlBorder empty ].
	anElement border: (bodyEdgeColor
			 ifNil: [ BlBorder paint: color width: bodyLineWidth * self class pixelsPerPoint ]
			 ifNotNil: [ self strokeColor: (self setting: bodyEdgeColor at: anIndex) width: bodyLineWidth style: lineStyle ])
]

{ #category : 'private - style' }
MRViolinPlot >> paintLine: anElement dataset: anIndex [
	"Stroke anElement in the edge color of the violin anIndex, without my alpha: it makes only the bodies transparent."

	anElement border: (self
		 strokeColor: (self setting: (edgeColor ifNil: [ defaultColors first ]) at: anIndex)
		 width: (lineWidth ifNil: [ 1.5 ])
		 style: lineStyle)
]

{ #category : 'accessing' }
MRViolinPlot >> parts [
	"Answer my patches by role: #bodies, #means, #maxima, #minima, #bars, #medians, #quantiles, #innerWhiskers, #innerBoxes and #innerMedians."

	^ parts
]

{ #category : 'accessing' }
MRViolinPlot >> points: anInteger [
	"Set at how many points the density of each violin is estimated (100 by default)."

	points := anInteger.
	self refresh
]

{ #category : 'axes' }
MRViolinPlot >> positionAxis [
	"Answer the axis along which my violins are placed."

	^ isHorizontal
		  ifTrue: [ #y ]
		  ifFalse: [ #x ]
]

{ #category : 'accessing' }
MRViolinPlot >> positionLabels [

	^ positionLabels
]

{ #category : 'accessing' }
MRViolinPlot >> positionLabels: someStrings [
	"Label my positions with someStrings, one per position, instead of their numbers."

	positionLabels := someStrings.
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> positions [
	"Answer where the violins are on the position axis: the given positions, or 1, 2, 3, ..."

	^ positions ifNil: [ (1 to: datasets size) asArray ]
]

{ #category : 'accessing' }
MRViolinPlot >> positions: aCollectionOfNumbersOrNil [
	"Set where the violins are on the position axis, one per violin (1, 2, 3, ... by default)."

	(aCollectionOfNumbersOrNil isNil or: [ aCollectionOfNumbersOrNil size = datasets size ]) ifFalse: [
		^ self error: 'One position per violin is needed' ].
	positions := aCollectionOfNumbersOrNil ifNotNil: [ aCollectionOfNumbersOrNil asArray ].
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> quantiles [

	^ quantiles
]

{ #category : 'accessing' }
MRViolinPlot >> quantiles: aCollection [
	"Draw a line at each quantile, given as fractions between 0 and 1: one collection for all violins, or one collection per violin."

	quantiles := aCollection.
	self refresh
]

{ #category : 'private - style' }
MRViolinPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> showExtrema [
	"Draw lines at the minimum and maximum of each violin and a bar between them, the default."

	showsExtrema := true.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> showInnerBox [
	"Draw inside each violin a narrow box from its first to its third quartile, whiskers out to 1.5 interquartile ranges, and its median as a white line, the default. As the violins of seaborn and Roassal."

	showsInnerBox := true.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> showMeans [
	"Draw a line at the mean of each violin."

	showsMeans := true.
	self refresh
]

{ #category : 'options - lines' }
MRViolinPlot >> showMedians [
	"Draw a line at the median of each violin."

	showsMedians := true.
	self refresh
]

{ #category : 'testing' }
MRViolinPlot >> showsExtrema [

	^ showsExtrema
]

{ #category : 'testing' }
MRViolinPlot >> showsHighHalf [
	"Answer whether the half of each violin above or right of its position is drawn."

	^ showsHighHalf
]

{ #category : 'testing' }
MRViolinPlot >> showsInnerBox [

	^ showsInnerBox
]

{ #category : 'testing' }
MRViolinPlot >> showsLowHalf [
	"Answer whether the half of each violin below or left of its position is drawn."

	^ showsLowHalf
]

{ #category : 'testing' }
MRViolinPlot >> showsMeans [

	^ showsMeans
]

{ #category : 'testing' }
MRViolinPlot >> showsMedians [

	^ showsMedians
]

{ #category : 'accessing' }
MRViolinPlot >> statistics [
	"Answer the `MRViolinStatistics` of each violin."

	^ statistics
]

{ #category : 'accessing - data' }
MRViolinPlot >> values [
	"Answer my datasets, one array of numbers per violin."

	^ datasets
]

{ #category : 'accessing' }
MRViolinPlot >> values: aCollection [
	"Set the data: a collection of numbers for one violin, or one collection of numbers per violin."

	datasets := (aCollection isNotEmpty and: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> widths [

	^ widths
]

{ #category : 'accessing' }
MRViolinPlot >> widths: aNumberOrCollection [
	"Set the largest width of the violins, in data units: one number for all (0.5 by default) or one per violin."

	((self isMany: aNumberOrCollection) and: [ aNumberOrCollection size ~= datasets size ]) ifTrue: [
		^ self error: 'One width per violin is needed' ].
	widths := aNumberOrCollection.
	self refresh
]
