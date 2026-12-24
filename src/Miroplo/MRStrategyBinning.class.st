"
I let a rule compute the bin width from the values, as numpy.histogram_bin_edges with a strategy name: #auto, #fd (Freedman-Diaconis), #doane, #scott, #rice, #sturges and #sqrt (`strategies`). The number of bins follows from that width, and the bins are then equal. `MRHistogram>>binStrategy:` creates me with `strategy:`, which refuses an unknown name.

See `MRHistogramBinning` for who uses me.

## Examples

```
MRStrategyBinning instanceSturges
```

## Design Rationale

- I refuse weights, as numpy does. The rules were derived for unweighted observations: with weights, the number of values and their spread depend on what the weights mean (counts of observations, or reliabilities), which the data does not say.
- A class-side table (`widthSelectors`) maps each name to the message computing its width, so that a name is checked when I am created and a new strategy is one entry and one method.

## Implementation Notes

- The width is computed from the values within the range only, and a width of 0 (fewer than two values, or all equal) gives one bin.
"
Class {
	#name : 'MRStrategyBinning',
	#superclass : 'MRHistogramBinning',
	#instVars : [
		'strategy'
	],
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'instances' }
MRStrategyBinning class >> instanceSturges [
	"Answer a binning whose number of bins follows the Sturges rule."

	<sampleInstance>
	^ self strategy: #sturges
]

{ #category : 'accessing' }
MRStrategyBinning class >> strategies [
	"Answer the names of the strategies, those of numpy.histogram_bin_edges."

	^ self widthSelectors keys
]

{ #category : 'instance creation' }
MRStrategyBinning class >> strategy: aSymbol [
	"Answer a binning whose bin width is computed by the strategy named aSymbol, one of my strategies."

	^ self new
		  setStrategy: aSymbol;
		  yourself
]

{ #category : 'private' }
MRStrategyBinning class >> widthSelectors [
	"Answer, for each strategy name, the message computing its bin width from the values."

	^ Dictionary newFrom: {
		  (#auto -> #autoWidth:).
		  (#fd -> #freedmanDiaconisWidth:).
		  (#doane -> #doaneWidth:).
		  (#scott -> #scottWidth:).
		  (#rice -> #riceWidth:).
		  (#sturges -> #sturgesWidth:).
		  (#sqrt -> #sqrtWidth:) }
]

{ #category : 'private - widths' }
MRStrategyBinning >> autoWidth: anArray [
	"Answer the smaller of the Freedman-Diaconis and Sturges widths, Sturges when Freedman-Diaconis gives 0, as numpy."

	| fd |
	fd := self freedmanDiaconisWidth: anArray.
	^ fd > 0
		  ifTrue: [ fd min: (self sturgesWidth: anArray) ]
		  ifFalse: [ self sturgesWidth: anArray ]
]

{ #category : 'private - computing' }
MRStrategyBinning >> binCountFor: aCollectionOfValues from: aFirst to: aLast [
	"Answer the number of bins of the width my strategy computes from the values between aFirst and aLast, one bin when that width is 0."

	| width |
	width := self binWidthFor: (aCollectionOfValues select: [ :each | each between: aFirst and: aLast ]) asArray.
	width > 0 ifFalse: [ ^ 1 ].
	^ (aLast - aFirst / width) ceiling max: 1
]

{ #category : 'private - computing' }
MRStrategyBinning >> binWidthFor: anArray [
	"Answer the bin width my strategy computes for the values passed in anArray. A width of 0 means one bin.
	Just a reminder:
		given some edges, the binwidth is the distance between edges
		  	edges     #(0  1  5  100)
  			binWidths #(1  4  95) "

	anArray size < 2 ifTrue: [ ^ 0 ].
	^ self perform: (self class widthSelectors at: strategy) with: anArray
]

{ #category : 'private - widths' }
MRStrategyBinning >> doaneWidth: anArray [
	"Answer the Doane width, Sturges corrected by the skewness of the data."

	| n sigma mean skewness skewnessDeviation |
	n := anArray size.
	n > 2 ifFalse: [ ^ 0 ].
	sigma := self standardDeviation: anArray.
	sigma > 0 ifFalse: [ ^ 0 ].
	mean := (anArray inject: 0 into: [ :sum :each | sum + each ]) / n.
	skewness := (anArray inject: 0 into: [ :sum :each | sum + ((each - mean) / sigma raisedTo: 3) ]) / n.
	skewnessDeviation := (6 * (n - 2) / ((n + 1) * (n + 3))) sqrt.
	^ (self peakToPeak: anArray) / (1 + (n log: 2) + ((1 + (skewness abs / skewnessDeviation)) log: 2))
]

{ #category : 'computing' }
MRStrategyBinning >> edgesFor: aCollectionOfValues weights: aCollectionOrNil range: aRangeOrNil [
	"Refuse weights, as numpy: my strategy computes the bin width from statistics of the values that do not take weights into account."

	aCollectionOrNil ifNotNil: [ ^ self error: 'Automated estimation of the number of bins is not supported for weighted data' ].
	^ super edgesFor: aCollectionOfValues weights: aCollectionOrNil range: aRangeOrNil
]

{ #category : 'private - widths' }
MRStrategyBinning >> freedmanDiaconisWidth: anArray [

	^ 2 * ((self percentile: 75 of: anArray) - (self percentile: 25 of: anArray)) * (anArray size raisedTo: -1 / 3)
]

{ #category : 'private - statistics' }
MRStrategyBinning >> peakToPeak: anArray [

	^ anArray max - anArray min
]

{ #category : 'private - statistics' }
MRStrategyBinning >> percentile: aPercent of: anArray [
	"Answer the percentile with linear interpolation between the closest values, as numpy.percentile."

	| sorted position low fraction |
	sorted := anArray asArray sorted.
	position := aPercent / 100 * (sorted size - 1) + 1.
	low := position floor.
	fraction := position - low.
	low >= sorted size ifTrue: [ ^ sorted last ].
	^ (sorted at: low) + (fraction * ((sorted at: low + 1) - (sorted at: low)))
]

{ #category : 'private - widths' }
MRStrategyBinning >> riceWidth: anArray [

	^ (self peakToPeak: anArray) / (2 * (anArray size raisedTo: 1 / 3))
]

{ #category : 'private - widths' }
MRStrategyBinning >> scottWidth: anArray [

	^ (24 * Float pi sqrt / anArray size raisedTo: 1 / 3) * (self standardDeviation: anArray)
]

{ #category : 'initialization' }
MRStrategyBinning >> setStrategy: aSymbol [

	(self class widthSelectors includesKey: aSymbol) ifFalse: [ ^ self error: 'Unknown bin strategy: ' , aSymbol printString ].
	strategy := aSymbol
]

{ #category : 'private - widths' }
MRStrategyBinning >> sqrtWidth: anArray [

	^ (self peakToPeak: anArray) / anArray size sqrt
]

{ #category : 'private - statistics' }
MRStrategyBinning >> standardDeviation: anArray [
	"Answer the population standard deviation, as numpy.std."

	| mean |
	mean := (anArray inject: 0 into: [ :sum :each | sum + each ]) / anArray size.
	^ ((anArray inject: 0 into: [ :sum :each | sum + (each - mean) squared ]) / anArray size) sqrt
]

{ #category : 'accessing' }
MRStrategyBinning >> strategy [

	^ strategy
]

{ #category : 'private - widths' }
MRStrategyBinning >> sturgesWidth: anArray [

	^ (self peakToPeak: anArray) / ((anArray size log: 2) + 1)
]
