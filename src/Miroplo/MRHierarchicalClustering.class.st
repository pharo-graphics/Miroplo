"
I am the agglomerative hierarchical clustering of vectors (the rows, or the columns, of a heatmap): starting from one cluster per vector, I merge the two closest clusters until one is left, the distance between two clusters being the average Euclidean distance between their vectors (average linkage, seaborn's clustermap default). I answer the order of the vectors that puts similar ones side by side, and the links of the dendrogram drawing the merges.

## Examples

```
MRHierarchicalClustering instanceFourPoints
```

## Design Rationale

- My merges are kept as scipy's linkage matrix: each merge has its two clusters (the vectors are 1 to n, the k-th merge makes the cluster n + k) and its height, the distance between them; the leaf order follows the merges, the first cluster of each on the left, as scipy's dendrogram without sorting.
- The clustering is computed once, when I am created (`of:`), in O(n^3): fine for the tens of rows of a heatmap, not for thousands.
- `linksAt:` answers the dendrogram as polylines in (position @ height) coordinates, the leaves at the positions given, so that any plotter of lines draws it along any axis.

## Usage

1. `MRHeatmapPlot>>clusterRows` and `clusterColumns` create me on its rows or columns and reorder them by my `leafOrder`.
2. `MRClusterMap` asks me the links of the dendrograms drawn beside the heatmap.
3. I am immutable once created.
"
Class {
	#name : 'MRHierarchicalClustering',
	#superclass : 'Object',
	#instVars : [
		'vectors',
		'merges',
		'leafOrder'
	],
	#category : 'Miroplo-Heatmap',
	#package : 'Miroplo',
	#tag : 'Heatmap'
}

{ #category : 'instances' }
MRHierarchicalClustering class >> instanceFourPoints [
	"Two pairs of close points on a line: the pairs merge first."

	<sampleInstance>
	^ self of: #( #( 0 ) #( 10 ) #( 1 ) #( 11 ) )
]

{ #category : 'instance creation' }
MRHierarchicalClustering class >> of: someVectors [
	"Answer the clustering of someVectors, collections of numbers of the same size."

	someVectors isEmpty ifTrue: [ ^ self error: 'A clustering needs at least one vector' ].
	^ self new
		  setVectors: someVectors;
		  yourself
]

{ #category : 'private' }
MRHierarchicalClustering >> cluster [
	"Merge the two closest clusters until one is left, with average linkage, and compute the leaf order."

	| distances members active next |
	distances := Dictionary new.
	members := Dictionary new.
	1 to: vectors size do: [ :i |
		members at: i put: { i }.
		1 to: i - 1 do: [ :j | distances at: j @ i put: (self distanceFrom: (vectors at: j) to: (vectors at: i)) ] ].
	active := (1 to: vectors size) asOrderedCollection.
	merges := OrderedCollection new.
	next := vectors size.
	[ active size > 1 ] whileTrue: [
		| best bestKey |
		best := Float infinity.
		active do: [ :a |
			active do: [ :b |
				(a < b and: [ (distances at: a @ b) < best ]) ifTrue: [
					best := distances at: a @ b.
					bestKey := a @ b ] ] ].
		next := next + 1.
		members at: next put: (members at: bestKey x) , (members at: bestKey y).
		active
			remove: bestKey x;
			remove: bestKey y.
		active do: [ :other |
			| sizeX sizeY |
			sizeX := (members at: bestKey x) size.
			sizeY := (members at: bestKey y) size.
			distances at: other @ next put: sizeX * (self distanceBetween: other and: bestKey x in: distances)
				+ (sizeY * (self distanceBetween: other and: bestKey y in: distances)) / (sizeX + sizeY) ].
		active add: next.
		merges add: {
			bestKey x.
			bestKey y.
			best } ].
	merges := merges asArray.
	leafOrder := vectors size = 1
		             ifTrue: [ #( 1 ) ]
		             ifFalse: [ (members at: next) asArray ]
]

{ #category : 'private' }
MRHierarchicalClustering >> distanceBetween: aCluster and: anotherCluster in: someDistances [

	^ someDistances at: (aCluster min: anotherCluster) @ (aCluster max: anotherCluster)
]

{ #category : 'private' }
MRHierarchicalClustering >> distanceFrom: aVector to: anotherVector [
	"Answer the Euclidean distance between two vectors, ignoring the components missing (nil) in either."

	| sum |
	sum := 0.
	aVector with: anotherVector do: [ :a :b | (a isNotNil and: [ b isNotNil ]) ifTrue: [ sum := sum + (a - b) squared ] ].
	^ sum sqrt
]

{ #category : 'accessing' }
MRHierarchicalClustering >> heightOf: aCluster [
	"Answer the height at which aCluster was made, 0 for a vector."

	aCluster <= vectors size ifTrue: [ ^ 0 ].
	^ (merges at: aCluster - vectors size) third
]

{ #category : 'accessing' }
MRHierarchicalClustering >> leafOrder [
	"Answer the indexes of my vectors in the order of the leaves of my dendrogram."

	^ leafOrder
]

{ #category : 'accessing' }
MRHierarchicalClustering >> linksAt: somePositions [
	"Answer the links of my dendrogram, one per merge, as polylines of (position @ height) points: from the first cluster up to the height of the merge, across, down to the second one. somePositions gives the position of each leaf, in the order of my leaf order; a cluster is midway between its two."

	| positions |
	positions := Dictionary new.
	leafOrder withIndexDo: [ :leaf :index | positions at: leaf put: (somePositions at: index) ].
	^ merges withIndexCollect: [ :merge :index |
		  | first second |
		  first := positions at: merge first.
		  second := positions at: merge second.
		  positions at: vectors size + index put: first + second / 2.
		  {
			  (first @ (self heightOf: merge first)).
			  (first @ merge third).
			  (second @ merge third).
			  (second @ (self heightOf: merge second)) } ]
]

{ #category : 'accessing' }
MRHierarchicalClustering >> merges [
	"Answer my merges, in order: each is { first cluster. second cluster. height }, the vectors being the clusters 1 to n and the k-th merge making the cluster n + k."

	^ merges
]

{ #category : 'initialization' }
MRHierarchicalClustering >> setVectors: someVectors [

	vectors := someVectors asArray collect: [ :each | each asArray ].
	self cluster
]

{ #category : 'accessing' }
MRHierarchicalClustering >> size [
	"Answer the number of my vectors."

	^ vectors size
]
