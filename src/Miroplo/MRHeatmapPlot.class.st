"
I am a heatmap of a `MRChart`: I show the numbers of a matrix by the colors of cells (`MRHeatmapCell`). `rowNames:` and `columnNames:` name the rows and columns, and `showAmounts` / `hideAmounts` write the numbers in the cells or not. `linearScale` / `logScale` choose how numbers become colors, `center:` puts a number in the middle of a diverging color map, and `squareCells` makes the cells square.

## Examples

```
MRHeatmapPlot exampleAnnotated.
MRHeatmapPlot exampleOptions.
MRHeatmapPlot exampleInteraction.
MRHeatmapPlotSeabornExamples exampleFlightsSquare
```

## Design Rationale

- A clustered heatmap is not a plot of its own: `clusterRows` and `clusterColumns` order the rows and columns by their hierarchical clustering (`MRHierarchicalClustering`, average linkage, Euclidean distance, as seaborn), `keepRowOrder` and `keepColumnOrder` come back to the order given; the matrix keeps the order given (`matrix`, `rowOrder`, `columnOrder`). `MRClusterMap` adds the dendrograms.
- The cell of a row and a column is centered on its numbers, counted from 1: other plotters can be added over it with these coordinates.
- My first row is at the top, as a matrix is written: I ask my chart to turn its y axis around (`MRPlotter>>invertedAxes`).
- Without names, only some rows and columns are numbered, about ten, so that the numbers of a large matrix do not overlap.
- A nil in the matrix is a missing number: it has no cell.
- My settings are Booleans and numbers, never Symbols: the scale is a Boolean of my `MRColorScale`, set by `linearScale` and `logScale`.
- Square cells are an `aspectRatio` (columns / rows) that my chart gives its plot area (`MRChart>>computePlotBoundsIn:`); its color bars then follow the plot area.
- The edge of a cell has its color, unless `edgeColor:` is given, so that no seam shows between two cells. With an `alpha:`, the edges of neighbors overlap and show.

## Usage

1. `MRHeatmapPlot class>>matrix:` creates me with the rows of my matrix, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells my numbers with a `MRColorBar`.
3. My patches answer their `row`, `column` and `amount`, which interaction handlers given to `whenPatch:do:` use, with `rowNameAt:` and `columnNameAt:`.

## Implementation Notes

- Not supported yet: rotated names (long column names overlap).

## Invariants and Assumptions

- The matrix has at least one cell, its rows have the same size, and there are as many names as rows or columns: an error is raised otherwise.
"
Class {
	#name : 'MRHeatmapPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'rows',
		'rowNames',
		'columnNames',
		'amountFormatter',
		'colorScale',
		'hasSquareCells',
		'edgeColor',
		'lineWidth',
		'showsAmounts',
		'rowOrder',
		'columnOrder',
		'clustersRows',
		'clustersColumns',
		'rowClustering',
		'columnClustering'
	],
	#category : 'Miroplo-Heatmap',
	#package : 'Miroplo',
	#tag : 'Heatmap'
}

