"
I am a rug plot of a `MRChart`: one short tick per value along the side of the plot area, on the bottom for values of the x axis, on the left for values of the y axis (`beHorizontal`). I show where each observation is, which a density, a histogram or a scatter plot of the same chart summarizes or hides.

## Examples

```
MRRugPlot exampleVariations
```

## Design Rationale

- I am meant to be added to a chart showing other plots of the same values, as seaborn's rugplot: the length of my ticks is a fraction of the plot area (`height:`, 0.025 by default as in seaborn), not a data value, so my ticks stay on the side whatever the limits of the other axis, and I take no room on it. My patches (`MRRugPatch`) compute their pixel bounds from the plot area and give autoscaling only their value.
- I speak the vocabulary of the other plots of numbers: `values:` takes numbers or one collection per dataset, each with a color of the palette of my chart or of `color:`; `lineWidth:` is the thickness of the ticks; alpha makes dense rugs readable.

## Usage

1. `MRRugPlot class>>values:` creates me; `MRChart>>addPlotter:` shows me, usually beside a `MRDensityPlot`, a `MRHistogramPlot` or a `MRScatterPlot`.
2. Each setting refreshes my ticks; `whenPatch:do:` adds an interaction handler to them.
"
Class {
	#name : 'MRRugPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'datasets',
		'isHorizontal',
		'height',
		'color',
		'lineWidth'
	],
	#category : 'Miroplo-Rug',
	#package : 'Miroplo',
	#tag : 'Rug'
}

