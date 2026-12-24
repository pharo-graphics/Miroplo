"
I hold the edges of the bins themselves, so that bins can have different widths. `MRHistogram>>binEdges:` creates me with `edges:`, which refuses fewer than two edges or edges that do not increase.

See `MRHistogramBinning` for who uses me.

## Examples

```
MREdgeBinning instanceUnequalBins
```

## Design Rationale

- My edges depend neither on the values nor on the range, so `edgesFor:weights:range:` answers them as they are, and I accept weights.
"
Class {
	#name : 'MREdgeBinning',
	#superclass : 'MRHistogramBinning',
	#instVars : [
		'edges'
	],
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'instance creation' }
MREdgeBinning class >> edges: aCollection [
	"Answer a binning whose bins lie between the increasing edges of aCollection, possibly of different widths."

	^ self new
		  setEdges: aCollection;
		  yourself
]

{ #category : 'instances' }
MREdgeBinning class >> instanceUnequalBins [
	"Answer a binning of three bins of different widths."

	<sampleInstance>
	^ self edges: #( 0 1 5 100 )
]

{ #category : 'accessing' }
MREdgeBinning >> edges [

	^ edges
]

{ #category : 'computing' }
MREdgeBinning >> edgesFor: aCollectionOfValues weights: aCollectionOrNil range: aRangeOrNil [
	"Answer my edges: given explicitly, they depend neither on the values nor on the range, and accept weights."

	^ edges
]

{ #category : 'initialization' }
MREdgeBinning >> setEdges: aCollection [

	aCollection size < 2 ifTrue: [ ^ self error: 'At least two bin edges are needed' ].
	aCollection overlappingPairsDo: [ :a :b | a <= b ifFalse: [ ^ self error: 'Bin edges must increase monotonically' ] ].
	edges := aCollection asArray
]
