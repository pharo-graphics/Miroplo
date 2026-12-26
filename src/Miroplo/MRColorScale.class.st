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

1. `MRScatterPlot`, `MRHexbinPlot`, `MRHeatmapPlot` and `MRTreeMap` create me in `initialize` and keep me; their setters configure me.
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
		'scale',
		'low',
		'high'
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
		  scale: #log;
		  fitTo: #( 1 1000 );
		  yourself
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
	"Take the ends that were not given from aCollectionOfNumbers."

	| numbers |
	numbers := aCollectionOfNumbers select: [ :each | self hasPlaceFor: each ].
	low := vMin ifNil: [ numbers ifEmpty: [ 1 ] ifNotEmpty: [ numbers min ] ].
	high := vMax ifNil: [ numbers ifEmpty: [ 1 ] ifNotEmpty: [ numbers max ] ]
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

	^ scale = #linear or: [ aNumber > 0 ]
]

{ #category : 'initialization' }
MRColorScale >> initialize [

	super initialize.
	colorMap := MRInterpolatedPalette viridis.
	scale := #linear.
	low := 0.
	high := 1
]

{ #category : 'mapping' }
MRColorScale >> labelsFor: aCollectionOfNumbers [
	"Answer the labels of ticks at aCollectionOfNumbers."

	^ scale = #log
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

{ #category : 'accessing' }
MRColorScale >> scale [

	^ scale
]

{ #category : 'accessing' }
MRColorScale >> scale: aSymbol [
	"Set #linear or #log."

	(#( #linear #log ) includes: aSymbol) ifFalse: [ ^ self error: 'Unknown scale: ' , aSymbol printString ].
	scale := aSymbol
]

{ #category : 'private' }
MRColorScale >> scaled: aNumber [

	^ scale = #log
		  ifTrue: [ aNumber log: 10 ]
		  ifFalse: [ aNumber ]
]

{ #category : 'mapping' }
MRColorScale >> ticksCount: anInteger [
	"Answer ticks between my ends: at most anInteger + 1 nice numbers, or the powers of ten on a logarithmic scale."

	^ scale = #log
		  ifTrue: [ MRTickLocator logTicksFrom: (low min: high) to: (low max: high) ]
		  ifFalse: [ MRTickLocator linearTicksFrom: (low min: high) to: (low max: high) count: anInteger ]
]

{ #category : 'accessing' }
MRColorScale >> vMax: aNumberOrNil [
	"Set the number mapped to the end of the color map; nil takes the largest one of the numbers given to fitTo:."

	vMax := aNumberOrNil
]

{ #category : 'accessing' }
MRColorScale >> vMin: aNumberOrNil [
	"Set the number mapped to the start of the color map; nil takes the smallest one of the numbers given to fitTo:."

	vMin := aNumberOrNil
]
