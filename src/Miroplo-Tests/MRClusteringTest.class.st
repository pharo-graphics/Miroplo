"
I test `MRHierarchicalClustering`, the clustering of `MRHeatmapPlot` (`clusterRows`, `clusterColumns`) and `MRClusterMap`.
"
Class {
	#name : 'MRClusteringTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRClusteringTest >> testCloseVectorsMergeFirst [

	| clustering |
	clustering := MRHierarchicalClustering of: #( #( 0 ) #( 10 ) #( 1 ) #( 11 ) ).
	self assert: clustering merges equals: #( #( 1 3 1 ) #( 2 4 1 ) #( 5 6 10 ) ).
	self assert: clustering leafOrder equals: #( 1 3 2 4 )
]

{ #category : 'tests' }
MRClusteringTest >> testClusterColumns [

	| heatmap |
	heatmap := (MRHeatmapPlot matrix: #( #( 0 10 1 ) ))
		           clusterColumns;
		           yourself.
	self assert: heatmap columnOrder equals: #( 2 1 3 )
]

{ #category : 'tests' }
MRClusteringTest >> testClusterMapDrawsOneLinkPerMerge [

	| map |
	map := MRClusterMap instanceFlights.
	self assert: map columnDendrogramChart plotters size equals: 11.
	self assert: map rowDendrogramChart plotters size equals: 11.
	map keepColumnOrder.
	self assertEmpty: map columnDendrogramChart plotters
]

{ #category : 'tests' }
MRClusteringTest >> testClusterMapSharesTheLimitsOfItsHeatmap [

	| map |
	map := MRClusterMap instanceFlights.
	self assert: map columnDendrogramChart xLimits equals: map mainChart xLimits.
	self assert: map rowDendrogramChart yLimits equals: map mainChart yLimits
]

{ #category : 'tests' }
MRClusteringTest >> testClusterRowsReordersTheRowsAndTheirNames [
	"Rows 1 and 3 merge first, into a cluster joining row 2 last; as in scipy, the cluster of the lower index comes first."

	| heatmap |
	heatmap := (MRHeatmapPlot matrix: #( #( 0 0 ) #( 10 10 ) #( 1 1 ) ))
		           rowNames: #( 'a' 'b' 'c' );
		           clusterRows;
		           yourself.
	self assert: heatmap rowOrder equals: #( 2 1 3 ).
	self assert: (heatmap amountAtRow: 1 column: 1) equals: 10.
	self assert: (heatmap rowNameAt: 3) equals: 'c'.
	self assert: heatmap matrix first equals: #( 0 0 )
]

{ #category : 'tests' }
MRClusteringTest >> testKeepRowOrderComesBack [

	| heatmap |
	heatmap := (MRHeatmapPlot matrix: #( #( 0 0 ) #( 10 10 ) #( 1 1 ) ))
		           clusterRows;
		           keepRowOrder;
		           yourself.
	self assert: heatmap rowOrder equals: #( 1 2 3 )
]

{ #category : 'tests' }
MRClusteringTest >> testLinksJoinTheirClustersAtTheirHeight [

	| links |
	links := (MRHierarchicalClustering of: #( #( 0 ) #( 10 ) #( 1 ) #( 11 ) )) linksAt: #( 1 2 3 4 ).
	self assert: links first equals: {
		(1 @ 0).
		(1 @ 1).
		(2 @ 1).
		(2 @ 0) }.
	self assert: links last equals: {
		(3 / 2 @ 1).
		(3 / 2 @ 10).
		(7 / 2 @ 10).
		(7 / 2 @ 1) }
]
