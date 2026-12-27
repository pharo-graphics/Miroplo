"
I am a density plot of a `MRChart`: I draw the estimated density of one or several datasets (`MRKernelDensity`) as curves over filled areas. Unlike a histogram, I have no bins to choose, but a bandwidth: `bandwidthByScott` (the default), `bandwidthBySilverman` or `bandwidthFactor:`.

## Examples

```
MRDensityPlot exampleThreeSamples.
MRDensityPlot exampleOptions.
MRDensityPlot exampleInteraction
```

## Design Rationale

- A curve goes beyond its values by three times the width of the kernel (`cut:`), where it is nearly 0. `cut: 0` stops it at the values, as the body of a violin (`MRViolinPlot`).
- The curves are drawn above all the areas. `alpha:` is the one of the areas (0.3 by default), which overlap.
- The bandwidth is an object (`MRBandwidth`), not a Symbol or a number tested when computing.
- `displayedAsOutlines` draws the curves only, as `MRHistogramPlot>>displayedAsOutlines`.
- `stacked` and `stackedAsFractions` are seaborn's kdeplot multiple stack and fill: the densities are estimated over a common range and weighted by the share of each dataset in all the values, as seaborn's common_norm, so that the top curve is the density of all the values; `stackedAsFractions` scales them to sum to 1 at each value. `bottoms` answers the curve under each area.
- A single `label:` is the one of the first dataset; give one per dataset otherwise.

## Usage

1. `MRDensityPlot class>>values:` creates me with my datasets, and `MRChart>>addPlotter:` adds me to a chart, as `MRDensityPlot class>>exampleOptions` does with three curves of different bandwidths (see `MRPlotter`).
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
		'color',
		'lineWidth',
		'lineStyle',
		'estimates',
		'curves',
		'isHorizontal',
		'isStacked',
		'isNormalized',
		'bottoms',
		'isFilled'
	],
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'base examples' }
MRDensityPlot class >> baseThreeSamples [
	"The densities of three samples of different means and deviations."

	<baseExample>
	^ (MRDensityPlot values: MRDensityPlot threeSamples)
		  label: #( 'first' 'second' 'third' );
		  yourself
]

