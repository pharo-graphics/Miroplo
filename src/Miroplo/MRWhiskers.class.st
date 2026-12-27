"
I say how far the whiskers of a box reach: my subclasses answer the lowest and highest values the whiskers may reach for an `MRBoxStatistics`. `MRInterquartileWhiskers` reaches a factor of the interquartile range beyond the quartiles (1.5, Tukey, by default), `MRPercentileWhiskers` reaches two percentiles, and `MRExtremaWhiskers` reaches the extreme values, leaving no flier.

## Examples

```
MRInterquartileWhiskers instanceTukey.
MRPercentileWhiskers instanceFiveToNinetyFive.
MRExtremaWhiskers instanceExtrema
```

## Design Rationale

- One object per rule, instead of a number or a pair tested in the statistics, as `MRBandwidth` for densities.

## Usage

1. `MRBoxPlot` chooses one of us with `whiskersAtInterquartileRanges:`, `whiskersAtPercentiles:to:` or `whiskersAtExtrema`, and gives it to `MRBoxStatistics class>>of:whiskers:`.
2. `MRBoxStatistics` sends us `limitsIn:` and ends each whisker on the most extreme value within the limits.

We are immutable once created and can be shared.
"
Class {
	#name : 'MRWhiskers',
	#superclass : 'Object',
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'computing' }
MRWhiskers >> limitsIn: aBoxStatistics [
	"Answer the lowest and the highest values the whiskers of aBoxStatistics may reach."

	^ self subclassResponsibility
]
