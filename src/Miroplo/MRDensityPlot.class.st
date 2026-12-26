"
I am a density plot of a `MRChart`: I draw the estimated density of one or several datasets (`MRKernelDensity`) as curves over filled areas. Unlike a histogram, I have no bins to choose, but a `bandwidth:`.

## Examples

```
MRDensityPlot exampleThreeSamples.
MRDensityPlot exampleOptions.
MRDensityPlot exampleInteraction
```

## Design Rationale

- A curve goes beyond its values by three times the width of the kernel (`cut:`), where it is nearly 0. `cut: 0` stops it at the values, as the body of a violin (`MRViolinPlot`).
- The curves are drawn above all the areas. `alpha:` is the one of the areas (0.3 by default), which overlap.
- A single `label:` is the one of the first dataset; give one per dataset otherwise.

## Usage

1. `MRDensityPlot class>>of:` creates me with my datasets, and `MRChart>>addPlotter:` adds me to a chart, as `MRDensityPlot class>>exampleOptions` does with three curves of different bandwidths (see `MRPlotter`).
2. My patches answer their `dataset`, which interaction handlers given to `whenPatch:do:` use. `estimates` and `curves` answer my results.

## Invariants and Assumptions

- Each dataset holds at least two different numbers: an error is raised otherwise.
"
Class {
	#name : 'MRDensityPlot',
	#superclass : 'MRPlotter',
	#traits : 'TMRLineStyled',
	#classTraits : 'TMRLineStyled classTrait',
	#instVars : [
		'datasets',
		'bandwidth',
		'points',
		'cut',
		'fill',
		'color',
		'lineWidth',
		'lineStyle',
		'estimates',
		'curves',
		'isHorizontal'
	],
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'examples' }
MRDensityPlot class >> exampleInteraction [
	"Interaction handlers on the areas: hover an area to darken it, click it to see its sample and its bandwidth in the title."

	<example>
	| figure chart plot |
	figure := MRFigure new.
	chart := MRChart new.
	plot := chart addPlotter: self instanceThreeSamples.
	chart title: 'Click an area'.
	plot
		whenPatch: BlMouseEnterEvent do: [ :event :patch | patch opacity: 0.6 ];
		whenPatch: BlMouseLeaveEvent do: [ :event :patch | patch opacity: 1 ];
		whenPatch: BlClickEvent do: [ :event :patch |
			chart title: ('Sample {1}, bandwidth {2}' format: {
				 patch dataset.
				 ((plot estimates at: patch dataset) bandwidth printShowingDecimalPlaces: 2) }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Density plot interaction'
]

{ #category : 'examples' }
MRDensityPlot class >> exampleOptions [
	"Show density plots of several bandwidths, stopped at the values, horizontal, and over a histogram."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 900 @ 700.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceNarrowBandwidth;
			 addPlotter: self instanceScottBandwidth;
			 addPlotter: self instanceWideBandwidth;
			 title: 'bandwidth:';
			 legend;
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceCutAtTheValues;
			 title: 'cut: 0, lineStyleDashed';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceHorizontal;
			 title: 'beHorizontal, alpha: 0.5';
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: ((MRHistogramPlot xValues: self twoGroups)
				  binNumber: 25;
				  normalizedAsDensity;
				  color: ((MRSequentialPalette greys: 9) colorAt: 4);
				  yourself);
			 addPlotter: self instanceOverAHistogram;
			 title: 'over a histogram';
			 yourself).
	^ figure show: 'Density plot options'
]

{ #category : 'examples' }
MRDensityPlot class >> exampleThreeSamples [
	"Show the densities of three samples in one chart, with a legend."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceThreeSamples;
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Density plot'
]

{ #category : 'instances' }
MRDensityPlot class >> instanceCutAtTheValues [
	"Answer the density of the two groups stopped at the extreme values (cut: 0) and drawn with a dashed line (see `MRDensityPlot>>cut:`)."

	<sampleInstance>
	^ (self of: self twoGroups)
		  cut: 0;
		  lineStyleDashed;
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceHorizontal [
	"Answer the densities of three samples along the y axis, half transparent (see `MRDensityPlot>>beHorizontal`)."

	<sampleInstance>
	^ (self of: self threeSamples)
		  beHorizontal;
		  alpha: 0.5;
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceNarrowBandwidth [
	"Answer the unfilled density of the two groups with a narrow bandwidth (0.1), which follows the values closely (see `MRDensityPlot>>bandwidth:`)."

	<sampleInstance>
	^ self twoGroupsCurveWithBandwidth: 0.1
]

{ #category : 'instances' }
MRDensityPlot class >> instanceOverAHistogram [
	"Answer the density of the two groups as a thick unfilled curve of the first color of set1, to be drawn over a histogram of the same values."

	<sampleInstance>
	^ (self of: self twoGroups)
		  fill: false;
		  lineWidth: 3;
		  color: (MRQualitativePalette set1 colorAt: 1);
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceScottBandwidth [
	"Answer the unfilled density of the two groups with the bandwidth of Scott's rule, the default one."

	<sampleInstance>
	^ self twoGroupsCurveWithBandwidth: #scott
]

{ #category : 'instances' }
MRDensityPlot class >> instanceThreeSamples [
	"Answer the densities of three samples of different means and deviations, labeled first, second and third."

	<sampleInstance>
	^ (self of: self threeSamples)
		  label: #( 'first' 'second' 'third' );
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceTwoGroups [
	"Answer the density plot of numbers in two groups."

	<sampleInstance>
	^ self of: self twoGroups
]

{ #category : 'instances' }
MRDensityPlot class >> instanceWideBandwidth [
	"Answer the unfilled density of the two groups with a wide bandwidth (1), which merges the groups."

	<sampleInstance>
	^ self twoGroupsCurveWithBandwidth: 1
]

{ #category : 'private - demo' }
MRDensityPlot class >> normals: anInteger mean: aNumber deviation: anotherNumber seed: aSeed [
	"Answer anInteger normal random numbers, always the same ones for aSeed."

	| random |
	random := Random seed: aSeed.
	^ (1 to: anInteger) collect: [ :each | random nextNormalMean: aNumber deviation: anotherNumber ]
]

{ #category : 'instance creation' }
MRDensityPlot class >> of: aCollection [
	"Answer a density plot of aCollection: numbers, or one collection of numbers per dataset."

	^ self new
		  setDatasets: aCollection;
		  yourself
]

{ #category : 'private - demo' }
MRDensityPlot class >> threeSamples [
	"Answer three samples of different means and deviations."

	^ {
		  (self
			   normals: 200
			   mean: 0
			   deviation: 1
			   seed: 1).
		  (self
			   normals: 150
			   mean: 2
			   deviation: 0.7
			   seed: 2).
		  (self
			   normals: 100
			   mean: 3.5
			   deviation: 1.5
			   seed: 3) }
]

{ #category : 'private - demo' }
MRDensityPlot class >> twoGroups [
	"Answer two hundred numbers in two groups, around 0 and around 4."

	^ (self
		   normals: 120
		   mean: 0
		   deviation: 1
		   seed: 1) , (self
		   normals: 80
		   mean: 4
		   deviation: 0.8
		   seed: 2)
]

{ #category : 'private - demo' }
MRDensityPlot class >> twoGroupsCurveWithBandwidth: aNumberOrSymbol [
	"Answer the unfilled density of the two groups with the bandwidth aNumberOrSymbol, labeled with it."

	^ (self of: self twoGroups)
		  bandwidth: aNumberOrSymbol;
		  fill: false;
		  label: aNumberOrSymbol printString;
		  yourself
]

{ #category : 'private - style' }
MRDensityPlot >> areaColorAt: anIndex [
	"Answer the color of an area, made transparent by my alpha (0.3 by default)."

	^ (self colorAt: anIndex) alpha: (alpha ifNil: [ 0.3 ])
]

{ #category : 'accessing - options' }
MRDensityPlot >> bandwidth: aSymbolOrNumber [
	"Set the width of the kernel: #scott (the default), #silverman, or a number multiplying the standard deviation of the data. A smaller one shows more details (see `MRKernelDensity`)."

	bandwidth := aSymbolOrNumber.
	self refresh
]

{ #category : 'options' }
MRDensityPlot >> beHorizontal [
	"Put the values on the y axis and the densities on the x axis."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRDensityPlot >> beVertical [
	"Put the values on the x axis and the densities on the y axis, the default."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - options' }
MRDensityPlot >> color: aColorOrCollection [
	"Set the color of the curves and of their areas: one for all or one per dataset."

	color := aColorOrCollection.
	self refresh
]

{ #category : 'private - style' }
MRDensityPlot >> colorAt: anIndex [
	"Answer the color of a dataset: my color, or the one my chart gave it."

	color ifNotNil: [ ^ self setting: color at: anIndex ].
	^ defaultColors at: anIndex - 1 \\ defaultColors size + 1
]

{ #category : 'axes' }
MRDensityPlot >> colorCount [
	"Answer one color of the palette per dataset."

	^ datasets size
]

{ #category : 'private - computing' }
MRDensityPlot >> compute [

	estimates := datasets collect: [ :each | MRKernelDensity of: each bandwidth: bandwidth ].
	curves := datasets with: estimates collect: [ :values :estimate | self curveOf: values estimate: estimate ]
]

{ #category : 'private - computing' }
MRDensityPlot >> curveOf: aCollectionOfNumbers estimate: aKernelDensity [

	| margin |
	margin := cut * aKernelDensity bandwidth.
	^ (MRPlotter linspaceFrom: aCollectionOfNumbers min - margin to: aCollectionOfNumbers max + margin count: points) collect: [ :each |
		  each @ (aKernelDensity densityAt: each) ]
]

{ #category : 'accessing - results' }
MRDensityPlot >> curves [
	"Answer the points of each curve, as value @ density."

	^ curves
]

{ #category : 'accessing - options' }
MRDensityPlot >> cut: aNumber [
	"Set how far each curve goes beyond its smallest and largest values, in widths of the kernel: 3 by default, where it is nearly 0; 0 stops it at the values."

	cut := aNumber.
	self refresh
]

{ #category : 'accessing - results' }
MRDensityPlot >> estimates [
	"Answer the `MRKernelDensity` of each dataset."

	^ estimates
]

{ #category : 'accessing - options' }
MRDensityPlot >> fill: aBoolean [
	"Fill or not the area under each curve (true by default)."

	fill := aBoolean.
	self refresh
]

{ #category : 'initialization' }
MRDensityPlot >> initialize [

	super initialize.
	datasets := #(  ).
	estimates := #(  ).
	curves := #(  ).
	bandwidth := #scott.
	points := 200.
	cut := 3.
	fill := true.
	lineWidth := 1.5.
	lineStyle := #solid.
	isHorizontal := false
]

{ #category : 'accessing - options' }
MRDensityPlot >> isHorizontal [
	"Answer whether my densities are on the x axis (see beHorizontal)."

	^ isHorizontal
]

{ #category : 'axes' }
MRDensityPlot >> labelAt: anIndex [
	"Answer the label of a dataset, nil without one. A single label is the one of the first dataset."

	(self isMany: label) ifTrue: [ ^ label at: anIndex ].
	^ anIndex = 1
		  ifTrue: [ label ]
		  ifFalse: [ nil ]
]

{ #category : 'axes' }
MRDensityPlot >> legendEntries [
	"Answer, for each dataset with a label, its label and a rectangle painted as its area and its curve."

	^ (1 to: curves size) select: [ :index | (self labelAt: index) isNotNil ] thenCollect: [ :index |
		  (self labelAt: index) asString -> (BlElement new
			   extent: 20 @ 10;
			   in: [ :swatch | self paintSwatch: swatch dataset: index ];
			   yourself) ]
]

{ #category : 'accessing - options' }
MRDensityPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the curves in points (1.5 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRDensityPlot >> newAreaAt: anIndex [

	| area curve |
	curve := curves at: anIndex.
	area := self newPolygonThrough: { (curve first x @ 0) } , curve , { (curve last x @ 0) } closed: true dataset: anIndex.
	area background: (self areaColorAt: anIndex).
	^ area
]

{ #category : 'private - computing' }
MRDensityPlot >> newCurveAt: anIndex [

	| curve |
	curve := self newPolygonThrough: (curves at: anIndex) closed: false dataset: anIndex.
	curve border: (self strokeColor: (self colorAt: anIndex) width: lineWidth style: lineStyle).
	^ curve
]

{ #category : 'private - computing' }
MRDensityPlot >> newPatches [
	"Answer the areas, then the curves above them."

	| areas |
	areas := fill
		         ifTrue: [ (1 to: curves size) collect: [ :each | self newAreaAt: each ] ]
		         ifFalse: [ #(  ) ].
	^ areas , ((1 to: curves size) collect: [ :each | self newCurveAt: each ])
]

{ #category : 'private - computing' }
MRDensityPlot >> newPolygonThrough: somePoints closed: aBoolean dataset: anIndex [
	"Answer a polygon through somePoints, given as value @ density, with my handlers."

	| polygon |
	polygon := MRPolygonPatch new
		           plotter: self;
		           dataset: anIndex;
		           closed: aBoolean;
		           dataVertices: (somePoints collect: [ :each | self oriented: each ]);
		           yourself.
	patchHandlers do: [ :each | self addHandler: each to: polygon ].
	^ polygon
]

{ #category : 'private - computing' }
MRDensityPlot >> oriented: aPoint [
	"Answer aPoint, given as value @ density, in data coordinates."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRDensityPlot >> paintSwatch: anElement dataset: anIndex [

	fill ifTrue: [ anElement background: (self areaColorAt: anIndex) ].
	anElement border: (self strokeColor: (self colorAt: anIndex) width: lineWidth style: lineStyle)
]

{ #category : 'accessing - options' }
MRDensityPlot >> points: anInteger [
	"Set at how many points each density is estimated (200 by default)."

	points := anInteger.
	self refresh
]

{ #category : 'initialization' }
MRDensityPlot >> setDatasets: aCollection [

	datasets := (aCollection isEmpty or: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]

{ #category : 'private - style' }
MRDensityPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'axes' }
MRDensityPlot >> stickyValuesOn: anAxis [
	"Answer 0 on the axis of the densities: the areas stand on it."

	^ anAxis = #x = isHorizontal
		  ifTrue: [ #( 0 ) ]
		  ifFalse: [ #(  ) ]
]