{ #category : 'base examples' }
MRDensityPlot class >> baseTwoGroups [
	"The density of numbers gathered in two groups, around 0 and around 4."

	<baseExample>
	^ MRDensityPlot values: MRDensityPlot twoGroups
]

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
			 title: 'bandwidthFactor:, bandwidthByScott';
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
	^ (self values: self twoGroups)
		  cut: 0;
		  lineStyleDashed;
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceHorizontal [
	"Answer the densities of three samples along the y axis, half transparent (see `MRDensityPlot>>beHorizontal`)."

	<sampleInstance>
	^ (self values: self threeSamples)
		  beHorizontal;
		  alpha: 0.5;
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceNarrowBandwidth [
	"Answer the unfilled density of the two groups with a narrow bandwidth (0.1), which follows the values closely (see `MRDensityPlot>>bandwidthFactor:`)."

	<sampleInstance>
	^ (self twoGroupsCurveLabeled: '0.1')
		  bandwidthFactor: 0.1;
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceOverAHistogram [
	"Answer the density of the two groups as a thick unfilled curve of the first color of set1, to be drawn over a histogram of the same values."

	<sampleInstance>
	^ (self values: self twoGroups)
		  displayedAsOutlines;
		  lineWidth: 3;
		  color: (MRQualitativePalette set1 colorAt: 1);
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceScottBandwidth [
	"Answer the unfilled density of the two groups with the bandwidth of Scott's rule, the default one."

	<sampleInstance>
	^ (self twoGroupsCurveLabeled: 'Scott')
		  bandwidthByScott;
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceThreeSamples [
	"Answer the densities of three samples of different means and deviations, labeled first, second and third."

	<sampleInstance>
	^ (self values: self threeSamples)
		  label: #( 'first' 'second' 'third' );
		  yourself
]

{ #category : 'instances' }
MRDensityPlot class >> instanceTwoGroups [
	"Answer the density plot of numbers in two groups."

	<sampleInstance>
	^ self values: self twoGroups
]

{ #category : 'instances' }
MRDensityPlot class >> instanceWideBandwidth [
	"Answer the unfilled density of the two groups with a wide bandwidth (1), which merges the groups."

	<sampleInstance>
	^ (self twoGroupsCurveLabeled: '1')
		  bandwidthFactor: 1;
		  yourself
]

{ #category : 'private - demo' }
MRDensityPlot class >> normals: anInteger mean: aNumber deviation: anotherNumber seed: aSeed [
	"Answer anInteger normal random numbers, always the same ones for aSeed."

	| random |
	random := Random seed: aSeed.
	^ (1 to: anInteger) collect: [ :each | random nextNormalMean: aNumber deviation: anotherNumber ]
]

{ #category : 'description' }
MRDensityPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #bandwidth)
		option: #scott send: #bandwidthByScott;
		option: #silverman send: #bandwidthBySilverman;
		default: #scott;
		baseExample: self class >> #baseTwoGroups;
		help: 'Give the kernel the width of Scott''s rule or of Silverman''s rule.'.
	(aBuilder number: #bandwidthFactor:)
		default: 0.3;
		minimum: 0.05;
		maximum: 2;
		step: 0.05;
		showing: #( 0.1 1 );
		baseExample: self class >> #baseTwoGroups;
		help: 'Give the kernel the width of the standard deviation times this factor: smaller shows more details.'.
	(aBuilder choice: #multiple)
		option: #layered send: #layered;
		option: #stacked send: #stacked;
		option: #fractions send: #stackedAsFractions;
		default: #layered;
		baseExample: self class >> #baseThreeSamples;
		help: 'Draw each density on its own, stack them weighted by the size of their dataset, or stack them as fractions summing to 1.'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Put the values on the x axis, or on the y axis.'.
	(aBuilder choice: #shape)
		option: #areas send: #displayedAsAreas;
		option: #outlines send: #displayedAsOutlines;
		default: #areas;
		help: 'Fill the area under each curve, or draw the curves only.'.
	(aBuilder number: #cut:)
		default: 3;
		minimum: 0;
		maximum: 5;
		step: 0.5;
		showing: #( 0 3 );
		help: 'Extend each curve beyond its extreme values by this many kernel widths; 0 stops it at the values.'.
	(aBuilder color: #color:)
		showing: { Color black };
		help: 'Draw every curve and area in this color.'.
	(aBuilder number: #lineWidth:)
		default: 1.5;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 1.5 4 );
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
MRDensityPlot class >> twoGroupsCurveLabeled: aString [
	"Answer the unfilled density of the two groups, labeled aString."

	^ (self values: self twoGroups)
		  displayedAsOutlines;
		  label: aString;
		  yourself
]

{ #category : 'instance creation' }
MRDensityPlot class >> values: aCollection [
	"Answer a density plot of aCollection: numbers, or one collection of numbers per dataset."

	^ self new
		  values: aCollection;
		  yourself
]

{ #category : 'private - style' }
MRDensityPlot >> areaColorAt: anIndex [
	"Answer the color of an area, made transparent by my alpha (0.3 by default)."

	^ (self colorAt: anIndex) alpha: (alpha ifNil: [ 0.3 ])
]

{ #category : 'accessing - options' }
MRDensityPlot >> bandwidth [
	"Answer the `MRBandwidth` giving the width of my kernels."

	^ bandwidth
]

{ #category : 'options - bandwidth' }
MRDensityPlot >> bandwidthByScott [
	"Give the kernel the width of Scott's rule, the default: the sample standard deviation times n^(-1/5)."

	bandwidth := MRScottBandwidth new.
	self refresh
]

{ #category : 'options - bandwidth' }
MRDensityPlot >> bandwidthBySilverman [
	"Give the kernel the width of Silverman's rule: the sample standard deviation times (3n/4)^(-1/5)."

	bandwidth := MRSilvermanBandwidth new.
	self refresh
]

{ #category : 'options - bandwidth' }
MRDensityPlot >> bandwidthFactor: aNumber [
	"Give the kernel the width of the sample standard deviation times aNumber: a smaller one shows more details, a larger one a smoother curve."

	bandwidth := MRFactorBandwidth new factor: aNumber.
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

{ #category : 'accessing - results' }
MRDensityPlot >> bottoms [
	"Answer the curve under each area, one density per point of its curve: 0 unless I am stacked."

	^ bottoms
]

{ #category : 'accessing - style' }
MRDensityPlot >> color [

	^ color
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
	"Estimate the density of each dataset; when stacked, over a common range, weighted by the share of each dataset, normalized when asked, and running summed."

	| low high xs total densities running |
	estimates := datasets collect: [ :each | MRKernelDensity of: each bandwidth: bandwidth ].
	isStacked ifFalse: [
		curves := datasets with: estimates collect: [ :values :estimate | self curveOf: values estimate: estimate ].
		bottoms := curves collect: [ :each | Array new: each size withAll: 0 ].
		^ self ].
	low := (datasets with: estimates collect: [ :values :estimate | values min - (cut * estimate bandwidth) ]) min.
	high := (datasets with: estimates collect: [ :values :estimate | values max + (cut * estimate bandwidth) ]) max.
	xs := MRPlotter linspaceFrom: low to: high count: points.
	total := datasets inject: 0 into: [ :sum :each | sum + each size ].
	densities := datasets with: estimates collect: [ :values :estimate |
		             xs collect: [ :each | (estimate densityAt: each) * values size / total ] ].
	isNormalized ifTrue: [ densities := self fractionsOf: densities ].
	running := Array new: xs size withAll: 0.
	bottoms := OrderedCollection new.
	curves := densities collect: [ :each |
		          bottoms add: running.
		          running := running with: each collect: [ :sum :density | sum + density ].
		          xs with: running collect: [ :x :y | x @ y ] ].
	bottoms := bottoms asArray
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
MRDensityPlot >> cut [

	^ cut
]

{ #category : 'accessing - options' }
MRDensityPlot >> cut: aNumber [
	"Set how far each curve goes beyond its smallest and largest values, in widths of the kernel: 3 by default, where it is nearly 0; 0 stops it at the values."

	cut := aNumber.
	self refresh
]

{ #category : 'options' }
MRDensityPlot >> displayedAsAreas [
	"Fill the area under each curve, the default. As MRHistogramPlot>>displayedAsAreas."

	isFilled := true.
	self refresh
]

{ #category : 'options' }
MRDensityPlot >> displayedAsOutlines [
	"Draw the curves only. As MRHistogramPlot>>displayedAsOutlines."

	isFilled := false.
	self refresh
]

{ #category : 'accessing - results' }
MRDensityPlot >> estimates [
	"Answer the `MRKernelDensity` of each dataset."

	^ estimates
]

{ #category : 'private - computing' }
MRDensityPlot >> fractionsOf: someDensities [
	"Answer someDensities divided by their sum at each point; a point where they sum to 0 stays 0."

	| totals |
	totals := (1 to: someDensities first size) collect: [ :index | (someDensities collect: [ :each | each at: index ]) sum ].
	^ someDensities collect: [ :each |
		  each with: totals collect: [ :density :sum |
			  sum isZero
				  ifTrue: [ 0 ]
				  ifFalse: [ density / sum ] ] ]
]

{ #category : 'initialization' }
MRDensityPlot >> initialize [

	super initialize.
	datasets := #(  ).
	estimates := #(  ).
	curves := #(  ).
	bottoms := #(  ).
	bandwidth := MRScottBandwidth new.
	points := 200.
	cut := 3.
	isFilled := true.
	isStacked := false.
	isNormalized := false.
	lineWidth := 1.5.
	lineStyle := #solid.
	isHorizontal := false
]

{ #category : 'testing' }
MRDensityPlot >> isFilled [
	"Answer whether the areas under my curves are filled (see displayedAsAreas)."

	^ isFilled
]

{ #category : 'accessing - options' }
MRDensityPlot >> isHorizontal [
	"Answer whether my densities are on the x axis (see beHorizontal)."

	^ isHorizontal
]

{ #category : 'testing' }
MRDensityPlot >> isNormalized [
	"Answer whether my stacked densities sum to 1 at each value (see stackedAsFractions)."

	^ isNormalized
]

{ #category : 'testing' }
MRDensityPlot >> isStacked [
	"Answer whether my densities are stacked (see stacked)."

	^ isStacked
]

{ #category : 'axes' }
MRDensityPlot >> labelAt: anIndex [
	"Answer the label of a dataset, nil without one. A single label is the one of the first dataset."

	(self isMany: label) ifTrue: [ ^ label at: anIndex ].
	^ anIndex = 1
		  ifTrue: [ label ]
		  ifFalse: [ nil ]
]

{ #category : 'options - multiple' }
MRDensityPlot >> layered [
	"Draw each density on its own, over the others, the default."

	isStacked := false.
	isNormalized := false.
	self refresh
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

{ #category : 'accessing - style' }
MRDensityPlot >> lineStyle [

	^ lineStyle
]

{ #category : 'accessing - style' }
MRDensityPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - options' }
MRDensityPlot >> lineWidth: aNumberOfPoints [
	"Set the width of the curves in points (1.5 by default)."

	lineWidth := aNumberOfPoints.
	self refresh
]

{ #category : 'private - computing' }
MRDensityPlot >> newAreaAt: anIndex [
	"Answer the area between the curve of a dataset and its bottom."

	| area curve |
	curve := curves at: anIndex.
	area := self
		        newPolygonThrough: curve , (curve reversed with: (bottoms at: anIndex) reversed collect: [ :each :bottom | each x @ bottom ])
		        closed: true
		        dataset: anIndex.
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
	areas := isFilled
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

	isFilled ifTrue: [ anElement background: (self areaColorAt: anIndex) ].
	anElement border: (self strokeColor: (self colorAt: anIndex) width: lineWidth style: lineStyle)
]

{ #category : 'accessing - options' }
MRDensityPlot >> points [

	^ points
]

{ #category : 'accessing - options' }
MRDensityPlot >> points: anInteger [
	"Set at how many points each density is estimated (200 by default)."

	points := anInteger.
	self refresh
]

{ #category : 'private - style' }
MRDensityPlot >> setLineStyle: aSymbol [

	lineStyle := aSymbol.
	self refresh
]

{ #category : 'options - multiple' }
MRDensityPlot >> stacked [
	"Stack the densities over a common range, each weighted by its share of all the values: the top curve is the density of all the values together. As seaborn's kdeplot with multiple stack."

	isStacked := true.
	isNormalized := false.
	self refresh
]

{ #category : 'options - multiple' }
MRDensityPlot >> stackedAsFractions [
	"Stack the weighted densities and scale them so that they sum to 1 at each value: each shows the fraction of the values of its dataset around it. As seaborn's kdeplot with multiple fill."

	isStacked := true.
	isNormalized := true.
	self refresh
]

{ #category : 'axes' }
MRDensityPlot >> stickyValuesOn: anAxis [
	"Answer 0 on the axis of the densities: the areas stand on it."

	^ anAxis = #x = isHorizontal
		  ifTrue: [ #( 0 ) ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing - data' }
MRDensityPlot >> values [
	"Answer my datasets, one array of numbers each."

	^ datasets
]

{ #category : 'accessing - data' }
MRDensityPlot >> values: aCollection [
	"Set the numbers whose density I show: numbers, or one collection of numbers per dataset."

	datasets := (aCollection isEmpty or: [ aCollection first isNumber ])
		            ifTrue: [ { aCollection asArray } ]
		            ifFalse: [ aCollection collect: [ :each | each asArray ] as: Array ].
	self refresh
]
