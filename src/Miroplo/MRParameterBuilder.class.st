"
I collect the parameters a class describes in its class-side `parametersOn:` (see `TMRDescribed`). Each message (`number:`, `boolean:`, `choice:`, `color:`, `string:`) creates an `MRParameter` of that kind for the class, records it and answers it to be configured. `parameters` answers them in order.

## Examples

```
MRParameterBuilder instanceForBars
```
"
Class {
	#name : 'MRParameterBuilder',
	#superclass : 'Object',
	#instVars : [
		'parameters',
		'describedClass'
	],
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'instance creation' }
MRParameterBuilder class >> for: aClass [

	^ self new
		  initializeFor: aClass;
		  yourself
]

{ #category : 'instances' }
MRParameterBuilder class >> instanceForBars [

	<sampleInstance>
	| builder |
	builder := self for: MRBarPlot.
	MRBarPlot parametersOn: builder.
	^ builder
]

{ #category : 'private' }
MRParameterBuilder >> add: aSymbol named: aName [

	| parameter |
	parameter := MRParameter kind: aSymbol name: aName for: describedClass.
	parameters add: parameter.
	^ parameter
]

{ #category : 'describing' }
MRParameterBuilder >> boolean: aName [

	^ self add: #boolean named: aName
]

{ #category : 'describing' }
MRParameterBuilder >> choice: aName [

	^ self add: #choice named: aName
]

{ #category : 'describing' }
MRParameterBuilder >> color: aName [

	^ self add: #color named: aName
]

{ #category : 'initialization' }
MRParameterBuilder >> initializeFor: aClass [

	describedClass := aClass.
	parameters := OrderedCollection new
]

{ #category : 'describing' }
MRParameterBuilder >> number: aName [

	^ self add: #number named: aName
]

{ #category : 'accessing' }
MRParameterBuilder >> parameters [

	^ parameters asArray
]

{ #category : 'describing' }
MRParameterBuilder >> string: aName [

	^ self add: #string named: aName
]
