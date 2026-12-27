"
I make the whiskers reach the smallest and the largest values, so that a box has no flier. See `MRWhiskers`.

## Examples

```
MRExtremaWhiskers instanceExtrema
```
"
Class {
	#name : 'MRExtremaWhiskers',
	#superclass : 'MRWhiskers',
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'instances' }
MRExtremaWhiskers class >> instanceExtrema [
	"Answer whiskers reaching the extreme values."

	<sampleInstance>
	^ self new
]

{ #category : 'computing' }
MRExtremaWhiskers >> limitsIn: aBoxStatistics [
	"Answer the smallest and the largest values of aBoxStatistics."

	^ {
		  aBoxStatistics values first.
		  aBoxStatistics values last }
]

{ #category : 'printing' }
MRExtremaWhiskers >> printOn: aStream [

	aStream << 'whiskers at extrema'
]
