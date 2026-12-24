"
I label an `MRChart` axis with given words spread from end to end (see `MRAxisTicks`): the first at the low limit, the last at the high one, the others evenly between. I am created by `MRChart>>xTickLabels:` and `yTickLabels:`, for an ordered scale such as low, middle, high.

## Examples

```
MRSpreadTickLabels instanceLowMiddleHigh
```

## Usage

My places depend on the limits of the chart: when the limits are computed from the data, my labels move with them.
"
Class {
	#name : 'MRSpreadTickLabels',
	#superclass : 'MRAxisTicks',
	#instVars : [
		'labels'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRSpreadTickLabels class >> instanceLowMiddleHigh [

	<sampleInstance>
	^ self labels: #( 'low' 'middle' 'high' )
]

{ #category : 'instance creation' }
MRSpreadTickLabels class >> labels: aCollectionOfStrings [

	^ self new
		  initializeLabels: aCollectionOfStrings;
		  yourself
]

{ #category : 'initialization' }
MRSpreadTickLabels >> initializeLabels: aCollectionOfStrings [

	labels := aCollectionOfStrings asArray collect: [ :each | each asString ]
]

{ #category : 'ticks' }
MRSpreadTickLabels >> ticksOn: anAxis of: aChart [
	"Spread my labels from the low limit of anAxis to its high one: the first at the low limit, the last at the high one."

	| limits low step |
	limits := aChart limitsOn: anAxis.
	low := limits first.
	step := labels size > 1
		        ifTrue: [ limits last - low / (labels size - 1) ]
		        ifFalse: [ 0 ].
	^ labels withIndexCollect: [ :label :index | low + (index - 1 * step) -> label ]
]
