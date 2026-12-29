"
I am an ECDF plot of a `MRChart`, the empirical cumulative distribution function of one or several datasets: a step curve rising from 0, below the smallest value, to all the values, above the largest, one step up at each value. It compares distributions without choosing bins (`MRHistogramPlot`) or a bandwidth (`MRDensityPlot`): the median is where the curve crosses one half, and a steep part is where many values are.

## Examples

```
MREcdfPlot exampleVariations
```

## Design Rationale

- I speak the vocabulary of `MRDensityPlot`: `values:` takes numbers or one collection per dataset, each with a color of the palette of my chart or of `color:`, and a label of `label:`; `beHorizontal` / `beVertical`; the line styles of `TMRLineStyled`.
- What the heights are is an `MREcdfStatistic` chosen by `asProportions` (the default), `asCounts` or `asPercents`, as seaborn's stat, and not a Symbol: it computes the height and names the axis.
- `complementary` counts the values above each value instead, a curve falling to 0, as seaborn's complementary; `cumulative` comes back.
- Equal values make one higher step. The curve is computed once per setting (`curves`, value @ height) and drawn as one open `MRPolygonPatch` per dataset.

## Usage

1. `MREcdfPlot class>>values:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting recomputes my curves; `whenPatch:do:` adds an interaction handler to my curves, kept across refreshes.
"
Class {
	#name : 'MREcdfPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'datasets',
		'curves',
		'statistic',
		'isComplementary',
		'isHorizontal',
		'color',
		'lineWidth',
		'lineStyle'
	],
	#category : 'Miroplo-Ecdf',
	#package : 'Miroplo',
	#tag : 'Ecdf'
}

{ #category : 'base examples' }
MREcdfPlot class >> baseQuickStart [
	"The ECDFs of three samples, one curve each, labeled: values: takes one collection per sample."

	<baseExample>
	^ (self values: MRDensityPlot threeSamples)
		  label: #( 'a' 'b' 'c' );
		  yourself
]

{ #category : 'base examples' }
MREcdfPlot class >> baseThreeSamples [
	"Three samples, one step curve each, rising from 0 to 1."

	<baseExample>
	^ self chartOf: self instanceThreeSamples title: 'Three samples'
]

{ #category : 'base examples' }
MREcdfPlot class >> baseTipsByTime [
	"The bills of the lunches and of the dinners: the lunches rise first, they are smaller."

	<baseExample>
	^ (self chartOf: self instanceTipsByTime title: 'Bills by time')
		  xLabel: 'total_bill';
		  yourself
]

{ #category : 'private - demo' }
MREcdfPlot class >> chartOf: anEcdfPlot title: aString [
	"Answer a chart of anEcdfPlot with seaborn's axis titles: the values, and the name of its statistic."

	| chart valueTitle statTitle |
	chart := MRChart new.
	chart
		addPlotter: anEcdfPlot;
		title: aString.
	valueTitle := 'value'.
	statTitle := anEcdfPlot statistic name.
	anEcdfPlot isHorizontal
		ifTrue: [
			chart
				xLabel: statTitle;
				yLabel: valueTitle ]
		ifFalse: [
			chart
				xLabel: valueTitle;
				yLabel: statTitle ].
	(anEcdfPlot labelAt: 1) ifNotNil: [ chart legend ].
	^ chart
]

{ #category : 'examples' }
MREcdfPlot class >> exampleVariations [
	"Show the same bills four ways: as proportions, as counts, complementary, and horizontal."

	<example>
	| figure variations |
	variations := {
		              ('asProportions (default)' -> [ :plot | plot ]).
		              ('asCounts' -> [ :plot | plot asCounts ]).
		              ('complementary' -> [ :plot | plot complementary ]).
		              ('beHorizontal, asPercents' -> [ :plot |
			               plot
				               beHorizontal;
				               asPercents ]) }.
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 1000 @ 750.
	variations withIndexDo: [ :each :index |
		| plot |
		plot := self instanceTipsByTime.
		each value value: plot.
		figure chartAtRow: index - 1 // 2 + 1 column: index - 1 \\ 2 + 1 put: (self chartOf: plot title: each key) ].
	^ figure show: 'ECDF variations'
]

{ #category : 'instances' }
MREcdfPlot class >> instanceThreeSamples [
	"Answer the ECDFs of three samples of different means and deviations, labeled."

	<sampleInstance>
	^ (self values: MRDensityPlot threeSamples)
		  label: #( 'a' 'b' 'c' );
		  yourself
]

{ #category : 'instances' }
MREcdfPlot class >> instanceTipsByTime [
	"Answer the ECDFs of the bills of the lunches and of the dinners of seaborn's tips."

	<sampleInstance>
	^ (self values: {
		   MRDensityPlotSeabornExamples tipsLunchBills.
		   MRDensityPlotSeabornExamples tipsDinnerBills })
		  color: MRDensityPlotSeabornExamples deepColors;
		  label: #( 'Lunch' 'Dinner' );
		  yourself
]

{ #category : 'description' }
MREcdfPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for ECDF plots."

	(aBuilder choice: #stat)
		option: #proportions send: #asProportions;
		option: #counts send: #asCounts;
		option: #percents send: #asPercents;
		default: #proportions;
		help: 'Show the fraction, the number or the percent of the values at or below each value.'.
	(aBuilder choice: #direction)
		option: #cumulative send: #cumulative;
		option: #complementary send: #complementary;
		default: #cumulative;
		help: 'Count the values at or below each value (rising), or above it (falling).'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Put the values on the x axis, or on the y axis.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw every curve in this color.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 3 );
		help: 'Set the width of the curves, in points.'.
	(aBuilder choice: #lineStyle)
		option: #solid send: #lineStyleSolid;
		option: #dashed send: #lineStyleDashed;
		option: #dotted send: #lineStyleDotted;
		option: #dashdot send: #lineStyleDashdot;
		default: #solid;
		help: 'Draw the curves solid, with dashes, dots, or both.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MREcdfPlot class >> values: aCollection [
	"Answer the ECDF of aCollection: numbers, or one collection of numbers per dataset."

	^ self new
		  values: aCollection;
		  yourself
]

{ #category : 'options' }
MREcdfPlot >> asCounts [
	"Show the number of values at or below each value. As seaborn's stat='count'."

	statistic := MREcdfStatistic count.
	self refresh
]

{ #category : 'options' }
MREcdfPlot >> asPercents [
	"Show the percent of the values at or below each value, from 0 to 100. As seaborn's stat='percent'."

	statistic := MREcdfStatistic percent.
	self refresh
]

{ #category : 'options' }
MREcdfPlot >> asProportions [
	"Show the fraction of the values at or below each value, from 0 to 1, the default. As seaborn's stat='proportion'."

	statistic := MREcdfStatistic proportion.
	self refresh
]

{ #category : 'options' }
MREcdfPlot >> beHorizontal [
	"Put the values on the y axis and the heights on the x axis."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MREcdfPlot >> beVertical [
	"Put the values on the x axis and the heights on the y axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - style' }
MREcdfPlot >> color [

	^ color
]

{ #category : 'accessing - style' }
MREcdfPlot >> color: aColorOrCollection [
	"Set the color of the curves: one for all or one per dataset."

	color := aColorOrCollection.
	self refresh
]

{ #category : 'accessing - style' }
MREcdfPlot >> colorAt: anIndex [
	"Answer the color of a dataset: my color, or the one my chart gave it."

	color ifNotNil: [ ^ self setting: color at: anIndex ].
	^ defaultColors ifNil: [ self paletteColorAt: anIndex ] ifNotNil: [ :colors | colors at: anIndex - 1 \\ colors size + 1 ]
]

{ #category : 'axes' }
MREcdfPlot >> colorCount [
	"Answer one color of the palette per dataset."

	^ datasets size max: 1
]

{ #category : 'options' }
MREcdfPlot >> complementary [
	"Show the values above each value instead, a curve falling to 0. As seaborn's complementary=True."

	isComplementary := true.
	self refresh
]

{ #category : 'private - computing' }
MREcdfPlot >> compute [
	"Compute the step curve of each dataset."

	curves := datasets collect: [ :each | self curveOf: each ]
]

{ #category : 'options' }
MREcdfPlot >> cumulative [
	"Show the values at or below each value, a curve rising from 0, the default."

	isComplementary := false.
	self refresh
]

{ #category : 'computing' }
MREcdfPlot >> curveOf: aCollectionOfNumbers [
	"Answer the vertices of the step curve of aCollectionOfNumbers, as value @ height: at each distinct value, a vertical step from the height of the values below it to the height of the values at or below it (the other way when complementary), joined by horizontal lines."

	| distinct counts total below vertices |
	aCollectionOfNumbers ifEmpty: [ ^ #(  ) ].
	counts := aCollectionOfNumbers asBag.
	distinct := counts asSet sorted.
	total := aCollectionOfNumbers size.
	below := 0.
	vertices := OrderedCollection new.
	distinct do: [ :value |
		vertices add: value @ (self heightOf: below among: total).
		below := below + (counts occurrencesOf: value).
		vertices add: value @ (self heightOf: below among: total) ].
	^ vertices asArray
]

{ #category : 'accessing' }
MREcdfPlot >> curves [
	"Answer the vertices of the step curve of each dataset, as value @ height."

	^ curves
]

{ #category : 'computing' }
MREcdfPlot >> heightOf: aCount among: aTotal [
	"Answer the height of the curve when aCount values of aTotal are at or below a value."

	^ statistic
		  heightOf: (isComplementary
			   ifTrue: [ aTotal - aCount ]
			   ifFalse: [ aCount ])
		  among: aTotal
]

{ #category : 'initialization' }
MREcdfPlot >> initialize [

	super initialize.
	datasets := #(  ).
	curves := #(  ).
	statistic := MREcdfStatistic proportion.
	isComplementary := false.
	isHorizontal := false.
	lineWidth := 1.5.
	lineStyle := #solid
]

{ #category : 'testing' }
MREcdfPlot >> isComplementary [

	^ isComplementary
]

{ #category : 'testing' }
MREcdfPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'accessing' }
MREcdfPlot >> labelAt: anIndex [
	"Answer the label of a dataset, nil without one. A single label is the one of the first dataset."

	(self isMany: label) ifTrue: [ ^ label at: anIndex ].
	^ anIndex = 1
		  ifTrue: [ label ]
		  ifFalse: [ nil ]
]

{ #category : 'axes' }
MREcdfPlot >> legendEntries [
	"Answer, for each dataset with a label, its label and a line of its color."

	^ (1 to: curves size) select: [ :index | (self labelAt: index) isNotNil ] thenCollect: [ :index |
		  (self labelAt: index) asString -> (BlElement new
			   extent: 20 @ 2;
			   background: (self colorAt: index);
			   yourself) ]
]

{ #category : 'accessing - style' }
MREcdfPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MREcdfPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MREcdfPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the curves in points (1.5 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MREcdfPlot >> newPatches [
	"Answer one open polygon per dataset, its step curve."

	^ (1 to: curves size) collect: [ :index |
		  | polygon |
		  polygon := MRPolygonPatch new
			             plotter: self;
			             dataset: index;
			             closed: false;
			             dataVertices: ((curves at: index) collect: [ :each | self oriented: each ]);
			             yourself.
		  polygon border: (self strokeColor: (self colorAt: index) width: lineWidth style: lineStyle).
		  patchHandlers do: [ :each | self addHandler: each to: polygon ].
		  polygon ]
]

{ #category : 'private' }
MREcdfPlot >> oriented: aPoint [
	"Answer aPoint, given as value @ height, in data coordinates."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private' }
MREcdfPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'accessing' }
MREcdfPlot >> statistic [
	"Answer what my value axis shows (`MREcdfStatistic`)."

	^ statistic
]

{ #category : 'axes' }
MREcdfPlot >> stickyValuesOn: anAxis [
	"Answer 0 on the axis of the heights: the curves start or end on it."

	^ anAxis = #x = isHorizontal
		  ifTrue: [ #( 0 ) ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing - data' }
MREcdfPlot >> values [

	^ datasets
]

{ #category : 'accessing - data' }
MREcdfPlot >> values: aCollection [
	"Set the numbers whose distribution I show: numbers, or one collection of numbers per dataset."

	datasets := (aCollection isEmpty or: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]
