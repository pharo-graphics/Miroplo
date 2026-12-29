"
I am a pair plot: a grid of charts, one per pair of variables, the scatter plot of the variable of the row against the one of the column, and the distribution of each variable on the diagonal, as seaborn's pairplot. I show at once how several measures relate.

## Examples

```
MRPairPlot exampleVariations
```

## Design Rationale

- I am a `MRCompositeChart` built from data, not around a chart: the variables (`variables:`, name -> values) and, as seaborn's hue, groups of rows (`hue:`), each in a color of the palette. Each cell is an ordinary `MRChart` with a `MRScatterPlot` per group, or on the diagonal a `MRHistogramPlot` or a `MRDensityPlot` per group (`diagonalHistograms`, `diagonalDensities`, the default with groups).
- The charts of a column share the x limits of its diagonal chart, those of a row the y limits of its first chart off the diagonal (`MRChart>>shareXOf:`, `shareYOf:`); their margins are fixed so that the plot areas line up, room for tick labels and titles being left only in the left column and the bottom row.
- `corner` leaves out the charts above the diagonal, which repeat those below it turned around.
- In the Studio, I am edited by my own settings only (`editsMainPlot`): editing the plot of one chart would change one cell of the grid. Every setting rebuilds the grid.
- The diagonal charts hide their count axis; seaborn instead shows on the first one the ticks of its row variable.

## Usage

1. `MRPairPlot class>>variables:` creates me; I am shown as a chart (see `MRCompositeChart`).
2. `chartAtRow:column:` answers a cell, an empty element above the diagonal of a corner grid.
"
Class {
	#name : 'MRPairPlot',
	#superclass : 'MRCompositeChart',
	#instVars : [
		'variables',
		'groups',
		'cells',
		'showsDensities',
		'isCorner',
		'markerSize',
		'pointAlpha'
	],
	#category : 'Miroplo-Composite',
	#package : 'Miroplo',
	#tag : 'Composite'
}

