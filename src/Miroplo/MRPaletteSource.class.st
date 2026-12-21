"
I represent what a `MRFigure` does with the palettes of its charts: either it gives them all the same one, or it lets each of them have its own. I am abstract: `MRUniquePalette` and `MRPersonalPalette` are the two cases.

## Examples

```
MRPaletteSource instanceDefault
```

## Design Rationale

- A figure asks me what to do instead of testing a flag or a missing palette: it always holds one of my instances, and sends `givePaletteTo:` without knowing which.

## Usage

1. `MRFigure>>initialize` and `MRFigure>>chartPersonalPalette` create a `MRPersonalPalette`, `MRFigure>>uniquePalette:` creates a `MRUniquePalette`.
2. The figure keeps me until it is configured again.
3. The figure sends me `givePaletteTo:` for each chart it creates (`rows:columns:chartClass:`) or is given (`chartAtRow:column:put:`), and `palette` to answer its own.
"
Class {
	#name : 'MRPaletteSource',
	#superclass : 'Object',
	#category : 'Miroplo-Color',
	#package : 'Miroplo',
	#tag : 'Color'
}

{ #category : 'instances' }
MRPaletteSource class >> instanceDefault [
	"Answer the palette source of a new figure."

	<sampleInstance>
	^ MRPersonalPalette instanceDefault
]

{ #category : 'palette' }
MRPaletteSource >> givePaletteTo: aChart [
	"Give a palette to aChart, or leave it its own."

	^ self subclassResponsibility
]

{ #category : 'palette' }
MRPaletteSource >> palette [
	"Answer the palette of all the charts. Raise an error when there is no common one."

	^ self subclassResponsibility
]
