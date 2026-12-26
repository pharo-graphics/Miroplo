"
I am a violin plot of a `MRChart`: for each dataset, a body showing the estimated density of its values on both sides of its position, with lines at its extrema and, on demand, at its mean, median and quantiles. Where a `MRBoxPlot` summarizes a dataset by its quartiles, I show the shape of its distribution, such as two groups of values. A `MRViolinStatistics` per dataset computes what I draw; I draw it with `MRPolygonPatch`es that `parts` gives by role.

## Examples

```
MRViolinPlot examplePlotType.
MRViolinPlot exampleViolinPlotBasics.
MRViolinPlot exampleSplitViolins.
MRViolinPlot exampleInteraction
```

## Design Rationale

- Each body is scaled on its own: its highest density is half its width (`widths:`, 0.5 by default) away from its position. Bodies show shapes, not densities that could be compared across violins.
- The body spans only the values of the dataset, from its minimum to its maximum, even though the density estimate goes on beyond them.
- `side: #low` or `#high` draws only half of each violin, so that two `MRViolinPlot`s at the same positions compare two groups side by side.
- All violins share one color of the palette of their chart: the bodies are filled with it at 0.3 opacity (`alpha:` changes it) and the lines are drawn with it opaque. `faceColor:` and `lineColor:` take one color, or one per violin.
- The extrema are shown by default, the means, medians and quantiles are not: `showExtrema:`, `showMeans:`, `showMedians:` and `quantiles:` choose them. `quantiles:` takes fractions for all violins, or one collection of fractions per violin.

## Usage

