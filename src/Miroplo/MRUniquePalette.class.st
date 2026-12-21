"
I give the same palette to all the charts of a figure (see `MRPaletteSource`).

## Examples

```
MRUniquePalette instanceDefault
```

## Design Rationale

- A chart that already has a palette equal to mine is left as it is: giving a palette to a chart recomputes its plotters. So a chart that is given the palette of its figure before its plotters is computed once.

## Usage

- Immutable: another palette is another instance (`MRFigure>>uniquePalette:`).
"
Class {
	#name : 'MRUniquePalette',
	#superclass : 'MRPaletteSource',
	#instVars : [
		'palette'
	],
	#category : 'Miroplo-Color',
	#package : 'Miroplo',
	#tag : 'Color'
}

{ #category : 'instances' }
MRUniquePalette class >> instanceDefault [
	"Answer a source giving the palette set1 to all the charts."

	<sampleInstance>
	^ self on: MRQualitativePalette set1
]

{ #category : 'instance creation' }
MRUniquePalette class >> on: anEnumeratedPalette [
	"Answer a source giving anEnumeratedPalette to all the charts."

	^ self new
		  setPalette: anEnumeratedPalette;
		  yourself
]

{ #category : 'palette' }
MRUniquePalette >> givePaletteTo: aChart [
	"Give my palette to aChart. A chart that already has an equal one is left as it is, since giving a palette recomputes its plotters."

	aChart palette = palette ifFalse: [ aChart palette: palette ]
]

{ #category : 'palette' }
MRUniquePalette >> palette [

	^ palette
]

{ #category : 'private - initialization' }
MRUniquePalette >> setPalette: anEnumeratedPalette [

	palette := anEnumeratedPalette
]
