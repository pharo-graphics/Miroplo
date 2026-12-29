"
I am a hexbin of a `MRChart`: I cover the points with a grid of hexagons (`MRHexagonGrid`) and color each `MRHexagonPatch` by the number of points it holds. It shows the density of points too many to be seen apart in a scatter plot. Given a third number per point (`cValues:`), a hexagon shows these numbers reduced to one, their average by default.

## Examples

```
MRHexbinPlot examplePlotType.
MRHexbinPlot exampleHexbinDemo.
MRHexbinPlot exampleOptions.
MRHexbinPlot exampleInteraction.
MRHexbinPlotSeabornExamples examplePenguinBills
```

## Design Rationale

- A 2D histogram is not a plot of its own: `squareBins` bins the points in rectangles of an `MRSquareGrid` instead of the hexagons of an `MRHexagonGrid` (`hexagonalBins`, the default); both grids answer the same messages, so counting, `minCount:`, reductions, color scales and color bars are the same. Several plots of one chart, one per group, share their bins with `region:` and are told apart in the legend by the color of their densest bins (see `MRHexbinPlotSeabornExamples class>>baseSeabornPenguinHistogramBySpecies`).
- `gridSize:`, `gridColumns:rows:`, `region:`, `minCount:`, `reduction:`, `logXScale` / `linearXScale` and `logYScale` / `linearYScale` change the hexagons; `linearScale` / `logScale`, `binCount:`, `binEdges:`, `continuousColors`, `colorMap:`, `vMin:`, `vMax:`, `edgeColor:`, `lineWidth:` and `alpha:` only their colors and edges, and do not count the points again.
- My settings are Booleans, numbers and collections, never Symbols: the scales of x and y are `isXLogarithmic` and `isYLogarithmic`, the color scale is a Boolean of my `MRColorScale`, and the steps are `binCount` or `binEdges`.
- The hexagons without points are shown, with the first color of the color map. `minCount: 1` hides them. They are always hidden with `cValues:`, having no number to show, and transparent with `logScale`, 0 having no logarithm.
- `binCount:` or `binEdges:` colors by steps: the amounts between the same two edges have the same color.
- The limits of the chart follow my region, without margins; the hexagons on its sides are cut by the plot area.
- On a log scale the hexagons are regular in the logarithms of the data.

## Usage

1. `MRHexbinPlot class>>xValues:yValues:` or `MRHexbinPlot class>>points:` creates me with my points, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells my counts with a `MRColorBar`.
3. My patches answer their `center`, `count` and `amount`, which interaction handlers given to `whenPatch:do:` use. `counts` and `amounts` hold the ones of the whole grid.

## Implementation Notes

- My amounts are set to nil when they must be computed again (`rebin`).
- Not supported yet: the marginal densities along the axes (seaborn's joint plots), and color scales other than linear and logarithmic.

## Invariants and Assumptions

- x, y and cValues have the same size, and a log scale needs positive numbers: an error is raised otherwise.
- The points out of `region:` are ignored.
"
Class {
	#name : 'MRHexbinPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'x',
		'y',
		'region',
		'minCount',
		'reduction',
		'colorScale',
		'grid',
		'counts',
		'amounts',
		'isXLogarithmic',
		'isYLogarithmic',
		'binCount',
		'binEdges',
		'cValues',
		'edgeColor',
		'lineWidth',
		'gridColumns',
		'gridRows',
		'hasSquareBins'
	],
	#category : 'Miroplo-Hexbin',
	#package : 'Miroplo',
	#tag : 'Hexbin'
}

