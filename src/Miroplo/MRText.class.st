"
I am a text of a plot on one or several lines: each line break of my text starts a new line, centered under the previous one. A `MRChart` shows its title with me, so a title can be written on two lines.

## Examples

```
MRText instanceTwoLines
```

## Design Rationale

- `BlTextElement` draws a single line, so I show one `BlTextElement` per line in a vertical linear layout, each keeping the attributes (font size, color) of its part of my text.
- I do not receive mouse events, so a click on me reaches the element under me.

## Usage

1. `MRChart>>initialize` creates me as its title element; `MRChart>>title:` sets my text. `MRPointLabel` and `MRPieLabel`, my subclasses, label points and the wedges of pies.
2. `text:` replaces my lines: I am mutable, and my size follows my text.
"
Class {
	#name : 'MRText',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'text'
	],
	#category : 'Miroplo-Support',
	#package : 'Miroplo',
	#tag : 'Support'
}

{ #category : 'instances' }
MRText class >> instanceTwoLines [
	"Answer a text of two centered lines."

	<sampleInstance>
	^ self new
		  text: ((String cr join: #( 'change outlier' 'point symbols' )) asRopedText fontSize: 14);
		  yourself
]

{ #category : 'initialization' }
MRText >> initialize [

	super initialize.
	text := '' asRopedText.
	self
		layout: BlLinearLayout vertical alignCenter;
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		preventMeAndChildrenMouseEvents
]

{ #category : 'private - building' }
MRText >> lineElementFor: aBlText from: aStart to: anEnd [

	^ BlTextElement new
		  labelMeasurement;
		  text: (anEnd < aStart
			   ifTrue: [ '' asRopedText ]
			   ifFalse: [ aBlText from: aStart to: anEnd ]);
		  yourself
]

{ #category : 'private - building' }
MRText >> linesOf: aBlText [
	"Answer a text element for each line of aBlText, keeping its attributes."

	| lines start string |
	string := aBlText asString.
	lines := OrderedCollection new.
	start := 1.
	string withIndexDo: [ :char :index |
		char = Character cr ifTrue: [
			lines add: (self lineElementFor: aBlText from: start to: index - 1).
			start := index + 1 ] ].
	lines add: (self lineElementFor: aBlText from: start to: string size).
	^ lines
]

{ #category : 'layout' }
MRText >> maxRadiusIn: anExtent with: aPolarTransform [
	"Answer the largest radius of the disk of a polar chart for which I stay inside it, when I am an annotation of one of its plotters: any by default; the labels of a pie answer a limit (`MRPieLabel`)."

	^ Float infinity
]

{ #category : 'accessing' }
MRText >> text [

	^ text
]

{ #category : 'accessing' }
MRText >> text: aBlText [
	"Show aBlText, one line per line break, each line centered."

	text := aBlText.
	self removeChildren.
	self addChildren: (self linesOf: aBlText) asArray
]
