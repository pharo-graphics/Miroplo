"
I am a series of an `MRDotIntervalPlot`: in each of its categories, a value drawn as a dot and, unless I have none (`hasIntervals`), the low and high ends of its interval, with my label in the legend, my color, my marker and its edge, and optionally a text by each dot.

## Examples

```
MRDotIntervalPlot exampleBenchmarks
```

## Usage

1. `MRDotIntervalPlot>>addSeries:values:lows:highs:` or `MRDotIntervalPlot>>addSeries:values:` creates me and answers me, to style me with `color:`, `alpha:`, `label:`, `marker:`, `markerEdgeColor:`, `markerEdgeWidth:` or `texts:`.
2. My plot reads my values, lows and highs (`valueAt:`, `lowAt:`, `highAt:`) and my color to build its patches.

- My data do not change; each style setter refreshes my plot.
"
Class {
	#name : 'MRDotIntervalSeries',
	#superclass : 'Object',
	#traits : 'TMRDescribed',
	#classTraits : 'TMRDescribed classTrait',
	#instVars : [
		'plot',
		'label',
		'values',
		'lows',
		'highs',
		'color',
		'alpha',
		'marker',
		'markerEdgeColor',
		'markerEdgeWidth',
		'texts',
		'samples'
	],
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'description' }
MRDotIntervalSeries class >> defaultBaseExample [
	"My parameters are shown on the series of a plot."

	^ MRDotIntervalPlot defaultBaseExample
]

