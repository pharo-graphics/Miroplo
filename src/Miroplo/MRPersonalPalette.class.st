"
I let each chart of a figure have its own palette: I never change it. I am what a new figure uses (see `MRPaletteSource`).

## Examples

```
MRPersonalPalette instanceDefault
```

## Design Rationale

- `palette` raises an error: the charts may all have different palettes, so there is none to answer.
"
Class {
	#name : 'MRPersonalPalette',
	#superclass : 'MRPaletteSource',
	#category : 'Miroplo-Color',
	#package : 'Miroplo',
	#tag : 'Color'
}

{ #category : 'instances' }
MRPersonalPalette class >> instanceDefault [
	"Answer a source leaving each chart its own palette."

	<sampleInstance>
	^ self new
]

{ #category : 'palette' }
MRPersonalPalette >> givePaletteTo: aChart [
	"Leave aChart its own palette."

	
]

{ #category : 'palette' }
MRPersonalPalette >> palette [
	"There is no common palette to answer."

	^ self error: 'There is no common palette: each chart has its own'
]