1. `MRViolinPlot class>>values:` (positions 1, 2, 3, ...) and `MRViolinPlot class>>values:positions:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. Each setter recomputes my statistics and rebuilds my patches.
3. My chart reads my patches for autoscaling and my `legendEntries` (a rectangle filled as my bodies).

## Implementation Notes

- My patches are drawn bodies first, then the lines: means, maxima, minima, bars, medians and quantiles.
- I have one slot and setter per option, hence many slots.
- Not supported yet: a callable bandwidth, and ticks named after the datasets as a box plot has.

## Invariants and Assumptions

- There is one position and, when widths are a collection, one width per dataset; set the data before them.
- Each dataset has at least two different values, otherwise its density cannot be estimated.
"
Class {
	#name : 'MRViolinPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'datasets',
		'statistics',
		'positions',
		'widths',
		'side',
		'showMeans',
		'showExtrema',
		'showMedians',
		'quantiles',
		'points',
		'bandwidth',
		'faceColor',
		'lineColor',
		'parts',
		'lineWidth',
		'isHorizontal'
	],
	#category : 'Miroplo-Violin',
	#package : 'Miroplo',
	#tag : 'Violin'
}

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
			showMeans: true;
			showMedians: true ].
	anInteger = 2 ifTrue: [
		violins
			points: 40;
			widths: 0.5;
			showMeans: true;
			showMedians: true;
			bandwidth: #silverman ].
	anInteger = 4 ifTrue: [
		violins
			points: 60;
			widths: 0.7;
			showMeans: true;
			showMedians: true;
			quantiles: #( #( 0.1 ) #(  ) #(  ) #( 0.175 0.954 ) #( 0.75 ) #( 0.25 ) );
			bandwidth: 0.5 ].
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

{ #category : 'private - demo' }
MRViolinPlot class >> halvesOf: someDatasets side: aSymbol label: aString [
	"Answer the half violins of someDatasets on the side aSymbol, with their medians and without extrema."

	^ (self values: someDatasets)
		  side: aSymbol;
		  showExtrema: false;
		  showMedians: true;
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
	^ self halvesOf: self splitGroups last side: #high label: 'after'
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
	"Answer four half violins on the low side of their positions, the group before of the split violins demo (see `MRViolinPlot>>side:`)."

	<sampleInstance>
	^ self halvesOf: self splitGroups first side: #low label: 'before'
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
		  showMedians: true;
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
		  showMedians: true;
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
		  showExtrema: false;
		  alpha: 0.9;
		  yourself
]

{ #category : 'private - demo' }
MRViolinPlot class >> normalSamples: anInteger mean: aMean deviation: aDeviation random: aRandom [
	"Answer anInteger samples of a normal distribution drawn from aRandom."

	^ (1 to: anInteger) collect: [ :each | aRandom nextNormalMean: aMean deviation: aDeviation ]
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

{ #category : 'deprecated' }
MRViolinPlot class >> x: aCollection [

	self
		deprecated: 'Use #values:, as the shared vocabulary of plotters keeps x for x values.'
		on: '2026-12-26'
		in: #Pharo15
		transformWith: '`@receiver x: `@argument' -> '`@receiver values: `@argument'.
	^ self values: aCollection
]

{ #category : 'deprecated' }
MRViolinPlot class >> x: aCollection positions: someNumbers [

	self
		deprecated: 'Use #values:positions:, as the shared vocabulary of plotters keeps x for x values.'
		on: '2026-12-26'
		in: #Pharo15
		transformWith: '`@receiver x: `@argument1 positions: `@argument2' -> '`@receiver values: `@argument1 positions: `@argument2'.
	^ self values: aCollection positions: someNumbers
]

{ #category : 'private - computing' }
MRViolinPlot >> addPartsOf: aStatistics dataset: anIndex [
	"Add the body of the violin anIndex and the lines that are shown."

	| position halfWidth span line |
	position := self positions at: anIndex.
	halfWidth := (self setting: widths at: anIndex) / 2.
	(parts at: #bodies) add: (self
		 newBodyOf: aStatistics
		 at: position
		 halfWidth: halfWidth
		 dataset: anIndex).
	span := self lineSpanAt: position halfWidth: halfWidth.
	line := [ :role :value | (parts at: role) add: (self newLineFrom: span first @ value to: span last @ value dataset: anIndex) ].
	showMeans ifTrue: [ line value: #means value: aStatistics mean ].
	showExtrema ifTrue: [
		line value: #maxima value: aStatistics maximum.
		line value: #minima value: aStatistics minimum.
		(parts at: #bars) add: (self newLineFrom: position @ aStatistics minimum to: position @ aStatistics maximum dataset: anIndex) ].
	showMedians ifTrue: [ line value: #medians value: aStatistics median ].
	aStatistics quantiles do: [ :each | line value: #quantiles value: each ]
]

{ #category : 'accessing' }
MRViolinPlot >> bandwidth: aSymbolOrNumber [
	"Set the width of the kernel of the density estimates: #scott (the default), #silverman, or a number multiplying the standard deviation of the data (see `MRViolinStatistics`)."

	bandwidth := aSymbolOrNumber.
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
			              quantiles: fractions ]
]

{ #category : 'accessing' }
MRViolinPlot >> faceColor: aColorOrCollection [
	"Set the color of the bodies: one for all violins or one per violin."

	faceColor := aColorOrCollection.
	self refresh
]

{ #category : 'initialization' }
MRViolinPlot >> initialize [

	super initialize.
	datasets := #(  ).
	statistics := #(  ).
	widths := 0.5.
	isHorizontal := false.
	side := #both.
	showMeans := false.
	showExtrema := true.
	showMedians := false.
	quantiles := #(  ).
	points := 100.
	bandwidth := #scott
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

{ #category : 'accessing' }
MRViolinPlot >> lineColor: aColorOrCollection [
	"Set the color of the lines (extrema, means, medians and quantiles): one for all violins or one per violin."

	lineColor := aColorOrCollection.
	self refresh
]

{ #category : 'private - computing' }
MRViolinPlot >> lineSpanAt: aPosition halfWidth: aNumber [
	"Answer where the lines across a violin start and end on the position axis: half the width of the violin centered on it, or from its position to its edge when only one side is drawn."

	side = #low ifTrue: [
		^ {
			  (aPosition - aNumber).
			  aPosition } ].
	side = #high ifTrue: [
		^ {
			  aPosition.
			  (aPosition + aNumber) } ].
	^ {
		  (aPosition - (aNumber / 2)).
		  (aPosition + (aNumber / 2)) }
]

{ #category : 'accessing' }
MRViolinPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the lines in points (1.5 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'axes' }
MRViolinPlot >> managedTicksOn: anAxis [
	"Answer a tick at each of my positions on my position axis, labeled by the position."

	(anAxis ~= self positionAxis or: [ datasets isEmpty ]) ifTrue: [ ^ nil ].
	^ self positions with: (MRTickLocator labelsFor: self positions) asArray collect: [ :position :text | position -> text asString ]
]

{ #category : 'private - patches' }
MRViolinPlot >> newBodyOf: aStatistics at: aPosition halfWidth: aNumber dataset: anIndex [
	"Answer the body of a violin: a polygon up one side of the density estimate, scaled so that its highest density is aNumber away from aPosition, and down the other side."

	| scale lows highs |
	scale := aNumber / aStatistics densities max.
	lows := aStatistics coordinates with: aStatistics densities collect: [ :value :density |
		        (side = #high
			         ifTrue: [ aPosition ]
			         ifFalse: [ aPosition - (density * scale) ]) @ value ].
	highs := aStatistics coordinates with: aStatistics densities collect: [ :value :density |
		         (side = #low
			          ifTrue: [ aPosition ]
			          ifFalse: [ aPosition + (density * scale) ]) @ value ].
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
	"Build the parts of each violin, then answer them in drawing order: the bodies, then the lines above them."

	| roles |
	roles := #( #bodies #means #maxima #minima #bars #medians #quantiles ).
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
	"Fill anElement with the face color of the violin anIndex, made transparent by my alpha (0.3 by default), and outline it in the same color."

	| color |
	color := self bodyColorAt: anIndex.
	anElement
		background: color;
		border: (BlBorder paint: color width: self class pixelsPerPoint)
]

{ #category : 'private - style' }
MRViolinPlot >> paintLine: anElement dataset: anIndex [
	"Stroke anElement in the line color of the violin anIndex, without my alpha: it makes only the bodies transparent."

	anElement border: (self
		 strokeColor: (self setting: (lineColor ifNil: [ defaultColors first ]) at: anIndex)
		 width: (lineWidth ifNil: [ 1.5 ])
		 style: #solid)
]

{ #category : 'accessing' }
MRViolinPlot >> parts [
	"Answer my patches by role: #bodies, #means, #maxima, #minima, #bars, #medians and #quantiles."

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
MRViolinPlot >> quantiles: aCollection [
	"Draw a line at each quantile, given as fractions between 0 and 1: one collection for all violins, or one collection per violin."

	quantiles := aCollection.
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> showExtrema: aBoolean [
	"Draw lines at the minimum and maximum of each violin and a bar between them (true by default)."

	showExtrema := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> showMeans: aBoolean [
	"Draw a line at the mean of each violin (false by default)."

	showMeans := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> showMedians: aBoolean [
	"Draw a line at the median of each violin (false by default)."

	showMedians := aBoolean.
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> side: aSymbol [
	"Set which half of the violins to draw: #both (the default), #low (below or left of the positions) or #high (above or right of them)."

	(#( #both #low #high ) includes: aSymbol) ifFalse: [ ^ self error: 'Unknown side: ' , aSymbol printString ].
	side := aSymbol.
	self refresh
]

{ #category : 'accessing' }
MRViolinPlot >> statistics [
	"Answer the `MRViolinStatistics` of each violin."

	^ statistics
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
MRViolinPlot >> widths: aNumberOrCollection [
	"Set the largest width of the violins, in data units: one number for all (0.5 by default) or one per violin."

	((self isMany: aNumberOrCollection) and: [ aNumberOrCollection size ~= datasets size ]) ifTrue: [
		^ self error: 'One width per violin is needed' ].
	widths := aNumberOrCollection.
	self refresh
]

{ #category : 'deprecated' }
MRViolinPlot >> x: aCollection [

	self
		deprecated: 'Use #values:, as the shared vocabulary of plotters keeps x for x values.'
		on: '2026-12-26'
		in: #Pharo15
		transformWith: '`@receiver x: `@argument' -> '`@receiver values: `@argument'.
	self values: aCollection
]
