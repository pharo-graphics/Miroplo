"
I cut the values, or the range when one is given, into a fixed number of bins of equal width. I am the binning of a new histogram (10 bins), and `MRHistogramPlot>>binNumber:` creates me with `count:`, which refuses anything but a positive integer.

See `MRHistogramBinning` for who uses me.

## Examples

```
MREqualBinning instanceTenBins
```

## Invariants and Assumptions

- When all the values are equal and no range is given, my bins span 0.5 on each side of them, as numpy.
"
Class {
	#name : 'MREqualBinning',
	#superclass : 'MRHistogramBinning',
	#instVars : [
		'count'
	],
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'instance creation' }
MREqualBinning class >> count: anInteger [
	"Answer a binning cutting the values, or the range, into anInteger bins of equal width."

	^ self new
		  setCount: anInteger;
		  yourself
]

{ #category : 'instances' }
MREqualBinning class >> instanceTenBins [
	"Answer the binning of a new histogram: ten equal bins."

	<sampleInstance>
	^ self count: 10
]

{ #category : 'private - computing' }
MREqualBinning >> binCountFor: aCollectionOfValues from: aFirst to: aLast [
	"Answer my number of bins, whatever the values."

	^ count
]

{ #category : 'accessing' }
MREqualBinning >> count [

	^ count
]

{ #category : 'initialization' }
MREqualBinning >> setCount: anInteger [

	(anInteger isInteger and: [ anInteger > 0 ]) ifFalse: [ ^ self error: 'A number of bins is a positive integer' ].
	count := anInteger
]
