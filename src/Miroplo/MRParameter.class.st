"
I describe one setting a user can change: its kind (`#number`, `#boolean`, `#choice`, `#color`, `#string`), the message that sets it, its label, default, range, help and the values shown in the documentation.

I am the Miroplo counterpart of `LmParameter` of Laymina, with chart kinds: colors, and choices whose values are unary messages (`#stacked` sends `beStacked`).

## Examples

```
MRParameter instanceBarWidth
```

## Design Rationale

- I apply a value by sending a message (`applyValue:to:`) and write it as code (`codeFor:`), and never read a value back: nothing needs a getter, and the `be…` messages stay as they are.
- The help defaults to the first comment of my setter, so that the documentation repeats the method comments instead of copying them.
- The shown values of a choice or a boolean are all its values; a number or a color shows those of `showing:`, and is not shown without them.

## Usage

1. A described class creates me through an `MRParameterBuilder` in its class-side `parametersOn:`, and configures me with `default:`, `option:send:`, `choices:`, `showing:`, `help:`...
2. `MRChartConfiguration` records my values in `MRSettingChange`s; `MRDocumentationGenerator` documents me; `MRParameterEditorPresenter` edits me.

I am not changed once described.

## Implementation Notes

- A color has no default (the palette gives it): my default is then unset, `defaultCode` answers a dash and the editor offers ""default"".
- A default without an option of its own (no legend) is never sent: `hasMessageFor:` answers false for it.
"
Class {
	#name : 'MRParameter',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'name',
		'label',
		'default',
		'minimum',
		'maximum',
		'options',
		'shownValues',
		'help',
		'baseExample',
		'describedClass',
		'step',
		'getter'
	],
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'instances' }
MRParameter class >> instanceBarWidth [

	<sampleInstance>
	^ MRBarPlot parameters detect: [ :each | each name = #width: ]
]

{ #category : 'instance creation' }
MRParameter class >> kind: aSymbol name: aName for: aClass [

	^ self new
		  initializeKind: aSymbol name: aName for: aClass;
		  yourself
]

{ #category : 'testing' }
MRParameter >> accepts: aValue [
	"Answer whether aValue is one I can take: one of my options when I have some, else a number or a color after my kind."

	options ifNotEmpty: [ ^ options anySatisfy: [ :each | each key = aValue ] ].
	kind = #number ifTrue: [ ^ aValue isNumber ].
	kind = #color ifTrue: [ ^ aValue isColor ].
	^ false
]

{ #category : 'applying' }
MRParameter >> applyValue: aValue to: anObject [
	"Send anObject the message giving it aValue."

	| selector |
	selector := self selectorFor: aValue.
	selector numArgs = 0
		ifTrue: [ anObject perform: selector ]
		ifFalse: [ anObject perform: selector with: aValue ]
]

{ #category : 'accessing' }
MRParameter >> baseExample [
	"Answer the class-side method marked <baseExample> on which my values are shown."

	^ baseExample
]

{ #category : 'describing' }
MRParameter >> baseExample: aCompiledMethod [
	"Show my values on this base example instead of the first one of my class, which does not suit me."

	baseExample := aCompiledMethod
]

{ #category : 'describing' }
MRParameter >> choices: aCollection [
	"Each value of aCollection is sent as the argument of my name, a keyword selector."

	aCollection do: [ :each | self option: each send: name ]
]

{ #category : 'applying' }
MRParameter >> codeFor: aValue [
	"Answer the source of the message giving aValue, as a user writes it."

	| selector |
	selector := self selectorFor: aValue.
	selector numArgs = 0 ifTrue: [ ^ selector asString ].
	^ selector , ' ' , (self codeOfValue: aValue)
]

{ #category : 'applying' }
MRParameter >> codeOfValue: aValue [
	"Answer the source of aValue: a named color by its name, the other values by their store string."

	(aValue isColor and: [ (Color respondsTo: aValue name) and: [ (Color perform: aValue name) = aValue ] ]) ifTrue: [
		^ 'Color ' , aValue name ].
	^ aValue storeString
]

{ #category : 'accessing' }
MRParameter >> default [

	^ default
]

{ #category : 'describing' }
MRParameter >> default: aValue [

	default := aValue
]

{ #category : 'accessing' }
MRParameter >> defaultCode [
	"Answer the source of my default value, or a dash when I have none (a color taken from the palette)."

	^ default ifNil: [ '-' ] ifNotNil: [ :value | self codeOfValue: value ]
]

{ #category : 'accessing' }
MRParameter >> describedClass [

	^ describedClass
]

{ #category : 'accessing' }
MRParameter >> fileNameOf: aValue [
	"Answer a name for a file showing aValue: a color by its name, a value printed as a message (such as MRMarker circle) by its last word, a number or a symbol by its digits or letters. A value with none, such as the string '^', is named by the codes of its characters."

	| text kept |
	text := (aValue isColor and: [ aValue name isNotNil ])
		        ifTrue: [ aValue name ]
		        ifFalse: [
			        aValue isString
				        ifTrue: [ aValue asString ]
				        ifFalse: [ (aValue printString substrings: ' ') last ] ].
	kept := text select: [ :each | each isAlphaNumeric or: [ each = $. ] ].
	^ kept ifEmpty: [
		  String streamContents: [ :stream |
			  text do: [ :each |
				  stream
					  nextPutAll: 'char';
					  print: each asInteger ] ] ]
]

{ #category : 'describing' }
MRParameter >> getter: aSelector [
	"Read my value on a plot, a chart or a part with aSelector, a getter, so that a tool starts from the value of its base example instead of my default."

	getter := aSelector
]

{ #category : 'testing' }
MRParameter >> hasMessageFor: aValue [
	"Answer whether a message gives aValue: a default without an option of its own, such as no legend, needs none."

	^ options isEmpty or: [ options anySatisfy: [ :each | each key = aValue ] ]
]

{ #category : 'accessing' }
MRParameter >> help [
	"Answer my help, or the first comment of my setter."

	help ifNotEmpty: [ ^ help ].
	^ (describedClass lookupSelector: name) ifNil: [ '' ] ifNotNil: [ :method | method comment ifNil: [ '' ] ]
]

{ #category : 'describing' }
MRParameter >> help: aString [

	help := aString
]

{ #category : 'initialization' }
MRParameter >> initializeKind: aSymbol name: aName for: aClass [

	kind := aSymbol.
	name := aName.
	describedClass := aClass.
	options := OrderedCollection new.
	shownValues := #(  ).
	help := ''.
	minimum := Float infinity negated.
	maximum := Float infinity.
	step := 1.
	baseExample := aClass defaultBaseExample
]

{ #category : 'testing' }
MRParameter >> isDefault: aValue [

	^ default = aValue
]

{ #category : 'accessing' }
MRParameter >> kind [

	^ kind
]

{ #category : 'accessing' }
MRParameter >> label [
	"Answer my label, or my name in words: #edgeColor: gives 'Edge color'."

	| words |
	label ifNotNil: [ ^ label ].
	words := (name asString copyWithout: $:) normalizeCamelCase asLowercase.
	^ words first asUppercase asString , words allButFirst
]

{ #category : 'describing' }
MRParameter >> label: aString [

	label := aString
]

{ #category : 'accessing' }
MRParameter >> maximum [

	^ maximum
]

{ #category : 'describing' }
MRParameter >> maximum: aNumber [

	maximum := aNumber
]

{ #category : 'accessing' }
MRParameter >> messageCode [
	"Answer the messages that set me: those of my options, or my name."

	options ifEmpty: [ ^ name asString ].
	^ ', ' join: (options collect: [ :each | each value asString ] as: Set) asSortedCollection
]

{ #category : 'accessing' }
MRParameter >> minimum [

	^ minimum
]

{ #category : 'describing' }
MRParameter >> minimum: aNumber [

	minimum := aNumber
]

{ #category : 'accessing' }
MRParameter >> name [

	^ name
]

{ #category : 'describing' }
MRParameter >> option: aValue send: aSelector [
	"Choosing aValue sends aSelector, unary, or with aValue as argument when it is a keyword."

	options add: aValue -> aSelector
]

{ #category : 'printing' }
MRParameter >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'applying' }
MRParameter >> selectorFor: aValue [

	options ifEmpty: [ ^ name ].
	^ (options detect: [ :each | each key = aValue ] ifNone: [
		   ^ self error: ('{1} has no option {2}' format: {
			      name.
			      aValue printString }) ]) value
]

{ #category : 'describing' }
MRParameter >> showing: aCollection [
	"Show me with these values in the documentation, a number or a color having no list of values of its own."

	shownValues := aCollection asArray
]

{ #category : 'accessing' }
MRParameter >> shownValues [
	"Answer the values shown in the documentation: both values of a boolean, all the values of a choice, the listed ones otherwise."

	kind = #boolean ifTrue: [ ^ #( false true ) ].
	options ifNotEmpty: [ ^ options collect: [ :each | each key ] as: Array ].
	^ shownValues
]

{ #category : 'accessing' }
MRParameter >> step [

	^ step
]

{ #category : 'describing' }
MRParameter >> step: aNumber [
	"Change my number by aNumber when it is increased or decreased by one step (1 by default)."

	step := aNumber
]

{ #category : 'applying' }
MRParameter >> valueOn: anObject [
	"Answer the value I take on anObject: the one my getter answers when I have one and it is one of my values, else my default."

	| value |
	getter ifNil: [ ^ default ].
	value := anObject perform: getter.
	^ (self accepts: value)
		  ifTrue: [ value ]
		  ifFalse: [ default ]
]
