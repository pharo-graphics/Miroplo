"
I am a cluster map: a heatmap whose rows and columns are ordered by their hierarchical clustering, with the dendrogram of the rows on its left and of the columns above it, as seaborn's clustermap. I show which rows and which columns are alike, and how.

## Examples

```
MRClusterMap exampleFlights
```

## Design Rationale

- The clustering itself belongs to the heatmap (`MRHeatmapPlot>>clusterRows`, `clusterColumns`, computed by `MRHierarchicalClustering`): a clustered heatmap alone needs no new plot. I am the `MRCompositeChart` adding the dendrograms, which need charts of their own beside the heatmap.
- Like `MRJointPlot`, my charts share limits with the heatmap chart (`MRChart>>shareXOf:`, `shareY:of:`) and have fixed margins so that each leaf of a dendrogram is on its row or column; the row names stand between the row dendrogram and the heatmap, where seaborn puts them on the right.
- The dendrograms are drawn with one `MRLinePlot` per merge (`MRHierarchicalClustering>>linksAt:`), the row one turned so that its root is on the left.
- In the Studio, the Chart section edits my own settings (clustering of rows and columns, ratio, title) and the Plot section the heatmap.

## Usage

1. `MRClusterMap class>>of:` creates me around a heatmap or a chart holding one, clustering both its rows and columns; I am shown as a chart (see `MRCompositeChart`).
2. `keepRowOrder`, `keepColumnOrder`, `clusterRows` and `clusterColumns` change the heatmap and draw the dendrograms again.
"
Class {
	#name : 'MRClusterMap',
	#superclass : 'MRCompositeChart',
	#instVars : [
		'main',
		'heatmap',
		'top',
		'left',
		'corner',
		'topRow',
		'bottomRow',
		'ratio'
	],
	#category : 'Miroplo-Composite',
	#package : 'Miroplo',
	#tag : 'Composite'
}

