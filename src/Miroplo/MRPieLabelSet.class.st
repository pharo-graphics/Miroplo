"
I am a set of texts of a `MRPie`, one per wedge, at the same distance from the center and with the same style. I am what `MRPie>>addLabels:` adds, and also how the pie shows its `labels` and `autoPct` percentages.

## Examples

```
MRPieLabelSet instancePercents
```

## Usage

1. `MRPie>>addLabels:distance:rotate:textStyle:` creates me with `labels:distance:` and keeps me; `MRPie>>allLabelSets` creates the sets of its labels (`labels:distance:`) and percentages (`percent:distance:`) at each rebuild.
2. At each rebuild the pie asks me `textsFor:` its wedges, and I answer a new `MRPieText` for each.

- `labels:distance:` takes a collection of strings, a format string using `{absval}` and `{frac}`, or a block receiving the wedge; `percent:distance:` takes a printf string or a block receiving the percentage. `MRTextFormatter` formats both.
"
Class {
	#name : 'MRPieLabelSet',
	#superclass : 'Object',
	#instVars : [
		'textBlock',
		'distance',
		'rotate',
		'textStyle'
	],
	#category : 'Miroplo-Pie',
	#package : 'Miroplo',
	#tag : 'Pie'
}

{ #category : 'instances' }
MRPieLabelSet class >> instancePercents [
	"Answer a label set showing the percentage of each wedge with one decimal, at 0.7 times the radius."

	<sampleInstance>
	^ self labels: '{frac:.1%}' distance: 0.7
]

{ #category : 'instance creation' }
MRPieLabelSet class >> labels: aSource distance: aNumber [
	"Answer a label set as `MRPie>>addLabels:` adds. aSource is a collection of strings (one per wedge), a format string using {absval} and {frac} (see MRTextFormatter class>>format:absVal:frac:), or a block receiving the wedge."

	| block |
	block := aSource isString
		         ifTrue: [ [ :wedge | MRTextFormatter format: aSource absVal: wedge amount frac: wedge fraction ] ]
		         ifFalse: [
			         aSource isCollection
				         ifTrue: [ [ :wedge | aSource at: wedge index ] ]
				         ifFalse: [ aSource ] ].
	^ self new
		  textBlock: block;
		  distance: aNumber;
		  yourself
]

{ #category : 'instance creation' }
MRPieLabelSet class >> percent: aSource distance: aNumber [
	"Answer a label set showing the percentage of each wedge (see `MRPie>>autoPct:`). aSource is a printf format string (see MRTextFormatter class>>printf:with:) or a block receiving the percentage."

	| block |
	block := aSource isString
		         ifTrue: [ [ :wedge | MRTextFormatter printf: aSource with: wedge fraction * 100 ] ]
		         ifFalse: [ [ :wedge | aSource value: wedge fraction * 100 ] ].
	^ self new
		  textBlock: block;
		  distance: aNumber;
		  yourself
]

{ #category : 'accessing' }
MRPieLabelSet >> distance [

	^ distance
]

{ #category : 'accessing' }
MRPieLabelSet >> distance: aNumber [

	distance := aNumber
]

{ #category : 'initialization' }
MRPieLabelSet >> initialize [

	super initialize.
	distance := 0.6.
	rotate := false
]

{ #category : 'accessing' }
MRPieLabelSet >> rotate [

	^ rotate
]

{ #category : 'accessing' }
MRPieLabelSet >> rotate: aBoolean [

	rotate := aBoolean
]

{ #category : 'accessing' }
MRPieLabelSet >> textBlock: aBlock [
	"aBlock answers the string shown for the wedge it receives."

	textBlock := aBlock
]

{ #category : 'building' }
MRPieLabelSet >> textFor: aWedge [
	"Answer a new text element showing my string for aWedge."

	| text |
	text := (textBlock value: aWedge) asString asRopedText.
	textStyle ifNotNil: [ textStyle value: text ].
	^ MRPieText new
		  text: text;
		  wedge: aWedge distance: distance rotate: rotate;
		  yourself
]

{ #category : 'accessing' }
MRPieLabelSet >> textStyle [

	^ textStyle
]

{ #category : 'accessing' }
MRPieLabelSet >> textStyle: aBlockOrNil [
	"aBlockOrNil receives the BlText of each of my texts, to set its font, size or color."

	textStyle := aBlockOrNil
]

{ #category : 'building' }
MRPieLabelSet >> textsFor: aCollectionOfWedges [

	^ aCollectionOfWedges collect: [ :each | self textFor: each ]
]
