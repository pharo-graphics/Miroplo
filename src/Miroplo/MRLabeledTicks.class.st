"
I put the ticks of an `MRChart` axis at given numbers, each with its own label (see `MRAxisTicks`). I am created by `MRChart>>xTicks:labels:` and `yTicks:labels:`, which check that there is one label per number.

## Examples

```
MRLabeledTicks instanceLowMiddleHigh
```
"
Class {
	#name : 'MRLabeledTicks',
	#superclass : 'MRAxisTicks',
	#instVars : [
		'locations',
		'labels'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRLabeledTicks class >> instanceLowMiddleHigh [

	<sampleInstance>
	^ self locations: #( 0 5 10 ) labels: #( 'low' 'middle' 'high' )
]

{ #category : 'instance creation' }
MRLabeledTicks class >> locations: aCollectionOfNumbers labels: aCollectionOfStrings [
	"Answer ticks at aCollectionOfNumbers, labeled by aCollectionOfStrings in the same order."

	aCollectionOfNumbers size = aCollectionOfStrings size ifFalse: [ ^ self error: 'There must be one label per tick location' ].
	^ self new
		  initializeLocations: aCollectionOfNumbers labels: aCollectionOfStrings;
		  yourself
]

{ #category : 'initialization' }
MRLabeledTicks >> initializeLocations: aCollectionOfNumbers labels: aCollectionOfStrings [

	locations := aCollectionOfNumbers asArray.
	labels := aCollectionOfStrings asArray collect: [ :each | each asString ]
]

{ #category : 'ticks' }
MRLabeledTicks >> ticksOn: anAxis of: aChart [
	"Answer my locations, each with its label."

	^ locations with: labels collect: [ :location :label | location -> label ]
]
