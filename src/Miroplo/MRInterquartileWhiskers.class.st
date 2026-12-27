"
I make the whiskers reach `factor` interquartile ranges beyond the quartiles: 1.5 is Tukey's rule, the default of `MRBoxStatistics`. See `MRWhiskers`.

## Examples

```
MRInterquartileWhiskers instanceTukey
```
"
Class {
	#name : 'MRInterquartileWhiskers',
	#superclass : 'MRWhiskers',
	#instVars : [
		'factor'
	],
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'instance creation' }
MRInterquartileWhiskers class >> factor: aNumber [
	"Answer whiskers reaching aNumber interquartile ranges beyond the quartiles."

	^ self new
		  setFactor: aNumber;
		  yourself
]

{ #category : 'instances' }
MRInterquartileWhiskers class >> instanceTukey [
	"Answer the whiskers of Tukey: 1.5 interquartile ranges beyond the quartiles."

	<sampleInstance>
	^ self factor: 1.5
]

{ #category : 'accessing' }
MRInterquartileWhiskers >> factor [

	^ factor
]

{ #category : 'computing' }
MRInterquartileWhiskers >> limitsIn: aBoxStatistics [
	"Answer the quartiles of aBoxStatistics pushed outwards by my factor of its interquartile range."

	^ {
		  (aBoxStatistics q1 - (factor * aBoxStatistics iqr)).
		  (aBoxStatistics q3 + (factor * aBoxStatistics iqr)) }
]

{ #category : 'printing' }
MRInterquartileWhiskers >> printOn: aStream [

	aStream << 'whiskers at '.
	aStream print: factor.
	aStream << ' IQR'
]

{ #category : 'initialization' }
MRInterquartileWhiskers >> setFactor: aNumber [

	factor := aNumber
]
