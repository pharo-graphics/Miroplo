"
I record one change of an `MRChartConfiguration`: a value given to an `MRParameter` on a target, `#chart`, `#plot` or the index of a part of the plot. I send it (`applyTo:`) and write its code (`code`).

## Examples

```
MRSettingChange instanceStackedBars
```

I am not changed once created: a new value replaces me by a new change.
"
Class {
	#name : 'MRSettingChange',
	#superclass : 'Object',
	#instVars : [
		'target',
		'parameter',
		'settingValue'
	],
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'instances' }
MRSettingChange class >> instanceStackedBars [

	<sampleInstance>
	^ self target: #plot parameter: (MRBarPlot parameters detect: [ :each | each name = #arrangement ]) value: #stacked
]

{ #category : 'instance creation' }
MRSettingChange class >> target: aTarget parameter: aParameter value: aValue [

	^ self new
		  initializeTarget: aTarget parameter: aParameter value: aValue;
		  yourself
]

{ #category : 'applying' }
MRSettingChange >> applyTo: anObject [

	parameter applyValue: settingValue to: anObject
]

{ #category : 'testing' }
MRSettingChange >> changes: aTarget parameter: aParameter [
	"Answer whether I set aParameter on aTarget."

	^ target = aTarget and: [ parameter name = aParameter name and: [ parameter describedClass = aParameter describedClass ] ]
]

{ #category : 'accessing' }
MRSettingChange >> code [

	^ parameter codeFor: settingValue
]

{ #category : 'initialization' }
MRSettingChange >> initializeTarget: aTarget parameter: aParameter value: aValue [

	target := aTarget.
	parameter := aParameter.
	settingValue := aValue
]

{ #category : 'accessing' }
MRSettingChange >> parameter [

	^ parameter
]

{ #category : 'printing' }
MRSettingChange >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: target;
		space;
		nextPutAll: self code;
		nextPut: $)
]

{ #category : 'accessing' }
MRSettingChange >> settingValue [
	"Answer the value given to my parameter."

	^ settingValue
]

{ #category : 'accessing' }
MRSettingChange >> target [
	"Answer #chart, #plot or the index of a part of the plot."

	^ target
]
