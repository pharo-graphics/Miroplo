"
I am the summary of one dataset that a `MRViolinPlot` draws: its Gaussian kernel density estimate (`densities`) at `coordinates` evenly spaced from its `minimum` to its `maximum`, its `mean`, its `median` and the `quantiles` asked for.

## Examples

```
MRViolinStatistics instanceTwoGroups
```

## Design Rationale

- The densities and the rules of their bandwidth are the ones of `MRKernelDensity`.
- Quantiles interpolate linearly between the two closest sorted values, as the quartiles of a box plot do (`MRBoxStatistics class>>percentile:of:`).

## Usage

1. `MRViolinPlot>>compute` creates one instance per dataset with `of:points:bandwidth:quantiles:`, each time the violins change.
2. `MRViolinPlot` reads it to build the body and the lines of a violin; `MRViolinPlot>>statistics` answers them.

Instances are not changed after their creation.

## Invariants and Assumptions

- The values hold at least two different numbers: equal values have no deviation, and creation raises an error.
"
Class {
	#name : 'MRViolinStatistics',
	#superclass : 'Object',
	#instVars : [
		'kernelDensity',
		'coordinates',
		'densities',
		'mean',
		'median',
		'minimum',
		'maximum',
		'quantiles',
		'boxStatistics'
	],
	#category : 'Miroplo-Violin',
	#package : 'Miroplo',
	#tag : 'Violin'
}

{ #category : 'instances' }
MRViolinStatistics class >> instanceTwoGroups [
	"Answer the statistics of values gathered in two groups, around 1 and around 5, estimated at 50 points with Scott's rule."

	<sampleInstance>
	^ self
		  of: #( 0.5 1 1 1.5 2 4 4.5 5 5 5.5 6 )
		  points: 50
		  bandwidth: MRScottBandwidth new
		  quantiles: #( 0.25 0.75 )
]

{ #category : 'instance creation' }
MRViolinStatistics class >> of: aCollectionOfNumbers points: anInteger bandwidth: aBandwidth quantiles: aCollectionOfFractions [
	"Answer the statistics of a violin whose density stops at the extreme values (see `of:points:bandwidth:quantiles:cut:`)."

	^ self
		  of: aCollectionOfNumbers
		  points: anInteger
		  bandwidth: aBandwidth
		  quantiles: aCollectionOfFractions
		  cut: 0
]

{ #category : 'instance creation' }
MRViolinStatistics class >> of: aCollectionOfNumbers points: anInteger bandwidth: aBandwidth quantiles: aCollectionOfFractions cut: aNumber [
	"Answer the statistics of a violin: the kernel density estimate of aCollectionOfNumbers at anInteger points evenly spaced from its minimum to its maximum, extended on both sides by aNumber kernel widths, with aBandwidth (see `MRBandwidth`), and the quantiles at aCollectionOfFractions (between 0 and 1)."

	^ self new
		  setValues: aCollectionOfNumbers
		  points: anInteger
		  bandwidth: aBandwidth
		  quantiles: aCollectionOfFractions
		  cut: aNumber;
		  yourself
]

{ #category : 'accessing' }
MRViolinStatistics >> boxStatistics [
	"Answer the `MRBoxStatistics` of my values: the quartiles and whiskers of the inner box."

	^ boxStatistics
]

{ #category : 'accessing' }
MRViolinStatistics >> coordinates [

	^ coordinates
]

{ #category : 'accessing' }
MRViolinStatistics >> densities [

	^ densities
]

{ #category : 'accessing' }
MRViolinStatistics >> factor [
	"Answer by what the standard deviation is multiplied to get the width of the kernel."

	^ kernelDensity factor
]

{ #category : 'accessing' }
MRViolinStatistics >> maximum [

	^ maximum
]

{ #category : 'accessing' }
MRViolinStatistics >> mean [

	^ mean
]

{ #category : 'accessing' }
MRViolinStatistics >> median [

	^ median
]

{ #category : 'accessing' }
MRViolinStatistics >> minimum [

	^ minimum
]

{ #category : 'accessing' }
MRViolinStatistics >> quantiles [

	^ quantiles
]

{ #category : 'initialization' }
MRViolinStatistics >> setValues: aCollectionOfNumbers points: anInteger bandwidth: aBandwidth quantiles: aCollectionOfFractions [

	self setValues: aCollectionOfNumbers points: anInteger bandwidth: aBandwidth quantiles: aCollectionOfFractions cut: 0
]

{ #category : 'initialization' }
MRViolinStatistics >> setValues: aCollectionOfNumbers points: anInteger bandwidth: aBandwidth quantiles: aCollectionOfFractions cut: aNumber [

	| sorted margin |
	sorted := aCollectionOfNumbers asArray sorted.
	minimum := sorted first.
	maximum := sorted last.
	minimum = maximum ifTrue: [ ^ self error: 'A violin needs at least two different values' ].
	mean := sorted sum / sorted size.
	median := MRBoxStatistics percentile: 50 of: sorted.
	quantiles := aCollectionOfFractions asArray collect: [ :each | MRBoxStatistics percentile: each * 100 of: sorted ].
	boxStatistics := MRBoxStatistics of: sorted.
	kernelDensity := MRKernelDensity of: sorted bandwidth: aBandwidth.
	margin := aNumber * kernelDensity bandwidth.
	coordinates := MRPlotter linspaceFrom: minimum - margin to: maximum + margin count: anInteger.
	densities := coordinates collect: [ :each | kernelDensity densityAt: each ]
]
