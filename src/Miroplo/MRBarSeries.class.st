"
I am a series of bars in a `MRBarPlot`: one measure, with one height per category or position of my plot, such as the mean body mass of the males of each penguin island. I give my bars their color, outline and legend label.

## Examples

```
MRBarSeries instanceBillDepths
```

## Design Rationale

- I hold what describes my measure; my plot holds the layout (width of the groups, bottom, stacking, orientation).
- I take one form per message: `color:` for all my bars, `colors:` for one each; `label:` for one legend entry, `labels:` for one per bar, a label starting with an underscore being hidden.
- Without a color, my bars take the color my plot gets from the palette of its chart for me.
- `alpha:` gives my bars, outline included, their own opacity; without it they take the one of my plot (`MRPlotter>>alpha:`).

## Usage

1. `MRBarPlot>>addSeries:heightValues:` creates me (`MRBarSeries class>>plot:label:heights:`) and answers me, to be styled.
2. Each of my setters asks my plot to rebuild its bars (`MRBarPlot>>refresh`); my plot reads my heights, `colorAt:default:` and `labelAt:` to draw them and its legend.

## Invariants and Assumptions

- I have one height per category or position of my plot.
"
Class {
	#name : 'MRBarSeries',
	#superclass : 'Object',
	#traits : 'TMRDescribed',
	#classTraits : 'TMRDescribed classTrait',
	#instVars : [
		'plot',
		'label',
		'heights',
		'color',
		'colors',
		'labels',
		'edgeColor',
		'lineWidth',
		'texts',
		'alpha'
	],
	#category : 'Miroplo-Bar',
	#package : 'Miroplo',
	#tag : 'Bar'
}

