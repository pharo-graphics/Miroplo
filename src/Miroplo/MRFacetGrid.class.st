"
I am a facet grid: one chart per value of a variable splitting the data rows (or per pair of values of two variables, one along my rows and one along my columns), each chart drawing the same plot of its subset of the data, on the same scales (seaborn's FacetGrid, relplot and displot with col= and row=). I let the eye compare groups that would overlap in one chart.

## Examples

```
MRFacetGrid exampleTitanic
```

## Design Rationale

- Miroplo has no data frame: I receive the labels splitting the rows (one per data row, as `MRBarPlot class>>countsOf:hue:`) and a block answering, for the indexes of the data rows of a facet, a plotter, a collection of plotters or a chart (`columns:plot:`, `rows:plot:`, `rows:columns:plot:`). The block may use any plot, and hue inside a facet.
- I am an `MRCompositeChart`, as `MRPairPlot`: my charts share their limits (`MRChart>>shareLimitsAmong:`, `MRCommonLimits`, covering the data of all of them) unless `independentAxes`; fixed margins line their plot areas up, the inner tick labels are hidden, and the axis titles (`xLabel:`, `yLabel:`) are shown on the outer charts only.
- Each facet is titled name = value, as seaborn (`rowName:`, `columnName:`); `wrap:` lays the facets of one variable out on several lines; `legend` shows the legend once, at the top right.
- In the Studio, I am edited by my own settings only (`editsMainPlot`): editing one plot would change one facet.
- The plots of the facets compute their own statistics: histograms bin each facet on its own data, where seaborn uses the same bins for all.

## Usage

1. My class-side messages create me; every setting builds my charts again with the block.
2. `chartAt:` answers the chart of a facet, the facets counted by row then column.
"
Class {
	#name : 'MRFacetGrid',
	#superclass : 'MRCompositeChart',
	#instVars : [
		'rowLabels',
		'columnLabels',
		'rowValues',
		'columnValues',
		'plotBlock',
		'wrapCount',
		'sharesAxes',
		'rowName',
		'columnName',
		'cells',
		'xTitle',
		'yTitle',
		'showsLegend'
	],
	#category : 'Miroplo-Composite',
	#package : 'Miroplo',
	#tag : 'Composite'
}

