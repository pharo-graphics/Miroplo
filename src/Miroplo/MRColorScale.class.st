"
I map numbers to colors: I place a number between two ends, on a linear or a logarithmic scale, and ask its color to a color map, a `MRInterpolatedPalette` or a block.

## Examples

```
MRColorScale instanceOrdersOfMagnitude
```

## Design Rationale

- The ends not given by `vMin:` and `vMax:` are taken from the numbers, all at once (`fitTo:`), before the colors are asked.
- A number beyond the ends has the color of the end. A number a logarithmic scale has no place for (0 and below) is transparent.

## Usage

1. `MRScatterPlot`, `MRHexbinPlot`, `MRHeatmapPlot` and `MRTreeMapPlot` create me in `initialize` and keep me; their setters configure me.
2. They send me `fitTo:` with their numbers at each computation, then `colorFor:` for each one.
3. `MRColorBar` shows me: it asks my colors (`colorAt:`), and my ticks, their labels and their places (`ticksCount:`, `labelsFor:`, `fractionOf:`).
"
Class {
	#name : 'MRColorScale',
	#superclass : 'Object',
	#instVars : [
		'colorMap',
		'vMin',
		'vMax',
		'low',
		'high',
		'isLogarithmic',
		'center'
	],
	#category : 'Miroplo-Core-ColorBar',
	#package : 'Miroplo',
	#tag : 'Core-ColorBar'
}

{ #category : 'instances' }
MRColorScale class >> instanceOrdersOfMagnitude [
	"Answer a logarithmic scale from 1 to 1000."

	<sampleInstance>
	^ self new
		  beLogarithmic;
		  fitTo: #( 1 1000 );
		  yourself
]

{ #category : 'options' }
MRColorScale >> automaticLimits [
	"Map the smallest and the largest of the numbers given to fitTo: to the ends of the color map, the default."

	vMin := nil.
	vMax := nil
]

{ #category : 'options' }
MRColorScale >> beLinear [
	"Map the numbers to colors along a linear scale, the default."

	isLogarithmic := false
]

{ #category : 'options' }
MRColorScale >> beLogarithmic [
	"Map the numbers to colors by their orders of magnitude; numbers that are not positive have no color."

	isLogarithmic := true
]

{ #category : 'accessing' }
MRColorScale >> center [

	^ center
]

{ #category : 'accessing' }
MRColorScale >> center: aNumber [
	"Map aNumber to the middle of the color map, the ends being as far from it on both sides, so that a diverging color map shows the numbers above and below it alike."

	center := aNumber
]

{ #category : 'mapping' }
MRColorScale >> colorAt: aFraction [
	"Answer the color of my color map at aFraction, between 0 (its start) and 1 (its end)."

	^ colorMap isBlock
		  ifTrue: [ colorMap value: aFraction ]
		  ifFalse: [ colorMap colorAt: aFraction ]
]

{ #category : 'mapping' }
MRColorScale >> colorFor: aNumber [
	"Answer the color of aNumber, transparent when a logarithmic scale has no place for it."

	(self hasPlaceFor: aNumber) ifFalse: [ ^ Color transparent ].
	^ self colorAt: (self fractionOf: aNumber)
]

{ #category : 'accessing' }
MRColorScale >> colorMap: aPaletteOrBlock [
	"Set what maps the fractions to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color."

	colorMap := aPaletteOrBlock
]

{ #category : 'mapping' }
MRColorScale >> fitTo: aCollectionOfNumbers [
	"Take the ends that were not given from aCollectionOfNumbers, then move them as far from my center on both sides, when I have one."

	| numbers distance |
	numbers := aCollectionOfNumbers select: [ :each | self hasPlaceFor: each ].
	low := vMin ifNil: [ numbers ifEmpty: [ 1 ] ifNotEmpty: [ numbers min ] ].
	high := vMax ifNil: [ numbers ifEmpty: [ 1 ] ifNotEmpty: [ numbers max ] ].
	center ifNil: [ ^ self ].
	distance := (high - center) abs max: (center - low) abs.
	low := center - distance.
	high := center + distance
]

{ #category : 'mapping' }
MRColorScale >> fractionOf: aNumber [
	"Answer where aNumber is between my ends, clipped between 0 and 1."

	| start |
	high = low ifTrue: [ ^ 0 ].
	start := self scaled: low.
	^ (self scaled: aNumber) - start / ((self scaled: high) - start) min: 1 max: 0
]

{ #category : 'mapping' }
MRColorScale >> hasPlaceFor: aNumber [

	^ isLogarithmic not or: [ aNumber > 0 ]
]

{ #category : 'initialization' }
MRColorScale >> initialize [

	super initialize.
	colorMap := MRInterpolatedPalette viridis.
	isLogarithmic := false.
	low := 0.
	high := 1
]

{ #category : 'accessing' }
MRColorScale >> isLogarithmic [

	^ isLogarithmic
]

{ #category : 'mapping' }
MRColorScale >> labelsFor: aCollectionOfNumbers [
	"Answer the labels of ticks at aCollectionOfNumbers."

	^ isLogarithmic
		  ifTrue: [ MRTickLocator logLabelsFor: aCollectionOfNumbers ]
		  ifFalse: [ MRTickLocator labelsFor: aCollectionOfNumbers ]
]

{ #category : 'accessing' }
MRColorScale >> limits [
	"Answer the numbers mapped to the start and the end of the color map."

	^ {
		  low.
		  high }
]

{ #category : 'options' }
MRColorScale >> noCenter [
	"Map the ends of the color map to my limits, whatever is in the middle, the default."

	center := nil
]

{ #category : 'private' }
MRColorScale >> scaled: aNumber [

	^ isLogarithmic
		  ifTrue: [ aNumber log: 10 ]
		  ifFalse: [ aNumber ]
]

{ #category : 'mapping' }
MRColorScale >> ticksCount: anInteger [
	"Answer ticks between my ends: at most anInteger + 1 nice numbers, or the powers of ten on a logarithmic scale."

	^ isLogarithmic
		  ifTrue: [ MRTickLocator logTicksFrom: (low min: high) to: (low max: high) ]
		  ifFalse: [ MRTickLocator linearTicksFrom: (low min: high) to: (low max: high) count: anInteger ]
]

{ #category : 'accessing' }
MRColorScale >> vMax: aNumber [
	"Set the number mapped to the end of the color map."

	vMax := aNumber
]

{ #category : 'accessing' }
MRColorScale >> vMin: aNumber [
	"Set the number mapped to the start of the color map."

	vMin := aNumber
]
