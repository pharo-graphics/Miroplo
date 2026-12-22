"
I edit one `MRParameter` of one target (`#chart`, `#plot` or the index of a part) in the form of `MRStudioPresenter`: a label with the help of the parameter, next to an input fitting its kind: a number input, a check box, a drop list of the choices, a drop list of named colors after ""default"", or a text input.

`MRStudioPresenter>>newEditorOf:at:` creates me with `setParameter:target:value:` and tells me what to do with each new value (`whenValueChangedDo:`).

## Examples

```
MRParameterEditorPresenter instanceBarWidth
```
"
Class {
	#name : 'MRParameterEditorPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'parameter',
		'target',
		'label',
		'input',
		'changeBlock',
		'currentValue'
	],
	#category : 'Miroplo-Studio',
	#package : 'Miroplo-Studio'
}

{ #category : 'instances' }
MRParameterEditorPresenter class >> instanceBarWidth [

	<sampleInstance>
	^ self new
		  setParameter: (MRBarPlot parameters detect: [ :each | each name = #width: ]) target: #plot value: 0.8;
		  yourself
]

{ #category : 'private - inputs' }
MRParameterEditorPresenter >> booleanInput [

	^ self newCheckBox
		  state: currentValue;
		  whenChangedDo: [ :state | self valueChanged: state ];
		  yourself
]

{ #category : 'private - inputs' }
MRParameterEditorPresenter >> choiceInput [

	^ self newDropList
		  items: parameter shownValues;
		  display: [ :each | each asString ];
		  selectItem: currentValue;
		  whenSelectedItemChangedDo: [ :each | each ifNotNil: [ self valueChanged: each ] ];
		  yourself
]

{ #category : 'private - inputs' }
MRParameterEditorPresenter >> colorInput [
	"Offer the default (the palette, no outline...) then named colors."

	| colors |
	colors := (parameter shownValues , {
		           Color black.
		           Color red.
		           Color orange.
		           Color yellow.
		           Color green.
		           Color blue.
		           Color purple.
		           Color gray.
		           Color white }) asOrderedCollection removeDuplicates.
	^ self newDropList
		  items: { #default } , colors asArray;
		  display: [ :each |
			  each == #default
				  ifTrue: [ 'default' ]
				  ifFalse: [ each name ifNil: [ each printString ] ] ];
		  selectItem: (currentValue ifNil: [ #default ]);
		  whenSelectedItemChangedDo: [ :each |
			  each ifNotNil: [
				  self valueChanged: (each == #default
					   ifTrue: [ parameter default ]
					   ifFalse: [ each ]) ] ];
		  yourself
]

{ #category : 'accessing' }
MRParameterEditorPresenter >> currentValue [
	"Answer the value shown by my input."

	^ currentValue
]

{ #category : 'initialization' }
MRParameterEditorPresenter >> initialize [

	super initialize.
	changeBlock := [ :editor |  ]
]

{ #category : 'accessing' }
MRParameterEditorPresenter >> input [

	^ input
]

{ #category : 'private - inputs' }
MRParameterEditorPresenter >> inputFor: aKind [

	aKind = #number ifTrue: [ ^ self numberInput ].
	aKind = #boolean ifTrue: [ ^ self booleanInput ].
	aKind = #choice ifTrue: [ ^ self choiceInput ].
	aKind = #color ifTrue: [ ^ self colorInput ].
	^ self stringInput
]

{ #category : 'private - inputs' }
MRParameterEditorPresenter >> numberInput [

	| field |
	field := self newNumberInput.
	field beFloat.
	field climbRate: parameter step.
	parameter minimum asFloat isFinite ifTrue: [ field minimum: parameter minimum ].
	parameter maximum asFloat isFinite ifTrue: [ field maximum: parameter maximum ].
	field number: currentValue.
	field whenNumberChangedDo: [ :number | self valueChanged: number ].
	^ field
]

{ #category : 'accessing' }
MRParameterEditorPresenter >> parameter [

	^ parameter
]

{ #category : 'initialization' }
MRParameterEditorPresenter >> setParameter: aParameter target: aTarget value: aValue [
	"Edit aParameter of aTarget, showing aValue, with an input fitting the kind of aParameter."

	parameter := aParameter.
	target := aTarget.
	currentValue := aValue.
	label := self newLabel
		         label: aParameter label;
		         help: aParameter help;
		         yourself.
	input := self inputFor: aParameter kind.
	input help: aParameter help.
	self layout: (SpBoxLayout newLeftToRight
		 spacing: 6;
		 add: label width: 110;
		 add: input;
		 yourself)
]

{ #category : 'private - inputs' }
MRParameterEditorPresenter >> stringInput [

	^ self newTextInput
		  text: (currentValue ifNil: [ '' ]);
		  whenTextChangedDo: [ :text | self valueChanged: text asString ];
		  yourself
]

{ #category : 'accessing' }
MRParameterEditorPresenter >> target [
	"Answer #chart, #plot or the index of the part of the plot whose parameter I edit."

	^ target
]

{ #category : 'private' }
MRParameterEditorPresenter >> valueChanged: aValue [

	currentValue := aValue.
	changeBlock value: self
]

{ #category : 'events' }
MRParameterEditorPresenter >> whenValueChangedDo: aBlock [
	"Evaluate aBlock with me each time the user changes my value."

	changeBlock := aBlock
]