{ #category : 'base examples' }
MRFacetGrid class >> baseSeabornPenguinsWrapped [
	"The bills of the penguins, one scatter plot per species, the colors telling the species, wrapped two by line: seaborn's relplot(penguins, x='bill_length_mm', y='bill_depth_mm', col='species', col_wrap=2)."

	<baseExample>
	| species lengths depths labels colors |
	lengths := MRHexbinPlotSeabornExamples penguinBillLengths.
	depths := MRHexbinPlotSeabornExamples penguinBillDepths.
	labels := MRPairPlot penguinSpeciesLabels.
	species := #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	colors := MRLinePlotSeabornExamples deepColors.
	^ (self columns: labels plot: [ :indexes |
		   (MRScatterPlot xValues: (lengths atAll: indexes) yValues: (depths atAll: indexes))
			   color: (colors at: (species indexOf: (labels at: indexes first)));
			   label: (labels at: indexes first);
			   yourself ])
		  columnName: 'species';
		  wrap: 2;
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'base examples' }
MRFacetGrid class >> baseSeabornTitanicAges [
	"The ages of the Titanic passengers, one histogram per class on the same axes: seaborn's displot(titanic, x='age', col='class')."

	<baseExample>
	^ self instanceTitanicAges
]

{ #category : 'base examples' }
MRFacetGrid class >> baseSeabornTitanicByClassAndSurvival [
	"The ages of the Titanic passengers, one histogram per class and survival, the rows telling survival: seaborn's displot(titanic, x='age', col='class', row='alive')."

	<baseExample>
	| rows |
	rows := MRViolinPlotSeabornExamples titanicRows.
	^ (self rows: rows third columns: rows second plot: [ :indexes | MRHistogramPlot xValues: (rows first atAll: indexes) ])
		  rowName: 'alive';
		  columnName: 'class';
		  xLabel: 'age';
		  yourself
]

{ #category : 'instance creation' }
MRFacetGrid class >> columns: someLabels plot: aBlock [
	"Answer a grid of one column per distinct label of someLabels, one per data row, in the order of their first occurrence; aBlock answers, for the indexes of the data rows of a facet, a plotter, plotters or a chart (seaborn's col=)."

	^ self new
		  setRowLabels: #(  ) columnLabels: someLabels plot: aBlock;
		  yourself
]

{ #category : 'studio' }
MRFacetGrid class >> editsMainPlot [
	"Answer false: editing one plot would change one facet."

	^ false
]

{ #category : 'examples' }
MRFacetGrid class >> exampleTitanic [
	"Show the ages of the Titanic passengers by class, and by class and survival."

	<example>
	^ self figureOfVariations show: 'Facet grids'
]

{ #category : 'private' }
MRFacetGrid class >> figureOfVariations [

	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 1600 @ 600.
	figure chartAtRow: 1 column: 1 put: self baseSeabornTitanicByClassAndSurvival.
	figure chartAtRow: 1 column: 2 put: self baseSeabornPenguinsWrapped.
	^ figure
]

{ #category : 'instances' }
MRFacetGrid class >> instanceTitanicAges [
	"Answer the histograms of the ages of the Titanic passengers, one per class: seaborn's displot(titanic, x='age', col='class')."

	<sampleInstance>
	| rows |
	rows := MRViolinPlotSeabornExamples titanicRows.
	^ (self columns: rows second plot: [ :indexes | MRHistogramPlot xValues: (rows first atAll: indexes) ])
		  columnName: 'class';
		  xLabel: 'age';
		  yLabel: 'count';
		  yourself
]

{ #category : 'description' }
MRFacetGrid class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for facet grids."

	(aBuilder choice: #axes)
		option: #shared send: #shareAxes;
		option: #independent send: #independentAxes;
		default: #shared;
		help: 'Give all the facets the same x and y limits, or let each scale on its own data.'.
	(aBuilder number: #wrap:)
		default: 0;
		minimum: 0;
		maximum: 6;
		step: 1;
		showing: #( 2 );
		baseExample: self class >> #baseSeabornTitanicAges;
		help: 'When only columns split the data, lay the facets out this many by line (0 keeps one line).'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRFacetGrid class >> rows: someRowLabels columns: someColumnLabels plot: aBlock [
	"Answer a grid of one facet per pair of a distinct label of someRowLabels and of someColumnLabels (seaborn's row= and col=); see columns:plot:."

	^ self new
		  setRowLabels: someRowLabels columnLabels: someColumnLabels plot: aBlock;
		  yourself
]

{ #category : 'instance creation' }
MRFacetGrid class >> rows: someLabels plot: aBlock [
	"Answer a grid of one row per distinct label of someLabels (seaborn's row=); see columns:plot:."

	^ self new
		  setRowLabels: someLabels columnLabels: #(  ) plot: aBlock;
		  yourself
]

{ #category : 'accessing' }
MRFacetGrid >> chartAt: anIndex [
	"Answer the chart of the facet at anIndex, the facets counted by row then column."

	^ cells at: anIndex
]

{ #category : 'accessing' }
MRFacetGrid >> columnCount [
	"Answer the number of columns of my grid."

	wrapCount > 0 ifTrue: [ ^ wrapCount min: self facetCount ].
	^ columnValues size max: 1
]

{ #category : 'configuring' }
MRFacetGrid >> columnName: aString [
	"Name the variable splitting my columns, shown in the titles of the facets as name = value."

	columnName := aString.
	self rebuild
]

{ #category : 'private' }
MRFacetGrid >> decorate: aChart at: aRow column: aColumn index: anIndex [
	"Title aChart with its facet; give the charts of the left column room for the y axis, those of a row with x tick labels room for them, and hide the inner tick labels when the axes are shared."

	| showsXTicks |
	showsXTicks := self showsXTicksAt: anIndex.
	aChart title: (self titleOfFacetAt: anIndex).
	sharesAxes ifFalse: [ ^ self labelAxesOf: aChart left: true bottom: true ].
	aChart margins: (BlInsets
		 top: 28
		 left: (aColumn = 1
			  ifTrue: [ 64 ]
			  ifFalse: [ 10 ])
		 bottom: ((self rowHasXTicks: aRow)
			  ifTrue: [ 48 ]
			  ifFalse: [ 10 ])
		 right: 10).
	aColumn > 1 ifTrue: [ aChart hideYTicks ].
	showsXTicks ifFalse: [ aChart hideXTicks ].
	self labelAxesOf: aChart left: aColumn = 1 bottom: showsXTicks
]

{ #category : 'accessing' }
MRFacetGrid >> facetAt: anIndex [
	"Answer the row value -> the column value of the facet at anIndex, in the order of the rows, then the columns; nil for a direction without split."

	| rowIndex columnIndex |
	rowIndex := anIndex - 1 // (columnValues size max: 1) + 1.
	columnIndex := anIndex - 1 \\ (columnValues size max: 1) + 1.
	^ (rowValues isEmpty ifFalse: [ rowValues at: rowIndex ]) -> (columnValues isEmpty ifFalse: [ columnValues at: columnIndex ])
]

{ #category : 'accessing' }
MRFacetGrid >> facetCount [
	"Answer the number of my facets, one per pair of a row value and a column value."

	^ (rowValues size max: 1) * (columnValues size max: 1)
]

{ #category : 'configuring' }
MRFacetGrid >> independentAxes [
	"Let each chart scale its axes on its own data (seaborn's sharex=False, sharey=False)."

	sharesAxes := false.
	self rebuild
]

{ #category : 'accessing' }
MRFacetGrid >> indexesOfFacetAt: anIndex [
	"Answer the indexes of the data rows of the facet at anIndex."

	| facet size |
	facet := self facetAt: anIndex.
	size := rowLabels size max: columnLabels size.
	^ (1 to: size) select: [ :each |
		  (rowLabels isEmpty or: [ (rowLabels at: each) = facet key ]) and: [
			  columnLabels isEmpty or: [ (columnLabels at: each) = facet value ] ] ]
]

{ #category : 'initialization' }
MRFacetGrid >> initialize [

	super initialize.
	rowLabels := #(  ).
	columnLabels := #(  ).
	rowValues := #(  ).
	columnValues := #(  ).
	wrapCount := 0.
	sharesAxes := true.
	rowName := ''.
	columnName := ''.
	cells := #(  ).
	xTitle := ''.
	yTitle := ''.
	showsLegend := false
]

{ #category : 'private' }
MRFacetGrid >> labelAxesOf: aChart left: isLeft bottom: isBottom [

	(isBottom and: [ xTitle isNotEmpty ]) ifTrue: [ aChart xLabel: xTitle ].
	(isLeft and: [ yTitle isNotEmpty ]) ifTrue: [ aChart yLabel: yTitle ]
]

{ #category : 'configuring' }
MRFacetGrid >> legend [
	"Show the legend of the plots once, in the chart at the top right."

	showsLegend := true.
	self rebuild
]

{ #category : 'accessing' }
MRFacetGrid >> mainChart [
	"Answer my first chart, standing for me."

	^ cells first
]

{ #category : 'private' }
MRFacetGrid >> newChartOf: anIndex [
	"Answer the chart of the facet at anIndex: what my block answers for its data rows, a chart, a plotter or a collection of plotters."

	| result chart |
	result := plotBlock value: (self indexesOfFacetAt: anIndex).
	result isChart ifTrue: [ ^ result ].
	chart := MRChart new.
	(result isCollection
		 ifTrue: [ result ]
		 ifFalse: [ { result } ]) do: [ :each | chart addPlotter: each ].
	^ chart
]

{ #category : 'building' }
MRFacetGrid >> rebuild [
	"Build my charts again, one per facet, laid out in my grid, their limits shared unless independent."

	| columns |
	plotBlock ifNil: [ ^ self ].
	cells := (1 to: self facetCount) collect: [ :each | self newChartOf: each ].
	charts := cells.
	columns := self columnCount.
	cells doWithIndex: [ :each :index |
		self
			decorate: each
			at: index - 1 // columns + 1
			column: index - 1 \\ columns + 1
			index: index ].
	sharesAxes ifTrue: [ self shareLimitsOfCells ].
	showsLegend ifTrue: [ (cells at: columns) legend ].
	body
		removeChildren;
		layout: (BlGridLayout horizontal
			 columnCount: columns;
			 cellSpacing: 0;
			 yourself);
		addChildren: (cells collect: [ :each |
			 each
				 constraintsDo: [ :c |
					 c horizontal matchParent.
					 c vertical matchParent ];
				 yourself ])
]

{ #category : 'accessing' }
MRFacetGrid >> rowCount [
	"Answer the number of rows of my grid."

	| facets |
	wrapCount > 0 ifFalse: [ ^ rowValues size max: 1 ].
	facets := self facetCount.
	^ facets + wrapCount - 1 // wrapCount
]

{ #category : 'private' }
MRFacetGrid >> rowHasXTicks: aRow [
	"Answer whether a chart of aRow shows its x tick labels, so that all the charts of the row keep room for them and their plot areas line up."

	| first |
	first := aRow - 1 * self columnCount + 1.
	^ (first to: (first + self columnCount - 1 min: self facetCount)) anySatisfy: [ :each | self showsXTicksAt: each ]
]

{ #category : 'configuring' }
MRFacetGrid >> rowName: aString [
	"Name the variable splitting my rows, shown in the titles of the facets as name = value."

	rowName := aString.
	self rebuild
]

{ #category : 'initialization' }
MRFacetGrid >> setRowLabels: someRowLabels columnLabels: someColumnLabels plot: aBlock [
	"Split the rows of the data by someRowLabels and someColumnLabels, one label of each per row, empty for no split along that direction."

	rowLabels := someRowLabels asArray.
	columnLabels := someColumnLabels asArray.
	rowValues := someRowLabels asOrderedCollection removeDuplicates asArray.
	columnValues := someColumnLabels asOrderedCollection removeDuplicates asArray.
	plotBlock := aBlock.
	self rebuild
]

{ #category : 'configuring' }
MRFacetGrid >> shareAxes [
	"Give all my charts the same x and y limits, covering the data of all of them, the default; the inner tick labels are hidden."

	sharesAxes := true.
	self rebuild
]

{ #category : 'private' }
MRFacetGrid >> shareLimitsOfCells [
	"Give every chart the x and y limits covering the data of all of them."

	cells do: [ :each | each shareLimitsAmong: cells ]
]

{ #category : 'testing' }
MRFacetGrid >> sharesAxes [

	^ sharesAxes
]

{ #category : 'private' }
MRFacetGrid >> showsXTicksAt: anIndex [
	"Answer whether the chart of the facet at anIndex shows its x tick labels: no chart is below it."

	^ anIndex + self columnCount > self facetCount
]

{ #category : 'private' }
MRFacetGrid >> title: aValue named: aName [

	aName isEmpty ifTrue: [ ^ aValue asString ].
	^ String streamContents: [ :stream |
		  stream
			  nextPutAll: aName;
			  nextPutAll: ' = ';
			  nextPutAll: aValue asString ]
]

{ #category : 'accessing' }
MRFacetGrid >> titleOfFacetAt: anIndex [
	"Answer the title of the facet at anIndex: name = value for each split, as seaborn."

	| facet parts |
	facet := self facetAt: anIndex.
	parts := OrderedCollection new.
	facet key ifNotNil: [ :value | parts add: (self title: value named: rowName) ].
	facet value ifNotNil: [ :value | parts add: (self title: value named: columnName) ].
	^ ' | ' join: parts
]

{ #category : 'configuring' }
MRFacetGrid >> wrap: aColumnCount [
	"Lay out my facets, when only columns split the data, aColumnCount by line (seaborn's col_wrap)."

	wrapCount := aColumnCount.
	self rebuild
]

{ #category : 'configuring' }
MRFacetGrid >> xLabel: aString [
	"Set the title of the x axes, shown under the charts of my bottom row."

	xTitle := aString.
	self rebuild
]

{ #category : 'configuring' }
MRFacetGrid >> yLabel: aString [
	"Set the title of the y axes, shown on the left of the charts of my left column."

	yTitle := aString.
	self rebuild
]