{ #category : 'base examples' }
MRPairPlot class >> basePenguins [
	"The four measures of the penguins paired: seaborn's pairplot(penguins)."

	<baseExample>
	^ self instancePenguins
]

{ #category : 'base examples' }
MRPairPlot class >> basePenguinsBySpecies [
	"One color per species, densities on the diagonal: seaborn's pairplot(penguins, hue='species')."

	<baseExample>
	^ self instancePenguins
		  hue: self penguinSpeciesLabels;
		  yourself
]

{ #category : 'base examples' }
MRPairPlot class >> basePenguinsCorner [
	"The lower triangle only, histograms on the diagonal: seaborn's pairplot(penguins, hue='species', diag_kind='hist', corner=True)."

	<baseExample>
	^ self instancePenguins
		  hue: self penguinSpeciesLabels;
		  diagonalHistograms;
		  corner;
		  yourself
]

{ #category : 'base examples' }
MRPairPlot class >> baseQuickStart [
	"Three measures of the penguins, colored by species: variables: takes name -> values associations, hue: one label per row."

	<baseExample>
	^ (MRPairPlot variables: {
		   ('bill_length_mm' -> MRHexbinPlotSeabornExamples penguinBillLengths).
		   ('bill_depth_mm' -> MRHexbinPlotSeabornExamples penguinBillDepths).
		   ('body_mass_g' -> MRHexbinPlotSeabornExamples penguinBodyMasses) })
		  hue: self penguinSpeciesLabels;
		  yourself
]

{ #category : 'studio' }
MRPairPlot class >> editsMainPlot [
	"Answer false: the Studio edits my own settings only, since editing one plot would change one cell of my grid."

	^ false
]

{ #category : 'examples' }
MRPairPlot class >> exampleVariations [
	"Show the pair plots of the penguins: in one color, and per species in a corner grid."

	<example>
	^ self figureOfVariations show: 'Pair plots'
]

{ #category : 'private' }
MRPairPlot class >> figureOfVariations [

	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 1600 @ 800.
	figure chartAtRow: 1 column: 1 put: (self basePenguins title: 'pairplot(penguins)'; yourself).
	figure chartAtRow: 1 column: 2 put: (self basePenguinsCorner title: 'hue: species, diagonalHistograms, corner'; yourself).
	^ figure
]

{ #category : 'instances' }
MRPairPlot class >> instancePenguins [
	"Answer the pair plot of the four measures of the penguins: seaborn's pairplot(penguins)."

	<sampleInstance>
	^ self variables: self penguinVariables
]

{ #category : 'description' }
MRPairPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for pair plots."

	(aBuilder choice: #diagonal)
		option: #histograms send: #diagonalHistograms;
		option: #densities send: #diagonalDensities;
		default: #histograms;
		help: 'Show each variable on the diagonal as a histogram or as a density.'.
	(aBuilder choice: #grid)
		option: #full send: #fullGrid;
		option: #corner send: #corner;
		default: #full;
		help: 'Show all the pairs, or the lower triangle only.'.
	(aBuilder number: #markerSize:)
		default: 3;
		minimum: 1;
		maximum: 10;
		step: 0.5;
		showing: #( 6 );
		help: 'Set the size of the points, in points.'.
	(aBuilder number: #pointAlpha:)
		default: 0.7;
		minimum: 0.1;
		maximum: 1;
		step: 0.1;
		showing: #( 0.3 );
		help: 'Set the opacity of the points.'.
	super parametersOn: aBuilder
]

{ #category : 'private' }
MRPairPlot class >> penguinSpeciesLabels [
	"Answer the species of each of the 342 penguins."

	^ MRRegressionPlotSeabornExamples penguinSpecies flatCollect: [ :each | Array new: each value size withAll: each key ]
]

{ #category : 'private' }
MRPairPlot class >> penguinVariables [

	^ {
		  ('bill_length_mm' -> MRHexbinPlotSeabornExamples penguinBillLengths).
		  ('bill_depth_mm' -> MRHexbinPlotSeabornExamples penguinBillDepths).
		  ('flipper_length_mm' -> MRHexbinPlotSeabornExamples penguinFlipperLengths).
		  ('body_mass_g' -> MRHexbinPlotSeabornExamples penguinBodyMasses) }
]

{ #category : 'instance creation' }
MRPairPlot class >> variables: someAssociations [
	"Answer a pair plot of the variables, given as name -> values, all of the same size."

	^ self new
		  variables: someAssociations;
		  yourself
]

{ #category : 'accessing' }
MRPairPlot >> chartAtRow: aRow column: aColumn [
	"Answer the chart of the row and the column, counted from 1: the variable of the row on its y axis and of the column on its x axis; an empty element above the diagonal in a corner grid."

	^ (cells at: aRow) at: aColumn
]

{ #category : 'options' }
MRPairPlot >> corner [
	"Leave the charts above the diagonal out: they repeat those below it, turned around (seaborn's corner=True)."

	isCorner := true.
	self rebuild
]

{ #category : 'private' }
MRPairPlot >> decorate: aChart at: aRow column: aColumn [
	"Give the charts of the left column the room of the y tick labels and titles, and those of the bottom row the room of the x ones; hide the ticks the neighbours show, and the count axis of the diagonal."

	| size |
	size := variables size.
	aChart margins: (BlInsets
			 top: 6
			 left: (aColumn = 1 ifTrue: [ 60 ] ifFalse: [ 6 ])
			 bottom: (aRow = size ifTrue: [ 45 ] ifFalse: [ 6 ])
			 right: 6).
	(aColumn > 1 or: [ aRow = aColumn ]) ifTrue: [ aChart hideYTicks ].
	aRow < size ifTrue: [ aChart hideXTicks ].
	aRow = size ifTrue: [ aChart xLabel: (variables at: aColumn) key ].
	aColumn = 1 ifTrue: [ aChart yLabel: (variables at: aRow) key ].
	aChart plotArea clipChildren: true
]

{ #category : 'options' }
MRPairPlot >> diagonalDensities [
	"Show a density of each variable on the diagonal, the default with groups."

	showsDensities := true.
	self rebuild
]

{ #category : 'options' }
MRPairPlot >> diagonalHistograms [
	"Show a histogram of each variable on the diagonal, the default without groups."

	showsDensities := false.
	self rebuild
]

{ #category : 'options' }
MRPairPlot >> fullGrid [
	"Show the charts above the diagonal too, the default."

	isCorner := false.
	self rebuild
]

{ #category : 'accessing - data' }
MRPairPlot >> groups [
	"Answer my groups of rows, as label -> indexes; none without hue."

	^ groups
]

{ #category : 'accessing - data' }
MRPairPlot >> hue: someLabels [
	"Split the rows in groups by someLabels, one per row, each group in a color of the palette, in the order of their first row, as seaborn's hue. The diagonal then shows densities."

	| byLabel |
	byLabel := OrderedDictionary new.
	someLabels doWithIndex: [ :each :index | (byLabel at: each ifAbsentPut: [ OrderedCollection new ]) add: index ].
	groups := byLabel associations collect: [ :each | each key -> each value asArray ] as: Array.
	showsDensities := true.
	self rebuild
]

{ #category : 'initialization' }
MRPairPlot >> initialize [

	super initialize.
	variables := #(  ).
	groups := #(  ).
	cells := #(  ).
	showsDensities := false.
	isCorner := false.
	markerSize := 3.
	pointAlpha := 0.7
]

{ #category : 'testing' }
MRPairPlot >> isCorner [

	^ isCorner
]

{ #category : 'accessing' }
MRPairPlot >> mainChart [
	"Answer the first chart below the diagonal, standing for me."

	^ self chartAtRow: 2 column: 1
]

{ #category : 'options' }
MRPairPlot >> markerSize: aNumberOfPoints [
	"Set the size of the points of the scatter plots, in points (3 by default)."

	markerSize := aNumberOfPoints.
	self rebuild
]

{ #category : 'private' }
MRPairPlot >> newCellAt: aRow column: aColumn [

	| chart |
	(isCorner and: [ aColumn > aRow ]) ifTrue: [
		^ BlElement new
			  constraintsDo: [ :c | c horizontal matchParent. c vertical matchParent ];
			  yourself ].
	chart := MRChart new.
	self rowGroups do: [ :group |
		chart addPlotter: ((aRow = aColumn
				  ifTrue: [ self newDiagonalOf: (self valuesOf: aColumn in: group) ]
				  ifFalse: [ self newScatterOf: (self valuesOf: aColumn in: group) and: (self valuesOf: aRow in: group) ])
				 label: group key;
				 yourself) ].
	self decorate: chart at: aRow column: aColumn.
	^ chart
]

{ #category : 'private' }
MRPairPlot >> newDiagonalOf: someValues [

	showsDensities ifTrue: [ ^ MRDensityPlot values: someValues ].
	^ (MRHistogramPlot xValues: someValues)
		  edgeColor: Color white;
		  yourself
]

{ #category : 'private' }
MRPairPlot >> newScatterOf: someXs and: someYs [

	^ (MRScatterPlot xValues: someXs yValues: someYs)
		  markerSize: markerSize;
		  alpha: pointAlpha;
		  yourself
]

{ #category : 'options' }
MRPairPlot >> pointAlpha: aFraction [
	"Set the opacity of the points of the scatter plots (0.7 by default)."

	pointAlpha := aFraction.
	self rebuild
]

{ #category : 'building' }
MRPairPlot >> rebuild [
	"Build my grid of charts again: one per pair of variables, linked by column on x and by row on y."

	| size |
	size := variables size.
	size < 2 ifTrue: [ ^ self ].
	cells := (1 to: size) collect: [ :row | (1 to: size) collect: [ :column | self newCellAt: row column: column ] ].
	charts := (cells flatCollect: [ :each | each ]) select: [ :each | each isKindOf: MRChart ].
	self shareAxes.
	(groups size > 1) ifTrue: [ (self chartAtRow: 1 column: 1) legend ].
	body
		removeChildren;
		layout: (BlGridLayout horizontal columnCount: size; cellSpacing: 0; yourself);
		addChildren: (cells flatCollect: [ :each | each ])
]

{ #category : 'private' }
MRPairPlot >> rowGroups [
	"Answer my groups, or one group of all the rows without hue."

	groups isEmpty ifFalse: [ ^ groups ].
	^ { '' -> (1 to: variables first value size) asArray }
]

{ #category : 'private' }
MRPairPlot >> shareAxes [
	"Give each chart off the diagonal the x limits of the diagonal chart of its column, and the y limits of the first chart off the diagonal of its row."

	1 to: variables size do: [ :row |
		| source |
		source := nil.
		1 to: variables size do: [ :column |
			| chart |
			chart := self chartAtRow: row column: column.
			(row ~= column and: [ chart isKindOf: MRChart ]) ifTrue: [
				chart shareXOf: (self chartAtRow: column column: column).
				source
					ifNil: [ source := chart ]
					ifNotNil: [ chart shareYOf: source ] ] ] ]
]

{ #category : 'testing' }
MRPairPlot >> showsDensities [

	^ showsDensities
]

{ #category : 'private' }
MRPairPlot >> valuesOf: aVariableIndex in: aGroup [

	| values |
	values := (variables at: aVariableIndex) value.
	^ aGroup value collect: [ :each | values at: each ]
]

{ #category : 'accessing - data' }
MRPairPlot >> variables [

	^ variables
]

{ #category : 'accessing - data' }
MRPairPlot >> variables: someAssociations [
	"Set the variables I pair, as name -> values, all of the same size."

	variables := someAssociations asArray.
	self rebuild
]