{ #category : 'examples' }
MRHexbinPlot class >> baseAverageOfSine [
	"Hexagons colored by the average of sin(x) over their points."

	<baseExample>
	^ self instanceAverageOfSine
]

{ #category : 'examples' }
MRHexbinPlot class >> baseCorrelatedPoints [
	"Five hundred points around a line, 15 hexagons across."

	<baseExample>
	^ self instanceCorrelatedPoints
]

{ #category : 'examples' }
MRHexbinPlot class >> baseFiveThousandPoints [
	"Five thousand points around a line, 20 hexagons across."

	<baseExample>
	^ self instanceFiveThousandPoints
]

{ #category : 'composites' }
MRHexbinPlot class >> canBeDisplayedIn: aCompositeClass [
	"Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y)."

	^ aCompositeClass showsPairsOfValues
]

{ #category : 'private - demo' }
MRHexbinPlot class >> correlatedPoints: anInteger slope: aSlope deviation: aNumber [
	"Answer anInteger random points around a line through the origin: x is normal, and y is off the line by a normal amount."

	| random |
	random := Random seed: 19680801.
	^ (1 to: anInteger) collect: [ :each |
		  | x |
		  x := random nextNormalMean: 0 deviation: 1.
		  x @ (aSlope * x + (random nextNormalMean: 0 deviation: aNumber)) ]
]

{ #category : 'private - demo' }
MRHexbinPlot class >> demoPoints [
	"Answer the 100000 points of the gallery hexbin demo, around a line of slope 3 shifted up by 2."

	^ (self correlatedPoints: 100000 slope: 3 deviation: 4) collect: [ :each | each + (0 @ 2) ]
]

{ #category : 'examples' }
MRHexbinPlot class >> exampleHexbinDemo [
	"Reproduce the gallery 'Hexagonal binned plot': 100000 points, on a linear and on a logarithmic color scale."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 900 @ 400.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceLinearColors;
			 title: 'Hexagon binning';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceLogColors;
			 title: 'With a log color scale';
			 yourself).
	^ figure show: 'hexbin_demo'
]

{ #category : 'examples' }
MRHexbinPlot class >> exampleInteraction [
	"Interaction handlers on the hexagons: hover a hexagon to outline it, click it to see its center and number of points in the title."

	<example>
	| figure chart hexbin |
	figure := MRFigure new.
	chart := MRChart new.
	chart title: 'Click a hexagon'.
	hexbin := chart addPlotter: self instanceClickable.
	hexbin
		whenPatch: BlMouseEnterEvent
		do: [ :event :hexagon | hexagon border: (BlBorder paint: (MRQualitativePalette set1 colorAt: 1) width: 2) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :hexagon | hexagon border: (BlBorder paint: hexagon background paint width: 1) ];
		whenPatch: BlClickEvent do: [ :event :hexagon |
			chart title: ('{1} points around ({2}, {3})' format: {
				 hexagon count.
				 (hexagon center x printShowingDecimalPlaces: 2).
				 (hexagon center y printShowingDecimalPlaces: 2) }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Hexbin interaction'
]

{ #category : 'examples' }
MRHexbinPlot class >> exampleOptions [
	"Show hexbins with few points hidden, colors in steps, the average of a third variable, and a log axis."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 900 @ 800.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceMinCount;
			 title: 'minCount: 5';
			 yourself);
		chartAtRow: 1 column: 2 put: (MRChart new
			 addPlotter: self instanceFourBins;
			 title: 'bins: 4';
			 yourself);
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceAverageOfSine;
			 title: 'c: sin(x)';
			 yourself);
		chartAtRow: 2 column: 2 put: (MRChart new
			 addPlotter: self instanceLogXAxis;
			 title: 'xScale: #log';
			 yourself).
	^ figure show: 'Hexbin options'
]

{ #category : 'examples' }
MRHexbinPlot class >> examplePlotType [
	"Reproduce the plot type hexbin(x, y, C): five thousand points in a chart of fixed limits."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart
		addPlotter: self instanceFiveThousandPoints;
		xLimits: #( -2 2 );
		yLimits: #( -3 3 ).
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'hexbin(x, y, C)'
]

{ #category : 'private - demo' }
MRHexbinPlot class >> infernoOf: aCollectionOfPoints [
	"Answer a hexbin of aCollectionOfPoints of 50 hexagons across, colored by the inferno map."

	^ (self points: aCollectionOfPoints)
		  gridSize: 50;
		  colorMap: MRInterpolatedPalette inferno;
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceAverageOfSine [
	"Answer a hexbin colored by the average of sin(x) over the points of each hexagon (see `MRHexbinPlot>>cValues:`)."

	<sampleInstance>
	| points |
	points := self optionPoints.
	^ (self points: points)
		  gridSize: 25;
		  cValues: (points collect: [ :each | each x sin ]);
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceClickable [
	"Answer a hexbin of two thousand points, 20 hexagons across, hiding the empty ones."

	<sampleInstance>
	^ (self points: (self correlatedPoints: 2000 slope: 1.2 deviation: 0.5))
		  gridSize: 20;
		  minCount: 1;
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceCorrelatedPoints [
	"Answer a hexbin of five hundred points around a line."

	<sampleInstance>
	^ (self points: (self correlatedPoints: 500 slope: 1.2 deviation: 0.5))
		  gridSize: 15;
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceFiveThousandPoints [
	"Plot types: hexbin(x, y, C), five thousand points around a line, 20 hexagons across."

	<sampleInstance>
	^ (self points: self optionPoints)
		  gridSize: 20;
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceFourBins [
	"Answer a hexbin whose colors go in four steps, with dark outlines (see `MRHexbinPlot>>binCount:`)."

	<sampleInstance>
	^ (self points: self optionPoints)
		  gridSize: 25;
		  binCount: 4;
		  edgeColor: ((MRSequentialPalette greys: 9) colorAt: 1);
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceLinearColors [
	"Gallery: Hexagonal binned plot (hexbin_demo), first chart: 100000 points in hexagons colored on a linear scale."

	<sampleInstance>
	^ self infernoOf: self demoPoints
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceLogColors [
	"Gallery: Hexagonal binned plot (hexbin_demo), second chart: the same points colored on a logarithmic scale (logScale, see `MRHexbinPlot>>binCount:`)."

	<sampleInstance>
	^ (self infernoOf: self demoPoints)
		  logScale;
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceLogXAxis [
	"Answer a hexbin whose hexagons are regular on a log x axis (see `MRHexbinPlot>>logXScale`)."

	<sampleInstance>
	^ (self points: (self optionPoints collect: [ :each | (10 raisedTo: each x) @ each y ]))
		  gridSize: 25;
		  logXScale;
		  yourself
]

{ #category : 'instances' }
MRHexbinPlot class >> instanceMinCount [
	"Answer a hexbin hiding the hexagons of fewer than five points (see `MRHexbinPlot>>minCount:`)."

	<sampleInstance>
	^ (self points: self optionPoints)
		  gridSize: 25;
		  minCount: 5;
		  yourself
]

{ #category : 'private - demo' }
MRHexbinPlot class >> optionPoints [
	"Answer the 5000 points of the hexbin option demos, around a line of slope 1.2."

	^ self correlatedPoints: 5000 slope: 1.2 deviation: 1 / 3
]

{ #category : 'description' }
MRHexbinPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for hexbins and 2D histograms."

	(aBuilder choice: #bins)
		option: #hexagonal send: #hexagonalBins;
		option: #square send: #squareBins;
		default: #hexagonal;
		help: 'Count the points in hexagons, or in rectangles as a 2D histogram.'.
	(aBuilder number: #gridSize:)
		default: 100;
		minimum: 2;
		maximum: 100;
		step: 1;
		showing: #( 8 30 );
		help: 'Set the number of bins in a row.'.
	(aBuilder number: #minCount:)
		default: 0;
		minimum: 0;
		maximum: 20;
		step: 1;
		showing: #( 1 5 );
		help: 'Show only the bins of at least this many points.'.
	(aBuilder choice: #scale)
		option: #linear send: #linearScale;
		option: #log send: #logScale;
		default: #linear;
		help: 'Map the amounts to colors along a linear scale, or by their orders of magnitude.'.
	(aBuilder number: #binCount:)
		default: 4;
		minimum: 2;
		maximum: 12;
		step: 1;
		showing: #( 4 );
		help: 'Color the amounts in this many steps of equal width.'.
	(aBuilder color: #edgeColor:)
		showing: { Color white };
		help: 'Draw the edges of the bins in this color (by default the color of each bin, so that no seam shows).'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 3 );
		help: 'Set the width of the edges of the bins, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRHexbinPlot class >> points: aCollectionOfPoints [
	"Answer a hexagonal binning of aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }."

	^ self new
		  setXValues: (aCollectionOfPoints collect: [ :each | each x ]) yValues: (aCollectionOfPoints collect: [ :each | each y ]);
		  yourself
]

{ #category : 'instance creation' }
MRHexbinPlot class >> xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [
	"Answer a hexagonal binning of the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size."

	aCollectionOfNumbers size = anotherCollectionOfNumbers size ifFalse: [ ^ self error: 'x and y must be the same size' ].
	^ self new
		  setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing - results' }
MRHexbinPlot >> amounts [
	"Answer the number shown by each hexagon of my grid, nil for the hidden ones."

	^ amounts
]

{ #category : 'private - computing' }
MRHexbinPlot >> bin [
	"Compute my grid, the points of each hexagon and what it shows."

	| indexes |
	grid := self newGrid.
	counts := Array new: grid size withAll: 0.
	indexes := x with: y collect: [ :eachX :eachY | grid indexOf: (self scaled: eachX @ eachY) ].
	indexes do: [ :each | each isZero ifFalse: [ counts at: each put: (counts at: each) + 1 ] ].
	amounts := cValues
		           ifNil: [ counts collect: [ :each | each >= (minCount ifNil: [ 0 ]) ifTrue: [ each ] ] ]
		           ifNotNil: [ self reducedValuesAt: indexes ]
]

{ #category : 'accessing' }
MRHexbinPlot >> binCount [

	^ binCount
]

{ #category : 'options' }
MRHexbinPlot >> binCount: anInteger [
	"Color the amounts in anInteger steps of equal width between the smallest and the largest one: the amounts of a step have the same color."

	binCount := anInteger.
	binEdges := nil.
	self refresh
]

{ #category : 'accessing' }
MRHexbinPlot >> binEdges [

	^ binEdges
]

{ #category : 'options' }
MRHexbinPlot >> binEdges: aCollectionOfNumbers [
	"Color the amounts in the steps between aCollectionOfNumbers: the amounts between the same two edges have the same color."

	binEdges := aCollectionOfNumbers asArray.
	binCount := nil.
	self refresh
]

{ #category : 'private - computing' }
MRHexbinPlot >> binEdgesOf: aCollectionOfNumbers [
	"Answer the numbers where the color changes, nil when it changes with each number."

	| low high |
	binEdges ifNotNil: [ ^ binEdges ].
	(binCount isNil or: [ aCollectionOfNumbers isEmpty ]) ifTrue: [ ^ nil ].
	low := aCollectionOfNumbers min.
	high := aCollectionOfNumbers max.
	^ (0 to: binCount - 2) collect: [ :each | low + (high - low * (each / (binCount - 1))) ]
]

{ #category : 'accessing' }
MRHexbinPlot >> cValues [

	^ cValues
]

{ #category : 'accessing' }
MRHexbinPlot >> cValues: aCollectionOfNumbers [
	"Set a number per point: each hexagon shows its numbers reduced to one (see reduction:) instead of its number of points."

	aCollectionOfNumbers size = x size ifFalse: [ ^ self error: 'cValues must be the same size as x and y' ].
	cValues := aCollectionOfNumbers.
	self rebin
]

{ #category : 'private - computing' }
MRHexbinPlot >> checkPositive: aCollectionOfNumbers [

	(aCollectionOfNumbers anySatisfy: [ :each | each <= 0 ]) ifTrue: [ self error: 'A log scale needs positive numbers' ]
]

{ #category : 'axes' }
MRHexbinPlot >> colorCount [
	"My colors come from my color map."

	^ 0
]

{ #category : 'accessing - options' }
MRHexbinPlot >> colorMap: aPaletteOrBlock [
	"Set what maps the amounts to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color."

	colorScale colorMap: aPaletteOrBlock.
	self refresh
]

{ #category : 'axes' }
MRHexbinPlot >> colorScale [
	"Answer what maps my amounts, or their steps, to colors."

	^ colorScale
]

{ #category : 'private - computing' }
MRHexbinPlot >> compute [
	"Bin the points again when the data or the grid changed, and fit my colors to the amounts."

	amounts ifNil: [ self bin ].
	colorScale fitTo: (self levelsOf: (amounts select: [ :each | each isNotNil ]))
]

{ #category : 'options' }
MRHexbinPlot >> continuousColors [
	"Color each amount along the color map, without steps, the default."

	binCount := nil.
	binEdges := nil.
	self refresh
]

{ #category : 'options' }
MRHexbinPlot >> countPoints [
	"Show the number of points of each hexagon, the default."

	cValues := nil.
	self rebin
]

{ #category : 'accessing - results' }
MRHexbinPlot >> counts [
	"Answer the number of points in each hexagon of my grid."

	^ counts
]

{ #category : 'private - computing' }
MRHexbinPlot >> dataPointFor: aPoint [
	"Answer the data coordinates of aPoint of my grid."

	^ (self unscale: aPoint x logarithmic: isXLogarithmic) @ (self unscale: aPoint y logarithmic: isYLogarithmic)
]

{ #category : 'private - computing' }
MRHexbinPlot >> dataRegion [
	"Answer the rectangle of my points, as scaled. Equal values get a region around them."

	| xEnds yEnds |
	x ifEmpty: [ ^ 0 @ 0 corner: 1 @ 1 ].
	xEnds := self widened: (self scale: x min logarithmic: isXLogarithmic) to: (self scale: x max logarithmic: isXLogarithmic).
	yEnds := self widened: (self scale: y min logarithmic: isYLogarithmic) to: (self scale: y max logarithmic: isYLogarithmic).
	^ xEnds first @ yEnds first corner: xEnds last @ yEnds last
]

{ #category : 'accessing' }
MRHexbinPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing' }
MRHexbinPlot >> edgeColor: aColor [
	"Outline the hexagons in aColor; `Color transparent` leaves gaps of lineWidth between them."

	edgeColor := aColor.
	self refresh
]

{ #category : 'accessing - results' }
MRHexbinPlot >> grid [
	"Answer my grid, in the logarithms of the data on a log scale."

	^ grid
]

{ #category : 'accessing' }
MRHexbinPlot >> gridColumns [

	^ gridColumns
]

{ #category : 'accessing' }
MRHexbinPlot >> gridColumns: aColumnCount rows: aRowCount [
	"Set the number of hexagons in a row and in a column."

	gridColumns := aColumnCount.
	gridRows := aRowCount.
	self rebin
]

{ #category : 'accessing' }
MRHexbinPlot >> gridRows [
	"Answer the number of rows of hexagons, nil when they follow from the columns."

	^ gridRows
]

{ #category : 'accessing' }
MRHexbinPlot >> gridSize: anInteger [
	"Set the number of hexagons in a row, their rows making them regular in a square region (100 by default)."

	gridColumns := anInteger.
	gridRows := nil.
	self rebin
]

{ #category : 'testing' }
MRHexbinPlot >> hasSquareBins [
	"Answer whether my bins are rectangles (a 2D histogram) rather than hexagons."

	^ hasSquareBins
]

{ #category : 'configuring' }
MRHexbinPlot >> hexagonalBins [
	"Bin the points in hexagons, the default."

	hasSquareBins := false.
	self rebin
]

{ #category : 'initialization' }
MRHexbinPlot >> initialize [

	super initialize.
	x := #(  ).
	y := #(  ).
	gridColumns := 100.
	isXLogarithmic := false.
	isYLogarithmic := false.
	reduction := [ :values | values average ].
	colorScale := MRColorScale new.
	lineWidth := 1.
	hasSquareBins := false
]

{ #category : 'accessing' }
MRHexbinPlot >> isLogarithmic [
	"Answer whether my amounts are mapped to colors by their orders of magnitude."

	^ colorScale isLogarithmic
]

{ #category : 'accessing' }
MRHexbinPlot >> isXLogarithmic [

	^ isXLogarithmic
]

{ #category : 'accessing' }
MRHexbinPlot >> isYLogarithmic [

	^ isYLogarithmic
]

{ #category : 'axes' }
MRHexbinPlot >> legendEntries [
	"Answer, when I have a label, my label with a square in the color of my densest bins, so that several plots of one chart, one per group, are told apart."

	| swatch |
	label ifNil: [ ^ #(  ) ].
	swatch := BlElement new
		          extent: 10 @ 10;
		          background: (colorScale colorAt: 1);
		          yourself.
	^ { (label asString -> swatch) }
]

{ #category : 'private - computing' }
MRHexbinPlot >> levelOf: aNumber among: aCollectionOfEdges [
	"Answer the step of aNumber: how many of aCollectionOfEdges are below it."

	^ aCollectionOfEdges count: [ :each | each < aNumber ]
]

{ #category : 'private - computing' }
MRHexbinPlot >> levelsOf: aCollectionOfNumbers [
	"Answer what the colors of aCollectionOfNumbers, all the amounts shown, are taken from: the numbers themselves, or their steps."

	^ (self binEdgesOf: aCollectionOfNumbers)
		  ifNil: [ aCollectionOfNumbers ]
		  ifNotNil: [ :edges | aCollectionOfNumbers collect: [ :each | self levelOf: each among: edges ] ]
]

{ #category : 'accessing' }
MRHexbinPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRHexbinPlot >> lineWidth: aNumber [
	"Set the width of the edges in points (1 by default)."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'options' }
MRHexbinPlot >> linearScale [
	"Map the amounts to colors along a linear scale, the default."

	colorScale beLinear.
	self refresh
]

{ #category : 'options' }
MRHexbinPlot >> linearXScale [
	"Lay my hexagons on a linear scale of x, the default."

	isXLogarithmic := false.
	self rebin
]

{ #category : 'options' }
MRHexbinPlot >> linearYScale [
	"Lay my hexagons on a linear scale of y, the default."

	isYLogarithmic := false.
	self rebin
]

{ #category : 'axes' }
MRHexbinPlot >> logAxes [
	"Answer the axes my chart shows on a log scale: those of my logarithmic coordinates."

	^ (isXLogarithmic
		   ifTrue: [ #( #x ) ]
		   ifFalse: [ #(  ) ]) , (isYLogarithmic
		   ifTrue: [ #( #y ) ]
		   ifFalse: [ #(  ) ])
]

{ #category : 'options' }
MRHexbinPlot >> logScale [
	"Map the amounts to colors by their orders of magnitude; the hexagons of amounts that are not positive, such as the empty ones, are transparent."

	colorScale beLogarithmic.
	self refresh
]

{ #category : 'options' }
MRHexbinPlot >> logXScale [
	"Lay my hexagons, and my chart, on a log scale of x: they are regular in the logarithms of x. x must be positive."

	self checkPositive: x.
	isXLogarithmic := true.
	self rebin
]

{ #category : 'options' }
MRHexbinPlot >> logYScale [
	"Lay my hexagons, and my chart, on a log scale of y: they are regular in the logarithms of y. y must be positive."

	self checkPositive: y.
	isYLogarithmic := true.
	self rebin
]

{ #category : 'accessing' }
MRHexbinPlot >> minCount [

	^ minCount
]

{ #category : 'accessing - options' }
MRHexbinPlot >> minCount: anInteger [
	"Show only the hexagons of at least anInteger points."

	minCount := anInteger.
	self rebin
]

{ #category : 'private - computing' }
MRHexbinPlot >> newGrid [

	| gridRegion |
	gridRegion := region ifNil: [ self dataRegion ] ifNotNil: [ (self scaled: region origin) corner: (self scaled: region corner) ].
	hasSquareBins ifTrue: [ ^ MRSquareGrid region: gridRegion columns: gridColumns rows: (gridRows ifNil: [ gridColumns ]) ].
	^ MRHexagonGrid region: gridRegion columns: gridColumns rows: (gridRows ifNil: [ (gridColumns / 3 sqrt) truncated max: 1 ])
]

{ #category : 'private - computing' }
MRHexbinPlot >> newHexagonAt: anIndex level: aNumber [
	"Answer the patch of the hexagon at anIndex, whose color is the one of aNumber."

	| patch |
	patch := MRHexagonPatch new
		         plotter: self;
		         center: (self dataPointFor: (grid centerAt: anIndex));
		         count: (counts at: anIndex);
		         amount: (amounts at: anIndex);
		         dataVertices: ((grid cornersAt: anIndex) collect: [ :each | self dataPointFor: each ]);
		         yourself.
	self paint: patch with: (colorScale colorFor: aNumber).
	patchHandlers do: [ :each | self addHandler: each to: patch ].
	^ patch
]

{ #category : 'private - computing' }
MRHexbinPlot >> newPatches [

	| shown levels |
	shown := (1 to: grid size) select: [ :each | (amounts at: each) isNotNil ].
	levels := self levelsOf: (shown collect: [ :each | amounts at: each ]).
	^ shown with: levels collect: [ :index :level | self newHexagonAt: index level: level ]
]

{ #category : 'options' }
MRHexbinPlot >> noEdges [
	"Outline each hexagon in its own color, so that no edge shows, the default."

	edgeColor := nil.
	self refresh
]

{ #category : 'options' }
MRHexbinPlot >> noMinCount [
	"Show every hexagon of the grid, the empty ones too unless cValues: was given, the default."

	minCount := nil.
	self rebin
]

{ #category : 'private - computing' }
MRHexbinPlot >> paint: aPatch with: aColor [

	aPatch
		background: (self colorOf: aColor);
		border: (BlBorder paint: (self colorOf: (edgeColor ifNil: [ aColor ])) width: lineWidth * self class pixelsPerPoint)
]

{ #category : 'composites' }
MRHexbinPlot >> pairsOfValues [
	"Answer my x values and my y values, for the marginal plots of a composite chart."

	^ { x. y }
]

{ #category : 'private - computing' }
MRHexbinPlot >> rebin [

	amounts := nil.
	self refresh
]

{ #category : 'private - computing' }
MRHexbinPlot >> reducedValuesAt: aCollectionOfIndexes [
	"Answer the numbers of cValues: of each hexagon reduced to one, nil for the hexagons with too few points. aCollectionOfIndexes holds the hexagon of each point."

	| groups least |
	groups := (1 to: grid size) collect: [ :each | OrderedCollection new ].
	aCollectionOfIndexes with: cValues do: [ :index :value | index isZero ifFalse: [ (groups at: index) add: value ] ].
	least := (minCount ifNil: [ 1 ]) max: 1.
	^ groups collect: [ :each | each size >= least ifTrue: [ reduction value: each ] ]
]

{ #category : 'accessing' }
MRHexbinPlot >> reduction [

	^ reduction
]

{ #category : 'accessing - options' }
MRHexbinPlot >> reduction: aBlock [
	"Set the block answering the amount of a hexagon from the numbers of c: of its points (their average by default)."

	reduction := aBlock.
	self rebin
]

{ #category : 'accessing' }
MRHexbinPlot >> region [

	^ region
]

{ #category : 'accessing - options' }
MRHexbinPlot >> region: aRectangleOrNil [
	"Set the region covered by the hexagons, in data coordinates; the points out of it are ignored. Nil takes the one of the data."

	region := aRectangleOrNil.
	self rebin
]

{ #category : 'axes' }
MRHexbinPlot >> requiredValuesOn: anAxis [
	"Answer the ends of the region of my grid, the centers of its corner hexagons or the outer sides of its corner rectangles."

	| first last |
	first := self dataPointFor: grid region origin.
	last := self dataPointFor: grid region corner.
	^ anAxis = #x
		  ifTrue: [
			  {
				  first x.
				  last x } ]
		  ifFalse: [
			  {
				  first y.
				  last y } ]
]

{ #category : 'private - computing' }
MRHexbinPlot >> scale: aNumber logarithmic: aBoolean [

	^ aBoolean
		  ifTrue: [ aNumber log: 10 ]
		  ifFalse: [ aNumber ]
]

{ #category : 'private - computing' }
MRHexbinPlot >> scaled: aPoint [

	^ (self scale: aPoint x logarithmic: isXLogarithmic) @ (self scale: aPoint y logarithmic: isYLogarithmic)
]

{ #category : 'initialization' }
MRHexbinPlot >> setXValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers [

	x := aCollectionOfNumbers asArray.
	y := anotherCollectionOfNumbers asArray.
	self rebin
]

{ #category : 'axes' }
MRHexbinPlot >> showsNumbersByColors [
	"Answer true: my colors tell numbers, which a color bar can show."

	^ true
]

{ #category : 'configuring' }
MRHexbinPlot >> squareBins [
	"Bin the points in rectangles, gridSize: across and as many up (unless gridColumns:rows: says otherwise), making me a 2D histogram (seaborn's histplot with x and y)."

	hasSquareBins := true.
	self rebin
]

{ #category : 'axes' }
MRHexbinPlot >> stickyValuesOn: anAxis [
	"Answer the ends of my region: autoscaling adds no margin beyond them."

	^ self requiredValuesOn: anAxis
]

{ #category : 'private - computing' }
MRHexbinPlot >> unscale: aNumber logarithmic: aBoolean [

	^ aBoolean
		  ifTrue: [ 10 raisedTo: aNumber ]
		  ifFalse: [ aNumber ]
]

{ #category : 'accessing - options' }
MRHexbinPlot >> vMax: aNumberOrNil [
	"Set the amount mapped to the end of the color map (the largest one by default)."

	colorScale vMax: aNumberOrNil.
	self refresh
]

{ #category : 'accessing - options' }
MRHexbinPlot >> vMin: aNumberOrNil [
	"Set the amount mapped to the start of the color map (the smallest one by default)."

	colorScale vMin: aNumberOrNil.
	self refresh
]

{ #category : 'private - computing' }
MRHexbinPlot >> widened: aLow to: aHigh [
	"Answer aLow and aHigh, moved apart by a tenth when they are equal."

	aHigh - aLow > (1.0e-15 * (aLow abs max: aHigh abs)) ifTrue: [
		^ {
			  aLow.
			  aHigh } ].
	aLow isZero ifTrue: [ ^ #( -0.1 0.1 ) ].
	^ {
		  (aLow - (aLow abs * 0.1)).
		  (aHigh + (aHigh abs * 0.1)) }
]

{ #category : 'accessing' }
MRHexbinPlot >> xValues [

	^ x
]

{ #category : 'accessing' }
MRHexbinPlot >> yValues [

	^ y
]
