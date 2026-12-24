"
I choose the bins of a `MRHistogram`: I answer their edges for the values of its datasets. 
I am abstract; each of my subclasses is one way to choose the bins, set by one message of the histogram:

- `MREqualBinning`, a number of equal bins (`MRHistogram>>binNumber:`);
- `MREdgeBinning`, the edges themselves (`MRHistogram>>binEdges:`);
- `MRStrategyBinning`, a rule computing the bin width from the values (`MRHistogram>>binStrategy:`).

My class side counts the values in the bins (`countsOf:weights:in:`) and turns counts into densities (`density:in:`).

## Examples

```
MREqualBinning instanceTenBins.
MREdgeBinning instanceUnequalBins.
MRStrategyBinning instanceSturges
```

## Design Rationale

- One subclass per way of choosing the bins, rather than one `bins` slot holding a number, a collection or a symbol: no method has to find out what it holds, each subclass checks its value when it is created, and the rules that only apply to one case stay in that subclass (only a strategy refuses weights, only edges ignore the range).
- Equal bins and strategies share the computation of the edges (`edgesFor:weights:range:`): they only differ in the number of bins (`binCountFor:from:to:`). Explicit edges override it.

## Usage

1. `MRHistogram>>initialize` creates a `MREqualBinning` of 10 bins; `MRHistogram>>binNumber:`, `binEdges:` and `binStrategy:` replace it with a new instance of one of my subclasses.
2. `MRHistogram>>compute` sends me `edgesFor:weights:range:` with all the values of its datasets, its weights and its range, then uses my class-side `countsOf:weights:in:` and `density:in:` for each dataset. `MRStairs` also uses `countsOf:weights:in:`.

- My instances are immutable: they hold only how to choose the bins, never a result, so one instance computes the edges of any values.

## Invariants and Assumptions

- Every bin is half-open except the last one, which is closed; values outside the edges are not counted.
- The weights given to `edgesFor:weights:range:` and `countsOf:weights:in:` are a `MRWeights`, never nil; the range may be nil, for bins over the values.
"
Class {
	#name : 'MRHistogramBinning',
	#superclass : 'Object',
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'counting' }
MRHistogramBinning class >> binIndexOf: aValue in: anArrayOfEdges [
	"Answer the index of the bin holding aValue, which is between the first and the last edge: a binary search for the last edge not after aValue, the last edge belonging to the last bin."

	| low high |
	low := 1.
	high := anArrayOfEdges size.
	[ high - low > 1 ] whileTrue: [
		| middle |
		middle := low + high // 2.
		(anArrayOfEdges at: middle) <= aValue
			ifTrue: [ low := middle ]
			ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'counting' }
MRHistogramBinning class >> countsOf: aCollectionOfValues weights: someWeights in: anArrayOfEdges [
	"Answer the sum of the weights (a `MRWeights`) of the values in each bin, the number of values when each counts for 1, as numpy.histogram: every bin is half-open except the last one, which is closed. Values outside the edges are ignored."

	| counts |
	counts := Array new: anArrayOfEdges size - 1 withAll: 0.
	aCollectionOfValues withIndexDo: [ :each :index |
		(each between: anArrayOfEdges first and: anArrayOfEdges last) ifTrue: [
			| bin |
			bin := self binIndexOf: each in: anArrayOfEdges.
			counts at: bin put: (counts at: bin) + (someWeights weightAt: index) ] ].
	^ counts
]

{ #category : 'counting' }
MRHistogramBinning class >> density: anArrayOfCounts in: anArrayOfEdges [
	"Answer the counts divided by their total and by the width of their bin, so that the area of the histogram is 1, as numpy.histogram with density=True."

	| total |
	total := anArrayOfCounts inject: 0 into: [ :sum :each | sum + each ].
	total = 0 ifTrue: [ ^ anArrayOfCounts collect: [ :each | 0 ] ].
	^ anArrayOfCounts withIndexCollect: [ :each :index |
		  each / total / ((anArrayOfEdges at: index + 1) - (anArrayOfEdges at: index)) ]
]

{ #category : 'private - computing' }
MRHistogramBinning >> binCountFor: aCollectionOfValues from: aFirst to: aLast [
	"Answer the number of equal bins between aFirst and aLast."

	^ self subclassResponsibility
]

{ #category : 'computing' }
MRHistogramBinning >> edgesFor: aCollectionOfValues [
	"Answer the bin edges of unweighted values, over the values themselves."

	^ self edgesFor: aCollectionOfValues weights: MRNoWeights new range: nil
]

{ #category : 'computing' }
MRHistogramBinning >> edgesFor: aCollectionOfValues weights: someWeights range: aRangeOrNil [
	"Answer the bin edges for aCollectionOfValues weighed by someWeights (a `MRWeights`), as numpy.histogram_bin_edges: equal bins between the first and last value of aRangeOrNil, or over the values without range, their number given by my subclass."

	| limits |
	limits := self limitsFor: aCollectionOfValues range: aRangeOrNil.
	^ self edgesFrom: limits first to: limits last count: (self binCountFor: aCollectionOfValues from: limits first to: limits last)
]

{ #category : 'private' }
MRHistogramBinning >> edgesFrom: aFirst to: aLast count: anInteger [

	^ (0 to: anInteger) collect: [ :index |
		  index = anInteger
			  ifTrue: [ aLast ]
			  ifFalse: [ aFirst + (index * (aLast - aFirst) / anInteger) ] ]
]

{ #category : 'private - computing' }
MRHistogramBinning >> limitsFor: aCollectionOfValues range: aRangeOrNil [
	"Answer the first and last edges: aRangeOrNil, or the smallest and largest values (0 and 1 without values), widened by 0.5 on each side when they are equal."

	| limits |
	limits := aRangeOrNil ifNil: [
		          aCollectionOfValues ifEmpty: [ #( 0 1 ) ] ifNotEmpty: [
			          {
				          aCollectionOfValues min.
				          aCollectionOfValues max } ] ].
	limits first = limits last ifTrue: [
		^ {
			  (limits first - 0.5).
			  (limits last + 0.5) } ].
	^ {
		  limits first.
		  limits last }
]