{ #category : 'instances' }
MRDotIntervalSeries class >> instanceLeanBenchmarks [
	"Answer the second series of `MRDotIntervalPlot class>>instanceBenchmarks`."

	<sampleInstance>
	^ MRDotIntervalPlot instanceBenchmarks series second
]

{ #category : 'description' }
MRDotIntervalSeries class >> parametersOn: aBuilder [

	(aBuilder color: #color:) showing: {
		Color orange.
		Color gray }.
	(aBuilder number: #alpha:)
		default: 1;
		minimum: 0;
		maximum: 1;
		step: 0.1;
		showing: #( 0.5 1 );
		help: 'Set the opacity of this series alone; by default it is that of the plot.'
]

{ #category : 'instance creation' }
MRDotIntervalSeries class >> plot: aDotIntervalPlot label: aString values: valueNumbers lows: lowNumbers highs: highNumbers [

	^ self new
		  plot: aDotIntervalPlot
		  label: aString
		  values: valueNumbers
		  lows: lowNumbers
		  highs: highNumbers;
		  yourself
]

{ #category : 'accessing' }
MRDotIntervalSeries >> alpha [

	^ alpha
]

{ #category : 'accessing' }
MRDotIntervalSeries >> alpha: aNumber [
	"Set the opacity of my dots and intervals alone; by default it is that of my plot."

	alpha := aNumber.
	plot refresh
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> color [

	^ color
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> color: aColor [
	"Set the color of my dots and intervals. Without it, they take the color my plot gets from the palette of its chart for me."

	color := aColor.
	plot refresh
]

{ #category : 'accessing' }
MRDotIntervalSeries >> colorOf: aColor [
	"Answer aColor made transparent by my alpha, or by the one of my plot when I have none."

	alpha ifNil: [ ^ plot colorOf: aColor ].
	^ aColor isTransparent
		  ifTrue: [ aColor ]
		  ifFalse: [ aColor alpha: alpha ]
]

{ #category : 'testing' }
MRDotIntervalSeries >> hasIntervals [
	"Answer whether I have an interval around each value, or only dots."

	^ lows isNotEmpty
]

{ #category : 'testing' }
MRDotIntervalSeries >> hasSamples [
	"Answer whether I summarize observations (see MRDotIntervalPlot>>addSeries:samples:), my values and intervals then being computed."

	^ samples isNotEmpty
]

{ #category : 'accessing' }
MRDotIntervalSeries >> highAt: anIndex [

	^ highs at: anIndex
]

{ #category : 'accessing' }
MRDotIntervalSeries >> highs [

	^ highs
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> label [

	^ label
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> label: aString [
	"Set the name of my legend entry; a label starting with an underscore is hidden."

	label := aString.
	plot refresh
]

{ #category : 'accessing' }
MRDotIntervalSeries >> lowAt: anIndex [

	^ lows at: anIndex
]

{ #category : 'accessing' }
MRDotIntervalSeries >> lows [

	^ lows
]

{ #category : 'accessing' }
MRDotIntervalSeries >> marker [

	^ marker
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> marker: aMarker [
	"Draw my dots with aMarker, such as MRMarker diamond, instead of circles."

	plot checkMarker: aMarker.
	marker := aMarker.
	plot refresh
]

{ #category : 'accessing' }
MRDotIntervalSeries >> markerEdgeColor [

	^ markerEdgeColor
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> markerEdgeColor: aColor [
	"Outline my dots in aColor instead of white."

	markerEdgeColor := aColor.
	plot refresh
]

{ #category : 'accessing' }
MRDotIntervalSeries >> markerEdgeWidth [

	^ markerEdgeWidth
]

{ #category : 'accessing - style' }
MRDotIntervalSeries >> markerEdgeWidth: aNumber [
	"Set the width of the outline of my dots, in points (1 by default, 0 for none)."

	markerEdgeWidth := aNumber.
	plot refresh
]

{ #category : 'accessing' }
MRDotIntervalSeries >> plot [

	^ plot
]

{ #category : 'initialization' }
MRDotIntervalSeries >> plot: aDotIntervalPlot label: aString values: valueNumbers lows: lowNumbers highs: highNumbers [

	plot := aDotIntervalPlot.
	label := aString.
	values := valueNumbers asArray.
	lows := lowNumbers asArray.
	highs := highNumbers asArray.
	marker := MRMarker circle.
	markerEdgeColor := Color white.
	markerEdgeWidth := 1.
	texts := #(  ).
	samples := #(  )
]

{ #category : 'accessing' }
MRDotIntervalSeries >> samples [
	"Answer the observations of each category I summarize, none when I was given my values."

	^ samples
]

{ #category : 'computing' }
MRDotIntervalSeries >> samples: someSamples summarizedBy: anErrorInterval [
	"Keep the observations of each category, and take as value of each its mean and as interval the one of anErrorInterval around it; a category without observations has no value."

	samples := someSamples asArray collect: [ :each | each asArray ].
	self summarizeBy: anErrorInterval
]

{ #category : 'accessing' }
MRDotIntervalSeries >> size [

	^ values size
]

{ #category : 'computing' }
MRDotIntervalSeries >> summarizeBy: anErrorInterval [
	"Compute again my values and intervals from my samples, with anErrorInterval."

	| ends |
	ends := samples collect: [ :each | each ifEmpty: [ #( nil nil ) ] ifNotEmpty: [ anErrorInterval lowAndHighOf: each ] ].
	values := samples collect: [ :each | each ifEmpty: [ nil ] ifNotEmpty: [ anErrorInterval meanOf: each ] ].
	lows := ends collect: [ :each | each first ].
	highs := ends collect: [ :each | each last ]
]

{ #category : 'accessing' }
MRDotIntervalSeries >> texts [

	^ texts
]

{ #category : 'accessing - texts' }
MRDotIntervalSeries >> texts: aCollectionOfStrings [
	"Write these texts next to my dots, one per category, at the text position of my plot (Plotly's text). The text of a category without value is not written."

	plot checkSize: aCollectionOfStrings of: 'texts'.
	texts := aCollectionOfStrings asArray.
	plot refresh
]

{ #category : 'accessing' }
MRDotIntervalSeries >> valueAt: anIndex [
	"Answer my point estimate in the category at anIndex, or nil when I have none there."

	^ values at: anIndex
]

{ #category : 'accessing' }
MRDotIntervalSeries >> values [

	^ values
]
