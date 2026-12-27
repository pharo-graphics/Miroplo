"
I make the whiskers reach two percentiles of the values, `low` and `high` (between 0 and 100). See `MRWhiskers`.

## Examples

```
MRPercentileWhiskers instanceFiveToNinetyFive
```
"
Class {
	#name : 'MRPercentileWhiskers',
	#superclass : 'MRWhiskers',
	#instVars : [
		'low',
		'high'
	],
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'instance creation' }
MRPercentileWhiskers class >> from: aLowPercentile to: aHighPercentile [
	"Answer whiskers reaching the percentiles aLowPercentile and aHighPercentile, between 0 and 100."

	^ self new
		  setLow: aLowPercentile high: aHighPercentile;
		  yourself
]

{ #category : 'instances' }
MRPercentileWhiskers class >> instanceFiveToNinetyFive [
	"Answer whiskers reaching the 5th and the 95th percentiles."

	<sampleInstance>
	^ self from: 5 to: 95
]

{ #category : 'accessing' }
MRPercentileWhiskers >> high [

	^ high
]

{ #category : 'computing' }
MRPercentileWhiskers >> limitsIn: aBoxStatistics [
	"Answer my two percentiles of the values of aBoxStatistics."

	^ {
		  (aBoxStatistics percentile: low).
		  (aBoxStatistics percentile: high) }
]

{ #category : 'accessing' }
MRPercentileWhiskers >> low [

	^ low
]

{ #category : 'printing' }
MRPercentileWhiskers >> printOn: aStream [

	aStream << 'whiskers at percentiles '.
	aStream print: low.
	aStream << ' to '.
	aStream print: high
]

{ #category : 'initialization' }
MRPercentileWhiskers >> setLow: aLowPercentile high: aHighPercentile [

	low := aLowPercentile.
	high := aHighPercentile
]