{ #category : 'description' }
MRBarSeries class >> defaultBaseExample [
	"My parameters are shown on the bars of a plot."

	^ MRBarPlot defaultBaseExample
]

{ #category : 'instances' }
MRBarSeries class >> instanceBillDepths [
	"Answer the first series of `MRBarPlot class>>instancePenguinAttributes`: the mean bill depth of three penguin species."

	<sampleInstance>
	^ MRBarPlot instancePenguinAttributes series first
]

{ #category : 'description' }
MRBarSeries class >> parametersOn: aBuilder [

	(aBuilder color: #color:) showing: {
		Color orange.
		Color gray }.
	(aBuilder color: #edgeColor:) showing: { Color black }.
	(aBuilder number: #lineWidth:)
		default: 1;
		minimum: 0;
		showing: #( 1 3 ).
	(aBuilder number: #alpha:)
		default: 1;
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 0.5 1 );
		help: 'Set the opacity of this series alone; by default it is that of the bar plot.'
]

{ #category : 'instance creation' }
MRBarSeries class >> plot: aBarPlot label: aStringOrNil heights: aCollectionOfNumbers [
	"Answer a series of aBarPlot, one height per category or position of the plot. `MRBarPlot>>addSeries:heightValues:` sends it."

	^ self new
		  plot: aBarPlot label: aStringOrNil heights: aCollectionOfNumbers;
		  yourself
]

{ #category : 'accessing' }
MRBarSeries >> alpha [
	"Answer my opacity, or the one of my plot when I have none of my own."

	^ alpha ifNil: [ plot alpha ]
]

{ #category : 'accessing' }
MRBarSeries >> alpha: aNumber [
	"Set the opacity of my bars, from 0 to 1, instead of the one of my plot."

	(aNumber between: 0 and: 1) ifFalse: [ self error: 'An alpha is an opacity, from 0 to 1' ].
	alpha := aNumber.
	plot refresh
]

{ #category : 'accessing - style' }
MRBarSeries >> color [

	^ color
]

{ #category : 'accessing - style' }
MRBarSeries >> color: aColor [
	"Set the fill color of all my bars. Without it, they take the color my plot gets from the palette of its chart for me."

	color := aColor.
	colors := nil.
	plot refresh
]

{ #category : 'accessing - style' }
MRBarSeries >> colorAt: anIndex default: aColor [
	"Answer the fill color of my bar at anIndex: its own one, mine, or aColor, the one of the palette."

	colors ifNotNil: [ ^ colors at: anIndex ].
	^ color ifNil: [ aColor ]
]

{ #category : 'accessing' }
MRBarSeries >> colorOf: aColor [
	"Answer aColor made transparent by my alpha, or by the one of my plot when I have none."

	alpha ifNil: [ ^ plot colorOf: aColor ].
	^ aColor isTransparent
		  ifTrue: [ aColor ]
		  ifFalse: [ aColor alpha: alpha ]
]

{ #category : 'accessing - style' }
MRBarSeries >> colors [

	^ colors
]

{ #category : 'accessing - style' }
MRBarSeries >> colors: aCollectionOfColors [
	"Give each of my bars its own fill color."

	colors := aCollectionOfColors asArray.
	color := nil.
	plot refresh
]

{ #category : 'accessing - style' }
MRBarSeries >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing - style' }
MRBarSeries >> edgeColor: aColor [
	"Outline my bars with aColor. They have no outline by default."

	edgeColor := aColor.
	plot refresh
]

{ #category : 'accessing' }
MRBarSeries >> heightAt: anIndex [

	^ heights at: anIndex
]

{ #category : 'accessing' }
MRBarSeries >> heights [

	^ heights
]

{ #category : 'private' }
MRBarSeries >> heights: aCollectionOfNumbers [
	"Replace my heights, one per category or position of my plot, without redrawing it: my plot does."

	heights := aCollectionOfNumbers asArray
]

{ #category : 'initialization' }
MRBarSeries >> initialize [

	super initialize.
	lineWidth := 1.
	texts := #(  )
]

{ #category : 'accessing - style' }
MRBarSeries >> label [

	^ label
]

{ #category : 'accessing - style' }
MRBarSeries >> label: aString [
	"Set the name of my legend entry; a label starting with an underscore is hidden."

	label := aString.
	plot refresh
]

{ #category : 'accessing - style' }
MRBarSeries >> labelAt: anIndex [
	"Answer the legend label of my bar at anIndex, or nil when my bars share my label."

	^ labels ifNotNil: [ labels at: anIndex ]
]

{ #category : 'accessing - style' }
MRBarSeries >> labels [

	^ labels
]

{ #category : 'accessing - style' }
MRBarSeries >> labels: aCollectionOfStrings [
	"Give each of my bars its own legend entry, instead of one for all of them; labels starting with an underscore are hidden."

	labels := aCollectionOfStrings asArray.
	plot refresh
]

{ #category : 'accessing - style' }
MRBarSeries >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRBarSeries >> lineWidth: aNumber [
	"Set the width of the outline of my bars in points (1 by default)."

	lineWidth := aNumber.
	plot refresh
]

{ #category : 'accessing' }
MRBarSeries >> plot [

	^ plot
]

{ #category : 'initialization' }
MRBarSeries >> plot: aBarPlot label: aStringOrNil heights: aCollectionOfNumbers [

	plot := aBarPlot.
	label := aStringOrNil.
	heights := aCollectionOfNumbers asArray
]

{ #category : 'accessing' }
MRBarSeries >> size [
	"Answer my number of bars."

	^ heights size
]

{ #category : 'accessing - style' }
MRBarSeries >> textAt: anIndex ifNone: aBlock [
	"Answer the text given for my bar at anIndex, or the value of aBlock when I have no texts."

	^ texts ifEmpty: aBlock ifNotEmpty: [ texts at: anIndex ]
]

{ #category : 'accessing - style' }
MRBarSeries >> texts: aCollectionOfStrings [
	"Write these texts on my bars instead of their values, one per bar, when my plot shows its values (Plotly's text)."

	aCollectionOfStrings size = heights size ifFalse: [
		^ self error: ('A series needs one text per bar: {1} expected, {2} given' format: {
			   heights size.
			   aCollectionOfStrings size }) ].
	texts := aCollectionOfStrings asArray.
	plot refresh
]
