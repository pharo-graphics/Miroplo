"
I am a joint plot: a chart of points (x, y) with the distribution of the x values above it and of the y values on its right, as seaborn's jointplot.

## Examples

```
MRJointPlot exampleVariations
```

## Design Rationale

- I am built around a main chart (`around:`), given or made for a plotter, rather than from data: any plotter showing points (scatter, hexbin, regression, bivariate density, as they answer `canBeDisplayedIn:`) can stand in the middle, with its own settings; its data come back for the margins through `pairsOfValues`, in its color (`colorOfPoints`).
- The marginal charts share the limits of the main chart and their plot areas line up with its own (fixed margins). They show one histogram per plotter (`marginalHistograms`), or a density when the main chart has several groups (`marginalDensities`, seaborn's hue), clipped to the shared limits.
- The layout is three linear rows and columns weighted by `ratio:` (5, as seaborn's ratio), not a figure grid, whose cells are all the same size.

## Usage

1. `MRJointPlot class>>around:` creates me; I am shown as a chart (see `MRCompositeChart`).
2. When the plotters of the main chart change data, `refreshMarginals` shows their distributions again.
"
Class {
	#name : 'MRJointPlot',
	#superclass : 'MRCompositeChart',
	#instVars : [
		'main',
		'top',
		'right',
		'ratio',
		'showsDensities',
		'topRow',
		'bottomRow',
		'corner'
	],
	#category : 'Miroplo-Composite',
	#package : 'Miroplo',
	#tag : 'Composite'
}

{ #category : 'instance creation' }
MRJointPlot class >> around: aChartOrPlotter [
	"Answer a joint plot whose main chart is aChartOrPlotter, or a chart holding the plotter aChartOrPlotter, with the distributions of its x values above it and of its y values on its right."

	| chart |
	chart := aChartOrPlotter isChart
		         ifTrue: [ aChartOrPlotter ]
		         ifFalse: [
			         MRChart new
				         addPlotter: aChartOrPlotter;
				         yourself ].
	^ self new
		  setMain: chart;
		  yourself
]

{ #category : 'base examples' }
MRJointPlot class >> basePenguinBills [
	"The bills of the penguins as points, with the histograms of their lengths and depths."

	<baseExample>
	^ self instancePenguinBills
]

{ #category : 'base examples' }
MRJointPlot class >> basePenguinsBySpecies [
	"One color per species, the margins showing their densities: seaborn's jointplot(..., hue='species')."

	<baseExample>
	| chart |
	chart := MRChart new.
	MRRegressionPlotSeabornExamples penguinSpecies do: [ :species |
		chart addPlotter: ((MRScatterPlot
			  xValues: (species value collect: [ :each | MRHexbinPlotSeabornExamples penguinBillLengths at: each ])
			  yValues: (species value collect: [ :each | MRHexbinPlotSeabornExamples penguinBillDepths at: each ]))
				 label: species key;
				 yourself) ].
	^ (self around: chart)
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRJointPlot class >> basePenguinsDensities [
	"Bivariate densities per species in the middle, densities in the margins: seaborn's jointplot(..., hue='species', kind='kde')."

	<baseExample>
	| chart |
	chart := MRChart new.
	MRRegressionPlotSeabornExamples penguinSpecies do: [ :each |
		chart addPlotter: (MRBivariateDensityPlotSeabornExamples densityOf: each) ].
	^ (self around: chart)
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRJointPlot class >> basePenguinsHexbin [
	"Hexagons in the middle, the chart of `MRHexbinPlotSeabornExamples class>>baseSeabornPenguinBills`: seaborn's jointplot(..., kind='hex')."

	<baseExample>
	^ self around: MRHexbinPlotSeabornExamples baseSeabornPenguinBills
]

{ #category : 'base examples' }
MRJointPlot class >> basePenguinsRegression [
	"A regression in the middle and densities in the margins: seaborn's jointplot(..., kind='reg')."

	<baseExample>
	^ (self around:
		   (MRRegressionPlot
			    xValues: MRHexbinPlotSeabornExamples penguinBillLengths
			    yValues: MRHexbinPlotSeabornExamples penguinBillDepths))
		  marginalDensities;
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'examples' }
MRJointPlot class >> exampleVariations [
	"Show joint plots of the penguin bills: points, one color per species, hexagons, a regression and densities."

	<example>
	^ self figureOfVariations show: 'Joint plots'
]

{ #category : 'private' }
MRJointPlot class >> figureOfVariations [

	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 1100 @ 1000.
	figure chartAtRow: 1 column: 1 put: (self basePenguinsBySpecies
		 title: 'scatter, per species';
		 yourself).
	figure chartAtRow: 1 column: 2 put: (self basePenguinsHexbin
		 title: 'hexbin';
		 yourself).
	figure chartAtRow: 2 column: 1 put: (self basePenguinsRegression
		 title: 'regression, marginalDensities';
		 yourself).
	figure chartAtRow: 2 column: 2 put: (self basePenguinsDensities
		 title: 'bivariate densities, per species';
		 yourself).
	^ figure
]

{ #category : 'instances' }
MRJointPlot class >> instancePenguinBills [
	"Answer the joint plot of the bill lengths and depths of the penguins: seaborn's jointplot(data=penguins, x='bill_length_mm', y='bill_depth_mm')."

	<sampleInstance>
	^ (self around:
		   (MRScatterPlot xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths))
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'description' }
MRJointPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for joint plots."

	(aBuilder choice: #marginals)
		option: #histograms send: #marginalHistograms;
		option: #densities send: #marginalDensities;
		default: #histograms;
		help: 'Show the distributions in the margins as histograms or as densities.'.
	(aBuilder number: #ratio:)
		default: 5;
		minimum: 1;
		maximum: 10;
		step: 1;
		showing: #( 2 );
		help: 'Make the main chart this many times as wide and as high as the marginal ones.'.
	super parametersOn: aBuilder
]

{ #category : 'composites' }
MRJointPlot class >> showsPairsOfValues [
	"Answer true: my main chart shows points (x, y)."

	^ true
]

{ #category : 'private' }
MRJointPlot >> applyRatio [
	"Give the main chart ratio times the width and the height of the marginal ones."

	topRow constraintsDo: [ :c | c vertical matchParent. c linear weight: 1 ].
	bottomRow constraintsDo: [ :c | c vertical matchParent. c linear weight: ratio ].
	{ top. main } do: [ :each | each constraintsDo: [ :c | c horizontal matchParent. c vertical matchParent. c linear weight: ratio ] ].
	{ corner. right } do: [ :each | each constraintsDo: [ :c | c horizontal matchParent. c vertical matchParent. c linear weight: 1 ] ].
	self requestLayout
]

{ #category : 'private' }
MRJointPlot >> fillMarginals [
	"Show in my marginal charts the distribution of the x values and of the y values of each plotter of my main chart, in its color: histograms, or densities."

	top removeAllPlotters.
	right removeAllPlotters.
	self pointPlotters do: [ :each |
		| pairs |
		pairs := each pairsOfValues.
		top addPlotter: (self marginalOf: pairs first color: each colorOfPoints).
		right addPlotter: ((self marginalOf: pairs last color: each colorOfPoints)
				 beHorizontal;
				 yourself) ]
]

{ #category : 'accessing' }
MRJointPlot >> mainChart [
	"Answer the chart in my middle."

	^ main
]

{ #category : 'options' }
MRJointPlot >> marginalDensities [
	"Show the distributions in the margins as densities, the default for several groups of points (seaborn's hue)."

	showsDensities := true.
	self fillMarginals
]

{ #category : 'options' }
MRJointPlot >> marginalHistograms [
	"Show the distributions in the margins as histograms, the default for one group of points."

	showsDensities := false.
	self fillMarginals
]

{ #category : 'private' }
MRJointPlot >> marginalOf: someValues color: aColor [

	showsDensities ifTrue: [
		^ (MRDensityPlot values: someValues)
			  color: aColor;
			  yourself ].
	^ (MRHistogramPlot xValues: someValues)
		  color: aColor;
		  edgeColor: Color white;
		  yourself
]

{ #category : 'private' }
MRJointPlot >> pointPlotters [
	"Answer the plotters of my main chart showing points (x, y): one marginal plot each."

	^ main plotters select: [ :each | each class canBeDisplayedIn: self class ]
]

{ #category : 'options' }
MRJointPlot >> ratio [

	^ ratio
]

{ #category : 'options' }
MRJointPlot >> ratio: aNumber [
	"Make my main chart aNumber times as wide and as high as my marginal charts (5 by default, as seaborn's ratio)."

	ratio := aNumber.
	self applyRatio
]

{ #category : 'options' }
MRJointPlot >> refreshMarginals [
	"Show again the distributions of the plotters of my main chart, after they changed."

	self fillMarginals
]

{ #category : 'accessing' }
MRJointPlot >> rightChart [
	"Answer the marginal chart on the right of my main chart, showing the y values."

	^ right
]

{ #category : 'private' }
MRJointPlot >> rowOf: aLeftElement and: aRightElement [

	^ BlElement new
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c | c horizontal matchParent ];
		addChildren: { aLeftElement. aRightElement };
		yourself
]

{ #category : 'initialization' }
MRJointPlot >> setMain: aChart [
	"Build my three charts around aChart: the marginal charts above and on the right share its x and y limits and line their plot areas up with it."

	main := aChart.
	ratio := 5.
	showsDensities := self pointPlotters size > 1.
	top := MRChart new hideTicks; hideFrame; yourself.
	right := MRChart new hideTicks; hideFrame; yourself.
	corner := BlElement new.
	charts := { main. top. right }.
	self setMargins.
	topRow := self rowOf: top and: corner.
	bottomRow := self rowOf: main and: right.
	body
		layout: BlLinearLayout vertical;
		addChildren: { topRow. bottomRow }.
	self applyRatio.
	top shareXOf: main.
	right shareY: #y of: main.
	self fillMarginals
]

{ #category : 'private' }
MRJointPlot >> setMargins [
	"Fix the margins of my charts so that their plot areas line up: room for the tick labels and the axis titles of the main chart on its left and at its bottom. The marginal plot areas clip what goes past the shared limits, such as the tails of densities."

	main margins: (BlInsets
		 top: 2
		 left: 64
		 bottom: 50
		 right: 2).
	top margins: (BlInsets
		 top: 4
		 left: 64
		 bottom: 2
		 right: 2).
	right margins: (BlInsets
		 top: 2
		 left: 2
		 bottom: 50
		 right: 8).
	{
		top.
		right } do: [ :each | each plotArea clipChildren: true ]
]

{ #category : 'testing' }
MRJointPlot >> showsDensities [

	^ showsDensities
]

{ #category : 'accessing' }
MRJointPlot >> topChart [
	"Answer the marginal chart above my main chart, showing the x values."

	^ top
]
