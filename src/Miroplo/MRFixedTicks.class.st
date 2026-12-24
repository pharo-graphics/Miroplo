"
I put the ticks of an `MRChart` axis at given numbers, labeled with their values (see `MRAxisTicks`). I am created by `MRChart>>xTicks:` and `yTicks:`. I win over the ticks a plotter would place.

## Examples

```
MRFixedTicks instanceOneToSeven
```
"
Class {
	#name : 'MRFixedTicks',
	#superclass : 'MRAxisTicks',
	#instVars : [
		'locations'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRFixedTicks class >> instanceOneToSeven [

	<sampleInstance>
	^ self locations: (1 to: 7)
]

{ #category : 'instance creation' }
MRFixedTicks class >> locations: aCollectionOfNumbers [

	^ self new
		  initializeLocations: aCollectionOfNumbers;
		  yourself
]

{ #category : 'initialization' }
MRFixedTicks >> initializeLocations: aCollectionOfNumbers [

	locations := aCollectionOfNumbers asArray
]

{ #category : 'ticks' }
MRFixedTicks >> ticksOn: anAxis of: aChart [
	"Answer my locations, labeled with their values."

	^ locations with: (aChart defaultLabelsFor: locations on: anAxis) asArray collect: [ :location :label | location -> label ]
]