{ #category : 'base examples' }
MRClusterMap class >> baseQuickStart [
	"A small matrix of scores, its rows and columns ordered by their clustering: of: takes a heatmap, or a chart holding one."

	<baseExample>
	^ MRClusterMap of: ((MRHeatmapPlot matrix: #( #( 1 2 9 8 ) #( 2 1 8 9 ) #( 9 8 1 2 ) #( 8 9 2 1 ) #( 1 3 8 7 ) ))
		   rowNames: #( 'A' 'B' 'C' 'D' 'E' );
		   columnNames: #( 'w' 'x' 'y' 'z' );
		   yourself)
]

{ #category : 'base examples' }
MRClusterMap class >> baseSeabornFlights [
	"The months and the years of the flights, each ordered by their clustering: seaborn's clustermap(flights)."

	<baseExample>
	^ self instanceFlights
]

{ #category : 'base examples' }
MRClusterMap class >> baseSeabornFlightsRowsClustered [
	"The months ordered by their clustering, the years kept in order: seaborn's clustermap(flights, col_cluster=False)."

	<baseExample>
	^ self instanceFlights
		  keepColumnOrder;
		  yourself
]

{ #category : 'examples' }
MRClusterMap class >> exampleFlights [
	"Show the cluster maps of the flights, both clustered and with the years in order."

	<example>
	^ self figureOfVariations show: 'Cluster maps'
]

{ #category : 'private' }
MRClusterMap class >> figureOfVariations [

	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 1600 @ 700.
	figure chartAtRow: 1 column: 1 put: (self baseSeabornFlights title: 'clustermap(flights)'; yourself).
	figure chartAtRow: 1 column: 2 put: (self baseSeabornFlightsRowsClustered title: 'keepColumnOrder'; yourself).
	^ figure
]

{ #category : 'instances' }
MRClusterMap class >> instanceFlights [
	"Answer the cluster map of the passengers of each month and year: seaborn's clustermap(flights)."

	<sampleInstance>
	^ self of: (MRHeatmapPlotSeabornExamples chartOf: MRHeatmapPlotSeabornExamples flights)
]

{ #category : 'instance creation' }
MRClusterMap class >> of: aChartOrHeatmap [
	"Answer a cluster map of aChartOrHeatmap, a heatmap or a chart holding one: its rows and columns ordered by their hierarchical clustering, with their dendrograms on its left and above it (seaborn's clustermap)."

	| chart |
	chart := aChartOrHeatmap isChart
		         ifTrue: [ aChartOrHeatmap ]
		         ifFalse: [
			         MRChart new
				         addPlotter: aChartOrHeatmap;
				         yourself ].
	(chart plotters detect: [ :each | each isKindOf: MRHeatmapPlot ])
		clusterRows;
		clusterColumns.
	^ self new
		  setMain: chart;
		  yourself
]

{ #category : 'description' }
MRClusterMap class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for cluster maps."

	(aBuilder choice: #rows)
		option: #clustered send: #clusterRows;
		option: #kept send: #keepRowOrder;
		default: #clustered;
		help: 'Order the rows by their clustering and draw their dendrogram, or keep their order.'.
	(aBuilder choice: #columns)
		option: #clustered send: #clusterColumns;
		option: #kept send: #keepColumnOrder;
		default: #clustered;
		help: 'Order the columns by their clustering and draw their dendrogram, or keep their order.'.
	(aBuilder number: #ratio:)
		default: 4;
		minimum: 1;
		maximum: 10;
		step: 1;
		showing: #( 2 );
		help: 'Make the heatmap this many times as wide and high as the dendrograms.'.
	super parametersOn: aBuilder
]

{ #category : 'private' }
MRClusterMap >> applyRatio [
	"Give the heatmap ratio times the width and the height of the dendrograms."

	topRow constraintsDo: [ :c |
		c vertical matchParent.
		c linear weight: 1 ].
	bottomRow constraintsDo: [ :c |
		c vertical matchParent.
		c linear weight: ratio ].
	{
		top.
		main } do: [ :each |
			each constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical matchParent.
				c linear weight: ratio ] ].
	{
		corner.
		left } do: [ :each |
			each constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical matchParent.
				c linear weight: 1 ] ].
	self requestLayout
]

{ #category : 'configuring' }
MRClusterMap >> clusterColumns [
	"Order the columns of my heatmap by their clustering and draw its dendrogram, the default."

	heatmap clusterColumns.
	self fillDendrograms
]

{ #category : 'configuring' }
MRClusterMap >> clusterRows [
	"Order the rows of my heatmap by their clustering and draw its dendrogram, the default."

	heatmap clusterRows.
	self fillDendrograms
]

{ #category : 'accessing' }
MRClusterMap >> columnDendrogramChart [
	"Answer the chart above the heatmap, drawing the dendrogram of its columns."

	^ top
]

{ #category : 'private' }
MRClusterMap >> fillDendrograms [
	"Draw the dendrogram of the clustered columns above the heatmap, its leaves on the cells, and of the clustered rows on its left, its root on the left side."

	top removeAllPlotters.
	left removeAllPlotters.
	heatmap clustersColumns ifTrue: [
		(heatmap columnClustering linksAt: (1 to: heatmap columnCount) asArray) do: [ :each |
			top addPlotter: (self newLinkThrough: each) ] ].
	heatmap clustersRows ifTrue: [
		(heatmap rowClustering linksAt: (heatmap rowCount to: 1 by: -1) asArray) do: [ :each |
			left addPlotter: (self newLinkThrough: (each collect: [ :point | point y negated @ point x ])) ] ]
]

{ #category : 'accessing' }
MRClusterMap >> heatmap [
	"Answer the heatmap whose rows and columns I cluster."

	^ heatmap
]

{ #category : 'configuring' }
MRClusterMap >> keepColumnOrder [
	"Show the columns of my heatmap in their order, without their dendrogram."

	heatmap keepColumnOrder.
	self fillDendrograms
]

{ #category : 'configuring' }
MRClusterMap >> keepRowOrder [
	"Show the rows of my heatmap in their order, without their dendrogram."

	heatmap keepRowOrder.
	self fillDendrograms
]

{ #category : 'accessing' }
MRClusterMap >> mainChart [
	"Answer the chart of my heatmap."

	^ main
]

{ #category : 'private' }
MRClusterMap >> newLinkThrough: somePoints [

	^ (MRLinePlot points: somePoints)
		  color: Color darkGray;
		  lineWidth: 1;
		  yourself
]

{ #category : 'configuring' }
MRClusterMap >> ratio: aNumber [
	"Make the heatmap aNumber times as wide and as high as the dendrograms (4 by default, as seaborn's dendrogram_ratio of 0.2)."

	ratio := aNumber.
	self applyRatio
]

{ #category : 'accessing' }
MRClusterMap >> rowDendrogramChart [
	"Answer the chart on the left of the heatmap, drawing the dendrogram of its rows."

	^ left
]

{ #category : 'private' }
MRClusterMap >> rowOf: aLeftElement and: aRightElement [

	^ BlElement new
		  layout: BlLinearLayout horizontal;
		  constraintsDo: [ :c | c horizontal matchParent ];
		  addChildren: {
			  aLeftElement.
			  aRightElement };
		  yourself
]

{ #category : 'initialization' }
MRClusterMap >> setMain: aChart [
	"Build my charts around aChart, holding a heatmap: the dendrogram of its columns above it, sharing its x limits, and of its rows on its left, sharing its y limits."

	main := aChart.
	heatmap := aChart plotters detect: [ :each | each isKindOf: MRHeatmapPlot ].
	ratio := 4.
	top := MRChart new
		       hideTicks;
		       hideFrame;
		       yourself.
	left := MRChart new
		        hideTicks;
		        hideFrame;
		        yourself.
	corner := BlElement new.
	charts := {
		          main.
		          top.
		          left }.
	self setMargins.
	topRow := self rowOf: corner and: top.
	bottomRow := self rowOf: left and: main.
	body
		layout: BlLinearLayout vertical;
		addChildren: {
			topRow.
			bottomRow }.
	self applyRatio.
	top shareXOf: main.
	left shareY: #y of: main.
	self fillDendrograms
]

{ #category : 'private' }
MRClusterMap >> setMargins [
	"Fix the margins of my charts so that the dendrograms line up with the cells: room for the row names between the row dendrogram and the heatmap, and for the column names and the color bar of the heatmap."

	main margins: (BlInsets
		 top: 2
		 left: 70
		 bottom: 50
		 right: 90).
	top margins: (BlInsets
		 top: 4
		 left: 70
		 bottom: 2
		 right: 90).
	left margins: (BlInsets
		 top: 2
		 left: 4
		 bottom: 50
		 right: 2)
]
