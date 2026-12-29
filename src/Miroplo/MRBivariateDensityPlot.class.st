"
I am the density of points in the plane, estimated by a kernel and drawn as the contours of `MRContourPlot`: seaborn's bivariate kdeplot. I show where points are dense when a scatter plot has too many of them to tell.

## Examples

```
MRBivariateDensityPlotSeabornExamples examplePenguins
```

## Design Rationale

- I compute the grid of my superclass from my points (`xValues:yValues:`): a `MRBivariateKernelDensity` on `points:` by `points:` values (60 by default), extending `cut:` kernel deviations (3) beyond the extreme points.
- My levels are seaborn's iso-proportions: each contour encloses a proportion of the density mass, the lowest one 1 - `threshold:` (0.95 by default), the others evenly spaced up from it; `levels:` sets how many (9, seaborn's levels=10 without its top level, which is a point). The proportions of mass are comparable from one dataset to another, where values of the density are not.
- As seaborn, I draw outlines in one color by default, and leave the region below the lowest level empty when filled: one color per dataset makes several densities on one chart readable (one per group, with `label:`).
- The kernel width follows the vocabulary of `MRDensityPlot`: `bandwidthByScott` (the default) and `bandwidthFactor:`.

## Usage

1. `MRBivariateDensityPlot class>>xValues:yValues:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting estimates the density again; `estimate` answers it.
"
Class {
	#name : 'MRBivariateDensityPlot',
	#superclass : 'MRContourPlot',
	#instVars : [
		'pointXs',
		'pointYs',
		'bandwidth',
		'cut',
		'points',
		'threshold',
		'estimate'
	],
	#category : 'Miroplo-Contour',
	#package : 'Miroplo',
	#tag : 'Contour'
}

{ #category : 'base examples' }
MRBivariateDensityPlot class >> basePenguinBills [
	"The density of the bills of the penguins, as contour lines."

	<baseExample>
	^ MRChart new
		  addPlotter: self instancePenguinBills;
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'base examples' }
MRBivariateDensityPlot class >> baseQuickStart [
	"The density of the bill lengths and depths of the penguins, filled: xValues:yValues: takes the points."

	<baseExample>
	^ (self xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths)
		  displayedAsAreas;
		  yourself
]

{ #category : 'composites' }
MRBivariateDensityPlot class >> canBeDisplayedIn: aCompositeClass [
	"Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y)."

	^ aCompositeClass showsPairsOfValues
]

{ #category : 'instances' }
MRBivariateDensityPlot class >> instancePenguinBills [
	"Answer the density of the bill lengths and depths of the penguins."

	<sampleInstance>
	^ self xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths
]

{ #category : 'description' }
MRBivariateDensityPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for bivariate density plots."

	(aBuilder choice: #display)
		option: #outlines send: #displayedAsOutlines;
		option: #areas send: #displayedAsAreas;
		default: #outlines;
		help: 'Draw the contour lines, or fill the region above each level.'.
	(aBuilder number: #levels:)
		default: 9;
		minimum: 1;
		maximum: 20;
		step: 1;
		showing: #( 4 );
		help: 'Draw this many contours, enclosing evenly spaced proportions of the density mass.'.
	(aBuilder number: #threshold:)
		default: 0.05;
		minimum: 0;
		maximum: 0.9;
		step: 0.05;
		showing: #( 0.2 );
		help: 'Leave out the lowest region holding this fraction of the density mass.'.
	(aBuilder number: #bandwidthFactor:)
		default: 0.38;
		minimum: 0.05;
		maximum: 2;
		step: 0.05;
		showing: #( 0.2 0.8 );
		help:
			'Give the kernel the covariance of the points times the square of this factor: smaller shows more details (Scott''s rule gives about 0.38 for the penguins).'.
	(aBuilder number: #cut:)
		default: 3;
		minimum: 0;
		maximum: 6;
		step: 0.5;
		showing: #( 0 );
		help: 'Extend the grid this many kernel deviations beyond the extreme points.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw the contours in this color: the lines in it, the areas from a light tint to it.'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0.25;
		maximum: 5;
		step: 0.25;
		showing: #( 2.5 );
		help: 'Set the width of the contour lines, in points.'.
	MRPlotter parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRBivariateDensityPlot class >> xValues: someXs yValues: someYs [
	"Answer the density of the points (x, y), one y value per x value."

	^ self new
		  xValues: someXs yValues: someYs;
		  yourself
]

{ #category : 'computing' }
MRBivariateDensityPlot >> automaticLevelValues [
	"Answer the densities above which lie the proportions 1 - p of the mass, for my level count of p evenly spaced from my threshold to 1, 1 excluded: seaborn's iso-proportion levels."

	| sorted total running cumulative |
	sorted := (zValues flatCollect: [ :each | each ] as: Array) sort: [ :a :b | a >= b ].
	sorted isEmpty ifTrue: [ ^ #(  ) ].
	total := sorted sum.
	running := 0.
	cumulative := sorted collect: [ :each | (running := running + each) / total ].
	^ ((1 to: levelCount) collect: [ :k |
		| proportion index |
		proportion := threshold + ((1 - threshold) * (k - 1) / levelCount).
		index := (cumulative findFirst: [ :each | each >= (1 - proportion) ]) max: 1.
		sorted at: index ] as: Array) sort
]

{ #category : 'options' }
MRBivariateDensityPlot >> bandwidth [

	^ bandwidth
]

{ #category : 'options' }
MRBivariateDensityPlot >> bandwidthByScott [
	"Give the kernel the covariance of the points times the square of Scott's factor, n^(-1/6), the default."

	bandwidth := MRScottBandwidth new.
	self refresh
]

{ #category : 'options' }
MRBivariateDensityPlot >> bandwidthFactor: aNumber [
	"Give the kernel the covariance of the points times the square of aNumber: a smaller one shows more details, a larger one smoother contours."

	bandwidth := MRFactorBandwidth new factor: aNumber.
	self refresh
]

{ #category : 'composites' }
MRBivariateDensityPlot >> colorOfPoints [
	"Answer my color."

	^ self color
]

{ #category : 'private - computing' }
MRBivariateDensityPlot >> compute [
	"Estimate the density of my points on a grid, then choose my levels."

	estimate := nil.
	pointXs size > 2 ifTrue: [
		estimate := MRBivariateKernelDensity xValues: pointXs yValues: pointYs bandwidth: bandwidth.
		xValues := self gridFrom: pointXs min to: pointXs max deviation: estimate xDeviation.
		yValues := self gridFrom: pointYs min to: pointYs max deviation: estimate yDeviation.
		zValues := yValues collect: [ :y | xValues collect: [ :x | estimate densityAt: x @ y ] ] ].
	super compute
]

{ #category : 'options' }
MRBivariateDensityPlot >> cut [

	^ cut
]

{ #category : 'options' }
MRBivariateDensityPlot >> cut: aNumber [
	"Extend the grid aNumber kernel deviations beyond the extreme points (3 by default, as seaborn)."

	cut := aNumber.
	self refresh
]

{ #category : 'accessing' }
MRBivariateDensityPlot >> estimate [
	"Answer my density estimate, a MRBivariateKernelDensity."

	^ estimate
]

{ #category : 'testing' }
MRBivariateDensityPlot >> fillsBelowLowestLevel [
	"Answer false: below the lowest level lies the threshold of the mass left out, left empty as seaborn does."

	^ false
]

{ #category : 'private' }
MRBivariateDensityPlot >> gridFrom: aLow to: aHigh deviation: aDeviation [

	^ MRPlotter linspaceFrom: aLow - (cut * aDeviation) to: aHigh + (cut * aDeviation) count: points
]

{ #category : 'initialization' }
MRBivariateDensityPlot >> initialize [

	super initialize.
	pointXs := #(  ).
	pointYs := #(  ).
	bandwidth := MRScottBandwidth new.
	cut := 3.
	points := 60.
	threshold := 0.05.
	levelCount := 9.
	isFilled := false.
	isMapped := false
]

{ #category : 'options' }
MRBivariateDensityPlot >> levels: anInteger [
	"Draw anInteger contours enclosing evenly spaced proportions of the density mass, from 1 - threshold (9 by default, seaborn's levels=10 without its top level, a point)."

	super levels: anInteger
]

{ #category : 'composites' }
MRBivariateDensityPlot >> pairsOfValues [
	"Answer the x values and the y values of my points, for the marginal plots of a composite chart."

	^ { pointXs. pointYs }
]

{ #category : 'accessing - data' }
MRBivariateDensityPlot >> pointXs [
	"Answer the x values of the points whose density I estimate."

	^ pointXs
]

{ #category : 'accessing - data' }
MRBivariateDensityPlot >> pointYs [
	"Answer the y values of the points whose density I estimate."

	^ pointYs
]

{ #category : 'options' }
MRBivariateDensityPlot >> points [

	^ points
]

{ #category : 'options' }
MRBivariateDensityPlot >> points: anInteger [
	"Estimate the density on a grid of anInteger by anInteger points (60 by default)."

	points := anInteger.
	self refresh
]

{ #category : 'options' }
MRBivariateDensityPlot >> threshold [

	^ threshold
]

{ #category : 'options' }
MRBivariateDensityPlot >> threshold: aFraction [
	"Leave out the lowest region holding aFraction of the density mass: the lowest contour encloses the rest (0.05 by default, as seaborn's thresh)."

	threshold := aFraction.
	self refresh
]

{ #category : 'accessing - data' }
MRBivariateDensityPlot >> xValues: someXs yValues: someYs [
	"Set the points whose density I estimate, one y value per x value."

	pointXs := someXs asArray.
	pointYs := someYs asArray.
	self refresh
]
