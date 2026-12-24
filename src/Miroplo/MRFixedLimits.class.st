"
I hold the given limits of an `MRChart` axis (see `MRAxisLimits`), created by `MRChart>>xLimits:` and `yLimits:`. The first number is at the low end of the axis, so a higher first number turns the axis around.

## Examples

```
MRFixedLimits instanceZeroToEight
```
"
Class {
	#name : 'MRFixedLimits',
	#superclass : 'MRAxisLimits',
	#instVars : [
		'limits'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRFixedLimits class >> instanceZeroToEight [

	<sampleInstance>
	^ self limits: #( 0 8 )
]

{ #category : 'instance creation' }
MRFixedLimits class >> limits: aCollectionOfNumbers [
	"Answer limits from the first number of aCollectionOfNumbers to its last."

	aCollectionOfNumbers size = 2 ifFalse: [ ^ self error: 'Limits are two numbers: the low then the high one' ].
	^ self new
		  initializeLimits: aCollectionOfNumbers;
		  yourself
]

{ #category : 'initialization' }
MRFixedLimits >> initializeLimits: aCollectionOfNumbers [

	limits := aCollectionOfNumbers asArray
]

{ #category : 'limits' }
MRFixedLimits >> limitsOn: anAxis of: aChart [

	^ limits
]
