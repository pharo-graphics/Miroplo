"
I am the summary of one dataset that a box plot draws: the quartiles (`q1`, `median`, `q3`), the `mean`, the whisker ends (`whiskerLow`, `whiskerHigh`), the `fliers` beyond them, and the confidence interval of the median used by notches (`confidenceLow`, `confidenceHigh`).

## Examples

```
MRBoxStatistics instanceWithOutlier
```

## Design Rationale

- Percentiles use linear interpolation between the closest ranks (`percentile:of:`), the numpy default.
- Whiskers are given as a factor of the interquartile range (1.5 by default) or a pair of percentiles. A whisker ends on the most extreme datum within its limit, not on the limit; with no datum there, it stays on the quartile.
- The notch is the median plus or minus 1.57 interquartile ranges divided by the square root of the size.

## Usage

1. `MRBoxPlot>>compute` creates me with `of:whiskers:`, once per dataset, at each rebuild of the box plot.
2. `MRBoxPlot` reads my values to place its parts; `MRBoxPlot>>statistics` hands me to its users, for instance to show the numbers of a clicked box.

- I am computed once when created and never change afterwards.

## Invariants and Assumptions

- I keep my values sorted. `whiskerLow <= q1 <= median <= q3 <= whiskerHigh`, and every flier is outside the whiskers.
- A dataset without any value is rejected with an error.
"
Class {
	#name : 'MRBoxStatistics',
	#superclass : 'Object',
	#instVars : [
		'values',
		'median',
		'q1',
		'q3',
		'whiskerLow',
		'whiskerHigh',
		'fliers',
		'mean',
		'confidenceLow',
		'confidenceHigh'
	],
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'computing' }
MRBoxStatistics class >> defaultWhiskers [
	"Answer the whiskers of Tukey, 1.5 interquartile ranges beyond the quartiles."

	^ MRInterquartileWhiskers factor: 1.5
]

{ #category : 'instances' }
MRBoxStatistics class >> instanceWithOutlier [
	"Answer the statistics of 1 to 9 and an outlier, 100, beyond the upper whisker."

	<sampleInstance>
	^ self of: #( 1 2 3 4 5 6 7 8 9 100 )
]

{ #category : 'instance creation' }
MRBoxStatistics class >> of: aCollectionOfNumbers [
	"Answer the statistics of a box plot of aCollectionOfNumbers, with whiskers reaching 1.5 times the interquartile range (Tukey)."

	^ self of: aCollectionOfNumbers whiskers: self defaultWhiskers
]

{ #category : 'instance creation' }
MRBoxStatistics class >> of: aCollectionOfNumbers whiskers: aWhiskers [
	"Answer the statistics of a box plot of aCollectionOfNumbers, whose whiskers reach as far as aWhiskers says (an `MRWhiskers`)."

	aCollectionOfNumbers isEmpty ifTrue: [ ^ self error: 'A box plot needs at least one value' ].
	^ self new
		  setValues: aCollectionOfNumbers asArray sorted whiskers: aWhiskers;
		  yourself
]

{ #category : 'computing' }
MRBoxStatistics class >> percentile: aNumber of: aSortedArray [
	"Answer the aNumber-th percentile of aSortedArray, interpolating linearly between its two closest ranks, as numpy percentile."

	| rank low fraction |
	rank := aNumber / 100 * (aSortedArray size - 1).
	low := rank floor.
	fraction := rank - low.
	fraction isZero ifTrue: [ ^ aSortedArray at: low + 1 ].
	^ (aSortedArray at: low + 1) + (fraction * ((aSortedArray at: low + 2) - (aSortedArray at: low + 1)))
]

{ #category : 'letter values' }
MRBoxStatistics >> automaticLetterValueDepth [
	"Answer the number of letter values worth drawing for my values, Tukey's rule as seaborn: the depth at which about 8 values are left in each tail, at least 1."

	^ (values size log: 2) floor - 3 max: 1
]

{ #category : 'accessing' }
MRBoxStatistics >> confidenceHigh [

	^ confidenceHigh
]

{ #category : 'accessing' }
MRBoxStatistics >> confidenceLow [

	^ confidenceLow
]

{ #category : 'accessing' }
MRBoxStatistics >> fliers [

	^ fliers
]

{ #category : 'letter values' }
MRBoxStatistics >> fliersBeyondLetterValuesTo: aDepth [
	"Answer my values out of my deepest letter value, drawn as fliers by a letter-value plot."

	| outer |
	outer := (self letterValuesTo: aDepth) last.
	^ values select: [ :each | each < outer first or: [ each > outer last ] ]
]

{ #category : 'private - computing' }
MRBoxStatistics >> highestValueBelow: aLimit [
	"Answer the end of the upper whisker: my highest value up to aLimit, or the third quartile when there is none above it."

	^ values reversed detect: [ :each | each <= aLimit ] ifFound: [ :each | each max: q3 ] ifNone: [ q3 ]
]

{ #category : 'accessing' }
MRBoxStatistics >> iqr [
	"Answer the interquartile range, from the first to the third quartile."

	^ q3 - q1
]

{ #category : 'letter values' }
MRBoxStatistics >> letterValuesTo: aDepth [
	"Answer the letter values of my values down to aDepth, from the fourths (the quartiles) outwards: the k-th is the pair of the percentiles leaving 1/2^(k+1) of my values in each tail (Tukey's fourths, eighths, sixteenths...)."

	^ (1 to: aDepth) collect: [ :k |
		  | tail |
		  tail := 100 / (2 raisedTo: k + 1).
		  {
			  (self percentile: tail).
			  (self percentile: 100 - tail) } ]
]

{ #category : 'private - computing' }
MRBoxStatistics >> lowestValueAbove: aLimit [
	"Answer the end of the lower whisker: my lowest value from aLimit on, or the first quartile when there is none below it."

	^ values detect: [ :each | each >= aLimit ] ifFound: [ :each | each min: q1 ] ifNone: [ q1 ]
]

{ #category : 'accessing' }
MRBoxStatistics >> mean [

	^ mean
]

{ #category : 'accessing' }
MRBoxStatistics >> median [

	^ median
]

{ #category : 'accessing' }
MRBoxStatistics >> percentile: aNumber [
	"Answer the aNumber-th percentile of my values."

	^ self class percentile: aNumber of: values
]

{ #category : 'accessing' }
MRBoxStatistics >> q1 [

	^ q1
]

{ #category : 'accessing' }
MRBoxStatistics >> q3 [

	^ q3
]

{ #category : 'initialization' }
MRBoxStatistics >> setValues: aSortedArray whiskers: aWhiskers [

	| limits |
	values := aSortedArray.
	q1 := self percentile: 25.
	median := self percentile: 50.
	q3 := self percentile: 75.
	mean := values sum / values size.
	confidenceLow := median - (1.57 * self iqr / values size sqrt).
	confidenceHigh := median + (1.57 * self iqr / values size sqrt).
	limits := aWhiskers limitsIn: self.
	whiskerLow := self lowestValueAbove: limits first.
	whiskerHigh := self highestValueBelow: limits last.
	fliers := values select: [ :each | each < whiskerLow or: [ each > whiskerHigh ] ]
]

{ #category : 'accessing' }
MRBoxStatistics >> values [

	^ values
]

{ #category : 'accessing' }
MRBoxStatistics >> whiskerHigh [

	^ whiskerHigh
]

{ #category : 'accessing' }
MRBoxStatistics >> whiskerLow [

	^ whiskerLow
]
