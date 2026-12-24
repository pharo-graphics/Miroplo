"
I am the default limits of an `MRChart` axis (see `MRAxisLimits`): they cover the plotters of the chart, as `MRChart>>automaticLimitsOn:` computes them.

## Examples

```
MRAutomaticLimits instanceAutomatic
```
"
Class {
	#name : 'MRAutomaticLimits',
	#superclass : 'MRAxisLimits',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRAutomaticLimits class >> instanceAutomatic [

	<sampleInstance>
	^ self new
]

{ #category : 'limits' }
MRAutomaticLimits >> limitsOn: anAxis of: aChart [
	"Answer limits covering the plotters of aChart."

	^ aChart automaticLimitsOn: anAxis
]
