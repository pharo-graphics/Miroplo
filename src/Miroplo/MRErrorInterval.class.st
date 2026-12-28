"
I am the interval a point plot draws around the mean of the observations of a category: the mean plus or minus `scale` times a spread, which each subclass defines (`spreadOf:`).

## Examples

```
MRErrorInterval instanceOneSpread
```

## Design Rationale

- Seaborn passes its error bars as strings (`errorbar='sd'`, `('ci', 95)`); I am an object instead, so that each kind computes its own spread and new kinds (a bootstrap interval, percentiles) can be added as subclasses.
- `MRStandardDeviationInterval` shows how the observations spread, `MRStandardErrorInterval` how precisely their mean is known, and `MRConfidenceInterval`, a standard error interval whose scale comes from a confidence level, where the mean lies with that confidence.
- The confidence interval uses the normal law, not Student's t nor a bootstrap as seaborn does: the intervals are slightly narrower for small samples.

## Usage

1. `MRDotIntervalPlot` holds one (`errorInterval:`, `showConfidenceIntervals`, `showStandardDeviations`, `showStandardErrors`), a 95% confidence interval by default.
2. `MRDotIntervalSeries>>summarizeBy:` sends me `meanOf:` and `lowAndHighOf:` for each category of a series built from observations (`MRDotIntervalPlot>>addSeries:samples:`).
3. I am mutable but hold no observations: one instance serves any number of series.
"
Class {
	#name : 'MRErrorInterval',
	#superclass : 'Object',
	#instVars : [
		'scale'
	],
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'instances' }
MRErrorInterval class >> instanceOneSpread [

	<sampleInstance>
	^ MRStandardDeviationInterval new
]

{ #category : 'instance creation' }
MRErrorInterval class >> scale: aNumber [
	"Answer an interval extending aNumber spreads on each side of the mean."

	^ self new
		  scale: aNumber;
		  yourself
]

{ #category : 'initialization' }
MRErrorInterval >> initialize [

	super initialize.
	scale := 1
]

{ #category : 'computing' }
MRErrorInterval >> lowAndHighOf: aSample [
	"Answer the low and the high end of my interval around the mean of aSample, a non empty collection of numbers."

	| mean half |
	mean := self meanOf: aSample.
	half := scale * (self spreadOf: aSample).
	^ {
		  (mean - half).
		  (mean + half) }
]

{ #category : 'computing' }
MRErrorInterval >> meanOf: aSample [
	"Answer the mean of aSample, a collection of numbers."

	^ (aSample inject: 0 into: [ :sum :each | sum + each ]) / aSample size
]

{ #category : 'accessing' }
MRErrorInterval >> scale [

	^ scale
]

{ #category : 'accessing' }
MRErrorInterval >> scale: aNumber [
	"Set how many spreads (see spreadOf:) the interval extends on each side of the mean."

	scale := aNumber
]

{ #category : 'computing' }
MRErrorInterval >> spreadOf: aSample [
	"Answer the unit of the half width of my interval around the mean of aSample."

	^ self subclassResponsibility
]

{ #category : 'computing' }
MRErrorInterval >> standardDeviationOf: aSample [
	"Answer the sample standard deviation of aSample, 0 for fewer than two numbers."

	| mean |
	aSample size < 2 ifTrue: [ ^ 0 ].
	mean := self meanOf: aSample.
	^ ((aSample inject: 0 into: [ :sum :each | sum + (each - mean) squared ]) / (aSample size - 1)) sqrt
]