{ #category : 'base examples' }
MRRugPlot class >> baseOnBothAxesOfAScatter [
	"The bills of the penguins, their lengths against their depths, with a rug on each axis: seaborn's rugplot added to a scatterplot."

	<baseExample>
	| lengths depths chart |
	lengths := MRHexbinPlotSeabornExamples penguinBillLengths.
	depths := MRHexbinPlotSeabornExamples penguinBillDepths.
	chart := MRChart new.
	chart
		addPlotter: ((self values: lengths)
			 alpha: 0.5;
			 yourself);
		addPlotter: ((MRScatterPlot xValues: lengths yValues: depths)
			 alpha: 0.6;
			 yourself);
		addPlotter: ((self values: depths)
			 beHorizontal;
			 alpha: 0.5;
			 yourself).
	^ chart
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'base examples' }
MRRugPlot class >> baseTwoGroups [
	"A rug alone: the two groups show as two dense bands of ticks."

	<baseExample>
	^ self instanceTwoGroups
]

{ #category : 'base examples' }
MRRugPlot class >> baseUnderADensity [
	"The bills of seaborn's tips: a rug under their density, the ticks telling where the curve comes from. The rug is the first plotter, the one the Studio sets."

	<baseExample>
	| bills chart |
	bills := MRDensityPlotSeabornExamples tipsBills.
	chart := MRChart new.
	chart
		addPlotter: ((self values: bills)
			 color: Color black;
			 yourself);
		addPlotter: (MRDensityPlot values: bills).
	^ chart
		  xLabel: 'total_bill';
		  yLabel: 'Density';
		  yourself
]

{ #category : 'examples' }
MRRugPlot class >> exampleVariations [
	"Show rugs added to other plots of the same chart: alone, under a density, under a histogram with taller ticks, and on both axes of a scatter plot."

	<example>
	| figure histogram |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 1000 @ 750.
	figure chartAtRow: 1 column: 1 put: (MRChart new
		 addPlotter: self instanceTwoGroups;
		 title: 'alone';
		 yourself).
	figure chartAtRow: 1 column: 2 put: (self baseUnderADensity
		 title: 'under a density';
		 yourself).
	histogram := MRChart new.
	histogram
		addPlotter: (MRHistogramPlot xValues: MRDensityPlot twoGroups);
		addPlotter: ((self values: MRDensityPlot twoGroups)
			 height: 0.08;
			 color: Color black;
			 lineWidth: 0.5;
			 yourself);
		title: 'height: 0.08 under a histogram'.
	figure chartAtRow: 2 column: 1 put: histogram.
	figure chartAtRow: 2 column: 2 put: (self baseOnBothAxesOfAScatter
		 title: 'on both axes of a scatter plot';
		 yourself).
	^ figure show: 'Rug variations'
]

{ #category : 'instances' }
MRRugPlot class >> instanceTwoGroups [
	"Answer a rug of numbers gathered in two groups, around 0 and around 4."

	<sampleInstance>
	^ self values: MRDensityPlot twoGroups
]

{ #category : 'description' }
MRRugPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for rug plots."

	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Mark values of the x axis on the bottom of the plot area, or of the y axis along its left side.'.
	(aBuilder number: #height:)
		default: 0.025;
		minimum: 0.005;
		maximum: 0.5;
		step: 0.005;
		showing: #( 0.1 );
		help: 'Set the length of the ticks, as a fraction of the plot area.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw every tick in this color.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0.25;
		maximum: 5;
		step: 0.25;
		showing: #( 2 );
		help: 'Set the width of the ticks, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRRugPlot class >> values: aCollection [
	"Answer a rug of aCollection: numbers, or one collection of numbers per dataset."

	^ self new
		  values: aCollection;
		  yourself
]

{ #category : 'options' }
MRRugPlot >> beHorizontal [
	"Mark values of the y axis, with ticks along the left side of the plot area."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRRugPlot >> beVertical [
	"Mark values of the x axis, with ticks standing on the bottom of the plot area, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - style' }
MRRugPlot >> color [

	^ color
]

{ #category : 'accessing - style' }
MRRugPlot >> color: aColorOrCollection [
	"Set the color of the ticks: one for all or one per dataset."

	color := aColorOrCollection.
	self refresh
]

{ #category : 'accessing - style' }
MRRugPlot >> colorAt: anIndex [
	"Answer the color of a dataset: my color, or the one my chart gave it."

	color ifNotNil: [ ^ self setting: color at: anIndex ].
	^ defaultColors ifNil: [ self paletteColorAt: anIndex ] ifNotNil: [ :colors | colors at: anIndex - 1 \\ colors size + 1 ]
]

{ #category : 'axes' }
MRRugPlot >> colorCount [
	"Answer one color of the palette per dataset."

	^ datasets size max: 1
]

{ #category : 'private - computing' }
MRRugPlot >> compute [
	"Nothing to compute: each value is a tick."

	^ self
]

{ #category : 'accessing - style' }
MRRugPlot >> height [

	^ height
]

{ #category : 'accessing - style' }
MRRugPlot >> height: aFraction [
	"Set the length of the ticks as a fraction of the plot area (0.025 by default, as seaborn's height)."

	height := aFraction.
	self refresh
]

{ #category : 'initialization' }
MRRugPlot >> initialize [

	super initialize.
	datasets := #(  ).
	isHorizontal := false.
	height := 0.025.
	lineWidth := 1
]

{ #category : 'testing' }
MRRugPlot >> isHorizontal [

	^ isHorizontal
]

{ #category : 'accessing - style' }
MRRugPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRRugPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the ticks in points (1 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRRugPlot >> newPatches [
	"Answer a tick per value of each dataset."

	| ticks |
	ticks := OrderedCollection new.
	datasets withIndexDo: [ :numbers :index | numbers do: [ :each | ticks add: (self newTickAt: each dataset: index) ] ].
	^ ticks asArray
]

{ #category : 'private' }
MRRugPlot >> newTickAt: aNumber dataset: anIndex [

	| tick |
	tick := MRRugPatch new
		        plotter: self;
		        dataset: anIndex;
		        value: aNumber;
		        isHorizontal: isHorizontal;
		        heightFraction: height;
		        thickness: lineWidth * self class pixelsPerPoint;
		        background: (self paintOf: (self colorAt: anIndex));
		        yourself.
	patchHandlers do: [ :each | self addHandler: each to: tick ].
	^ tick
]

{ #category : 'accessing - data' }
MRRugPlot >> values [

	^ datasets
]

{ #category : 'accessing - data' }
MRRugPlot >> values: aCollection [
	"Set the numbers I mark: numbers, or one collection of numbers per dataset."

	datasets := (aCollection isEmpty or: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]
