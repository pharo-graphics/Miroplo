"
I am a series of an `MRDotIntervalPlot`: in each of its categories, a value drawn as a dot and the low and high ends of its interval, with my label in the legend and my color.

## Examples

```
MRDotIntervalPlot exampleBenchmarks
```

## Usage

1. `MRDotIntervalPlot>>addSeries:values:lows:highs:` creates me and answers me, to style me with `color:`, `alpha:` or `label:`.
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
		'alpha'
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
MRDotIntervalSeries >> plot [

	^ plot
]

{ #category : 'initialization' }
MRDotIntervalSeries >> plot: aDotIntervalPlot label: aString values: valueNumbers lows: lowNumbers highs: highNumbers [

	plot := aDotIntervalPlot.
	label := aString.
	values := valueNumbers asArray.
	lows := lowNumbers asArray.
	highs := highNumbers asArray
]

{ #category : 'accessing' }
MRDotIntervalSeries >> size [

	^ values size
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