{ #category : 'examples' }
MRHeatmapPlot class >> baseCorrelations [
	"A correlation matrix colored from red to blue between -1 and 1, with its numbers."

	<baseExample>
	^ self instanceCorrelations
]

{ #category : 'examples' }
MRHeatmapPlot class >> baseHarvest [
	"The harvest of seven vegetables by seven farmers, in tons."

	<baseExample>
	^ self instanceHarvest
]

{ #category : 'private - demo' }
MRHeatmapPlot class >> divergingMap [
	"Answer a color map from red to blue through white."

	^ MRInterpolatedPalette name: 'RdBu' anchors: (MRDivergingPalette rdbu: 11) colors
]

{ #category : 'examples' }
MRHeatmapPlot class >> exampleAnnotated [
	"Show the figure of the gallery annotated heatmap: the numbers are written in the cells and the rows and columns are named."

	<example>
	| figure chart |
	figure := MRFigure new.
	figure extent: 820 @ 520.
	chart := MRChart new.
	chart addColorBarFor: (chart addPlotter: self instanceAnnotatedHarvest).
	chart title: 'Harvest of local farmers (in tonnes/year)'.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Annotated heatmap'
]

{ #category : 'examples' }
MRHeatmapPlot class >> exampleInteraction [
	"Interaction handlers on the cells: hover a cell to outline it, click it to see its vegetable, farmer and number in the title."

	<example>
	| figure chart heatmap |
	figure := MRFigure new.
	figure extent: 820 @ 520.
	chart := MRChart new.
	chart title: 'Click a cell'.
	heatmap := chart addPlotter: self instanceHarvest.
	heatmap
		whenPatch: BlMouseEnterEvent
		do: [ :event :cell | cell border: (BlBorder paint: (MRQualitativePalette set1 colorAt: 1) width: 2) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :cell | cell border: (BlBorder paint: cell background paint width: 1) ];
		whenPatch: BlClickEvent do: [ :event :cell |
			chart title: ('{1}, {2}: {3}' format: {
				 (heatmap rowNameAt: cell row).
				 (heatmap columnNameAt: cell column).
				 cell amount }) ].
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Heatmap interaction'
]

{ #category : 'examples' }
MRHeatmapPlot class >> exampleOptions [
	"Show heatmaps with edges, a diverging color map, missing numbers, and a log scale with many cells."

	<example>
	| figure correlations waves |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 900 @ 800.
	correlations := MRChart new.
	correlations addColorBarFor: (correlations addPlotter: self instanceCorrelations).
	correlations title: 'vMin: -1, vMax: 1'.
	waves := MRChart new.
	waves addColorBarFor: (waves addPlotter: self instanceLogWaves).
	waves title: 'scale: #log'.
	figure
		chartAtRow: 1 column: 1 put: (MRChart new
			 addPlotter: self instanceEdges;
			 title: 'edgeColors:, lineWidths: 3';
			 yourself);
		chartAtRow: 1 column: 2 put: correlations;
		chartAtRow: 2 column: 1 put: (MRChart new
			 addPlotter: self instanceMissingNumbers;
			 title: 'nil cells, amountFormatter:';
			 yourself);
		chartAtRow: 2 column: 2 put: waves.
	^ figure show: 'Heatmap options'
]

{ #category : 'private - demo' }
MRHeatmapPlot class >> harvest [
	"Answer the heatmap of the gallery annotated heatmap: the harvest of seven vegetables by seven farmers, in tonnes per year."

	^ (self matrix: #( #( 0.8 2.4 2.5 3.9 0.0 4.0 0.0 ) #( 2.4 0.0 4.0 1.0 2.7 0.0 0.0 ) #( 1.1 2.4 0.8 4.3 1.9 4.4 0.0 )
		      #( 0.6 0.0 0.3 0.0 3.1 0.0 0.0 ) #( 0.7 1.7 0.6 2.6 2.2 6.2 0.0 ) #( 1.3 1.2 0.0 0.0 0.0 3.2 5.1 )
		      #( 0.1 2.0 0.0 1.4 0.0 1.9 6.3 ) ))
		  rowNames: #( 'cucumber' 'tomato' 'lettuce' 'asparagus' 'potato' 'wheat' 'barley' );
		  columnNames: #( 'Farmer Joe' 'Upland Bros.' 'Smith G.' 'Agrifun' 'Organiculture' 'BioGoods' 'Cornylee' );
		  yourself
]

{ #category : 'instances' }
MRHeatmapPlot class >> instanceAnnotatedHarvest [
	"Gallery: Creating annotated heatmaps (image_annotated_heatmap): the harvest with its numbers written in the cells (see `MRHeatmapPlot>>showAmounts`)."

	<sampleInstance>
	^ self harvest
		  showAmounts;
		  yourself
]

{ #category : 'instances' }
MRHeatmapPlot class >> instanceCorrelations [
	"Answer a correlation matrix colored from red to blue, between the fixed limits -1 and 1 (see `MRHeatmapPlot>>vMin:`)."

	<sampleInstance>
	^ (self matrix: #( #( 1 0.8 -0.3 -0.7 ) #( 0.8 1 -0.1 -0.5 ) #( -0.3 -0.1 1 0.4 ) #( -0.7 -0.5 0.4 1 ) ))
		  showAmounts;
		  colorMap: self divergingMap;
		  vMin: -1;
		  vMax: 1;
		  yourself
]

{ #category : 'instances' }
MRHeatmapPlot class >> instanceEdges [
	"Answer a heatmap of three by three cells in blues, with its numbers and thick dark edges."

	<sampleInstance>
	^ (self matrix: #( #( 12 4 9 ) #( 7 16 1 ) #( 3 8 14 ) ))
		  showAmounts;
		  colorMap: (MRInterpolatedPalette name: 'Blues' anchors: (MRSequentialPalette blues: 9) colors);
		  edgeColor: ((MRSequentialPalette greys: 9) colorAt: 1);
		  lineWidth: 3;
		  yourself
]

{ #category : 'instances' }
MRHeatmapPlot class >> instanceHarvest [
	"Answer a heatmap of seven vegetables and seven farmers."

	<sampleInstance>
	^ self harvest
]

{ #category : 'instances' }
MRHeatmapPlot class >> instanceLogWaves [
	"Answer a heatmap of 40 by 60 cells colored on a log scale, its numbers going through three orders of magnitude (see `MRHeatmapPlot>>logScale`)."

	<sampleInstance>
	^ self waves
		  colorMap: MRInterpolatedPalette inferno;
		  logScale;
		  yourself
]

{ #category : 'instances' }
MRHeatmapPlot class >> instanceMissingNumbers [
	"Answer a heatmap with missing numbers, which have no cell, and its numbers written in kilograms (see `MRHeatmapPlot>>amountFormatter:`)."

	<sampleInstance>
	^ (self matrix: #( #( 5 nil 2 ) #( nil 8 6 ) #( 1 3 nil ) ))
		  showAmounts;
		  amountFormatter: [ :amount | amount printString , ' kg' ];
		  yourself
]

{ #category : 'instance creation' }
MRHeatmapPlot class >> matrix: aCollectionOfRows [
	"Answer a heatmap of aCollectionOfRows, the rows of a matrix: collections of numbers of the same size, nil for a missing one."

	^ self new
		  setMatrix: aCollectionOfRows;
		  yourself
]

{ #category : 'description' }
MRHeatmapPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for heatmaps."

	(aBuilder choice: #amounts)
		option: #hidden send: #hideAmounts;
		option: #shown send: #showAmounts;
		default: #hidden;
		help: 'Write the number of each cell in it, or not.'.
	(aBuilder choice: #scale)
		option: #linear send: #linearScale;
		option: #log send: #logScale;
		default: #linear;
		help: 'Map the numbers to colors along a linear scale, or by their orders of magnitude.'.
	(aBuilder choice: #cells)
		option: #free send: #freeCells;
		option: #square send: #squareCells;
		default: #free;
		help: 'Let the cells take the shape of the plot area, or make them square.'.
	(aBuilder number: #center:)
		default: 0;
		minimum: -100;
		maximum: 100;
		step: 0.5;
		showing: #( 0 );
		help: 'Map this number to the middle of the color map, the ends as far from it on both sides.'.
	(aBuilder color: #edgeColor:)
		showing: { Color white };
		help: 'Draw the edges of the cells in this color (by default the color of each cell, so that no seam shows).'.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 3 );
		help: 'Set the width of the edges of the cells, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'private - demo' }
MRHeatmapPlot class >> waves [
	"Answer a heatmap of 40 rows and 60 columns, whose positive numbers go through three orders of magnitude."

	^ self matrix:
		  ((1 to: 40) collect: [ :row | (1 to: 60) collect: [ :column | 10 raisedTo: (row / 8) sin + (column / 10) cos * 0.75 ] ])
]

{ #category : 'accessing' }
MRHeatmapPlot >> amountAtRow: aRow column: aColumn [
	"Answer the number of the cell shown at aRow and aColumn, nil when it is missing."

	^ (rows at: (rowOrder at: aRow)) at: (columnOrder at: aColumn)
]

{ #category : 'accessing' }
MRHeatmapPlot >> amountFormatter [

	^ amountFormatter
]

{ #category : 'accessing - options' }
MRHeatmapPlot >> amountFormatter: aBlock [
	"Set a block answering the string written in a cell from its number."

	amountFormatter := aBlock.
	self refresh
]

{ #category : 'private - computing' }
MRHeatmapPlot >> amounts [
	"Answer the numbers I show, without the missing ones."

	^ rows flatCollect: [ :row | row select: [ :each | each isNotNil ] ]
]

{ #category : 'axes' }
MRHeatmapPlot >> aspectRatio [
	"Answer the ratio of my columns to my rows when my cells are square."

	(hasSquareCells and: [ self rowCount > 0 ]) ifFalse: [ ^ nil ].
	^ self columnCount / self rowCount
]

{ #category : 'private - computing' }
MRHeatmapPlot >> cellFormatter [
	"Answer the block answering the string written in a cell from its number."

	| decimals |
	amountFormatter ifNotNil: [ ^ amountFormatter ].
	decimals := (MRTickLocator decimalsFor: self amounts) min: 2.
	^ [ :amount |
		  decimals isZero
			  ifTrue: [ amount rounded printString ]
			  ifFalse: [ amount printShowingDecimalPlaces: decimals ] ]
]

{ #category : 'accessing' }
MRHeatmapPlot >> center: aNumber [
	"Map aNumber to the middle of the color map, the ends being as far from it on both sides, for diverging color maps."

	colorScale center: aNumber.
	self refresh
]

{ #category : 'clustering' }
MRHeatmapPlot >> clusterColumns [
	"Order my columns so that similar ones are side by side, as clusterRows does for rows."

	clustersColumns := true.
	self updateOrders
]

{ #category : 'clustering' }
MRHeatmapPlot >> clusterRows [
	"Order my rows so that similar ones are side by side: by the leaves of their hierarchical clustering (average linkage, Euclidean distance, as seaborn's clustermap)."

	clustersRows := true.
	self updateOrders
]

{ #category : 'testing' }
MRHeatmapPlot >> clustersColumns [

	^ clustersColumns
]

{ #category : 'testing' }
MRHeatmapPlot >> clustersRows [

	^ clustersRows
]

{ #category : 'axes' }
MRHeatmapPlot >> colorCount [
	"My colors come from my color map."

	^ 0
]

{ #category : 'accessing - options' }
MRHeatmapPlot >> colorMap: aPaletteOrBlock [
	"Set what maps the numbers to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color."

	colorScale colorMap: aPaletteOrBlock.
	self refresh
]

{ #category : 'axes' }
MRHeatmapPlot >> colorScale [
	"Answer what maps my numbers to colors."

	^ colorScale
]

{ #category : 'clustering' }
MRHeatmapPlot >> columnClustering [
	"Answer the hierarchical clustering of my columns (see clusterColumns)."

	^ columnClustering
]

{ #category : 'accessing' }
MRHeatmapPlot >> columnCount [
	"Answer the number of columns of my matrix."

	^ rows ifEmpty: [ 0 ] ifNotEmpty: [ rows first size ]
]

{ #category : 'accessing' }
MRHeatmapPlot >> columnNameAt: anInteger [
	"Answer the name of the column shown at anInteger, or its number as given without names."

	| index |
	index := columnOrder at: anInteger.
	^ columnNames ifNil: [ index printString ] ifNotNil: [ columnNames at: index ]
]

{ #category : 'accessing' }
MRHeatmapPlot >> columnNames [

	^ columnNames
]

{ #category : 'accessing - options' }
MRHeatmapPlot >> columnNames: aCollectionOfStrings [
	"Set the names of the columns, shown along the x axis."

	aCollectionOfStrings size = self columnCount ifFalse: [ ^ self error: 'One name per column is needed' ].
	columnNames := aCollectionOfStrings.
	self refresh
]

{ #category : 'accessing' }
MRHeatmapPlot >> columnOrder [
	"Answer the indexes of my columns as given, in the order they are shown."

	^ columnOrder
]

{ #category : 'accessing' }
MRHeatmapPlot >> columns [
	"Answer my columns of numbers, as given."

	^ (1 to: self columnCount) collect: [ :column | rows collect: [ :each | each at: column ] ]
]

{ #category : 'private - computing' }
MRHeatmapPlot >> compute [

	colorScale fitTo: self amounts
]

{ #category : 'axes' }
MRHeatmapPlot >> countOn: anAxis [
	"Answer the number of my columns along #x, of my rows along #y."

	^ anAxis = #x
		  ifTrue: [ self columnCount ]
		  ifFalse: [ self rowCount ]
]

{ #category : 'options' }
MRHeatmapPlot >> defaultAmountFormatter [
	"Print the numbers of the cells with the decimals they all need, two at most, the default."

	amountFormatter := nil.
	self refresh
]

{ #category : 'accessing' }
MRHeatmapPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing' }
MRHeatmapPlot >> edgeColor: aColor [
	"Outline the cells in aColor; `Color transparent` leaves gaps of lineWidth between them."

	edgeColor := aColor.
	self refresh
]

{ #category : 'options' }
MRHeatmapPlot >> freeCells [
	"Let my cells take the shape of the plot area, the default."

	hasSquareCells := false.
	self refresh
]

{ #category : 'accessing' }
MRHeatmapPlot >> hasSquareCells [

	^ hasSquareCells
]

{ #category : 'options' }
MRHeatmapPlot >> hideAmounts [
	"Write no number in the cells, the default."

	showsAmounts := false.
	self refresh
]

{ #category : 'initialization' }
MRHeatmapPlot >> initialize [

	super initialize.
	rows := #(  ).
	showsAmounts := false.
	hasSquareCells := false.
	colorScale := MRColorScale new.
	lineWidth := 1.
	rowOrder := #(  ).
	columnOrder := #(  ).
	clustersRows := false.
	clustersColumns := false
]

{ #category : 'axes' }
MRHeatmapPlot >> invertedAxes [
	"My first row is at the top, as a matrix is written."

	^ #( #y )
]

{ #category : 'accessing' }
MRHeatmapPlot >> isLogarithmic [
	"Answer whether my numbers are mapped to colors by their orders of magnitude."

	^ colorScale isLogarithmic
]

{ #category : 'clustering' }
MRHeatmapPlot >> keepColumnOrder [
	"Show my columns in the order given, the default."

	clustersColumns := false.
	self updateOrders
]

{ #category : 'clustering' }
MRHeatmapPlot >> keepRowOrder [
	"Show my rows in the order given, the default."

	clustersRows := false.
	self updateOrders
]

{ #category : 'accessing' }
MRHeatmapPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing' }
MRHeatmapPlot >> lineWidth: aNumber [
	"Set the width of the edges in points (1 by default)."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'options' }
MRHeatmapPlot >> linearScale [
	"Map the numbers to colors along a linear scale, the default."

	colorScale beLinear.
	self refresh
]

{ #category : 'options' }
MRHeatmapPlot >> logScale [
	"Map the numbers to colors by their orders of magnitude; the cells of numbers that are not positive have no color."

	colorScale beLogarithmic.
	self refresh
]

{ #category : 'axes' }
MRHeatmapPlot >> managedTicksOn: anAxis [
	"Answer the ticks of my columns or rows: their names, or the numbers of some of them."

	self rowCount isZero ifTrue: [ ^ nil ].
	^ (self namesOn: anAxis)
		  ifNil: [ (self tickIndexesOn: anAxis) collect: [ :each | each -> each printString ] ]
		  ifNotNil: [ :names | names asArray withIndexCollect: [ :each :index | index -> each asString ] ]
]

{ #category : 'accessing' }
MRHeatmapPlot >> matrix [
	"Answer my rows of numbers."

	^ rows
]

{ #category : 'axes' }
MRHeatmapPlot >> namesOn: anAxis [
	"Answer the names of my columns along #x, of my rows along #y, in the order they are shown, or nil."

	anAxis = #x ifTrue: [ ^ columnNames ifNotNil: [ :names | columnOrder collect: [ :each | names at: each ] ] ].
	^ rowNames ifNotNil: [ :names | rowOrder collect: [ :each | names at: each ] ]
]

{ #category : 'private - computing' }
MRHeatmapPlot >> newCellAtRow: aRow column: aColumn formatter: aBlock [

	| cell amount |
	amount := self amountAtRow: aRow column: aColumn.
	cell := MRHeatmapCell new
		        plotter: self;
		        dataset: 1;
		        row: aRow;
		        column: aColumn;
		        amount: amount;
		        dataBounds: (aColumn @ aRow - (1 / 2) extent: 1 @ 1);
		        yourself.
	self paint: cell with: (colorScale colorFor: amount).
	showsAmounts ifTrue: [ cell showCenteredLabel: (aBlock value: amount) ].
	patchHandlers do: [ :each | self addHandler: each to: cell ].
	^ cell
]

{ #category : 'private - computing' }
MRHeatmapPlot >> newPatches [
	"Answer one cell per number, row by row, in the order they are shown."

	| formatter cells |
	formatter := self cellFormatter.
	cells := OrderedCollection new.
	1 to: self rowCount do: [ :row |
		1 to: self columnCount do: [ :column |
			(self amountAtRow: row column: column) ifNotNil: [ cells add: (self newCellAtRow: row column: column formatter: formatter) ] ] ].
	^ cells asArray
]

{ #category : 'options' }
MRHeatmapPlot >> noCenter [
	"Map the ends of the color map to the limits of my numbers, whatever is in the middle, the default."

	colorScale noCenter.
	self refresh
]

{ #category : 'options' }
MRHeatmapPlot >> noEdges [
	"Outline each cell in its own color, so that no edge shows, the default."

	edgeColor := nil.
	self refresh
]

{ #category : 'options' }
MRHeatmapPlot >> numberedColumns [
	"Show the numbers of the columns along the x axis, the default."

	columnNames := nil.
	self refresh
]

{ #category : 'options' }
MRHeatmapPlot >> numberedRows [
	"Show the numbers of the rows along the y axis, the default."

	rowNames := nil.
	self refresh
]

{ #category : 'private - computing' }
MRHeatmapPlot >> paint: aCell with: aColor [
	"Fill aCell with aColor, and draw its edge in my edge color, or in aColor so that no seam shows between two cells."

	aCell
		background: (self colorOf: aColor);
		border: (BlBorder paint: (self colorOf: (edgeColor ifNil: [ aColor ])) width: lineWidth * self class pixelsPerPoint)
]

{ #category : 'clustering' }
MRHeatmapPlot >> rowClustering [
	"Answer the hierarchical clustering of my rows (see clusterRows)."

	^ rowClustering
]

{ #category : 'accessing' }
MRHeatmapPlot >> rowCount [
	"Answer the number of rows of my matrix."

	^ rows size
]

{ #category : 'accessing' }
MRHeatmapPlot >> rowNameAt: anInteger [
	"Answer the name of the row shown at anInteger, or its number as given without names."

	| index |
	index := rowOrder at: anInteger.
	^ rowNames ifNil: [ index printString ] ifNotNil: [ rowNames at: index ]
]

{ #category : 'accessing' }
MRHeatmapPlot >> rowNames [

	^ rowNames
]

{ #category : 'accessing - options' }
MRHeatmapPlot >> rowNames: aCollectionOfStrings [
	"Set the names of the rows, shown along the y axis."

	aCollectionOfStrings size = self rowCount ifFalse: [ ^ self error: 'One name per row is needed' ].
	rowNames := aCollectionOfStrings.
	self refresh
]

{ #category : 'accessing' }
MRHeatmapPlot >> rowOrder [
	"Answer the indexes of my rows as given, in the order they are shown."

	^ rowOrder
]

{ #category : 'initialization' }
MRHeatmapPlot >> setMatrix: aCollectionOfRows [

	(aCollectionOfRows isEmpty or: [ aCollectionOfRows first isEmpty ]) ifTrue: [ ^ self error: 'A heatmap needs at least one cell' ].
	(aCollectionOfRows allSatisfy: [ :each | each size = aCollectionOfRows first size ]) ifFalse: [
		^ self error: 'The rows must have the same size' ].
	rows := aCollectionOfRows collect: [ :each | each asArray ] as: Array.
	self updateOrders
]

{ #category : 'options' }
MRHeatmapPlot >> showAmounts [
	"Write the number of each cell in it. A cell too small for its number does not show it."

	showsAmounts := true.
	self refresh
]

{ #category : 'accessing' }
MRHeatmapPlot >> showsAmounts [

	^ showsAmounts
]

{ #category : 'axes' }
MRHeatmapPlot >> showsNumbersByColors [
	"Answer true: my colors tell numbers, which a color bar can show."

	^ true
]

{ #category : 'options' }
MRHeatmapPlot >> squareCells [
	"Make my cells square: my chart narrows its plot area to my columns and rows."

	hasSquareCells := true.
	self refresh
]

{ #category : 'axes' }
MRHeatmapPlot >> stickyValuesOn: anAxis [
	"Answer the sides of my first and last cells: I fill the plot area."

	^ {
		  (1 / 2).
		  ((self countOn: anAxis) + (1 / 2)) }
]

{ #category : 'axes' }
MRHeatmapPlot >> tickIndexesOn: anAxis [
	"Answer at most about ten columns or rows, far enough from each other to be labeled."

	| count |
	count := self countOn: anAxis.
	count = 1 ifTrue: [ ^ #( 1 ) ].
	^ (MRTickLocator linearTicksFrom: 1 to: count count: 10) select: [ :each | each isInteger ]
]

{ #category : 'private' }
MRHeatmapPlot >> updateOrders [
	"Order my rows and columns as given, or by their hierarchical clustering when I cluster them, then draw again."

	rowClustering := clustersRows ifTrue: [ MRHierarchicalClustering of: rows ].
	columnClustering := clustersColumns ifTrue: [ MRHierarchicalClustering of: self columns ].
	rowOrder := clustersRows
		            ifTrue: [ rowClustering leafOrder ]
		            ifFalse: [ (1 to: self rowCount) asArray ].
	columnOrder := clustersColumns
		               ifTrue: [ columnClustering leafOrder ]
		               ifFalse: [ (1 to: self columnCount) asArray ].
	self refresh
]

{ #category : 'accessing - options' }
MRHeatmapPlot >> vMax: aNumberOrNil [
	"Set the number mapped to the end of the color map (the largest one by default)."

	colorScale vMax: aNumberOrNil.
	self refresh
]

{ #category : 'accessing - options' }
MRHeatmapPlot >> vMin: aNumberOrNil [
	"Set the number mapped to the start of the color map (the smallest one by default)."

	colorScale vMin: aNumberOrNil.
	self refresh
]
