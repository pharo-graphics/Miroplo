"
I give the plotters that draw lines one message per line style: `lineStyleSolid`, `lineStyleDashed`, `lineStyleDotted` and `lineStyleDashdot`.

## Examples

```
MRLinePlot exampleSine
```

## Design Rationale

- A line style is chosen by sending a message, not by passing a symbol or a matplotlib string such as '--': nothing has to be parsed or checked, and the styles are found by completion and by senders.
- `MRLinePlot`, `MRDensityPlot`, `MRStairsPlot` and `MRHistogramPlot` use me, so all the plotters spell the line styles the same way.

## Usage

1. A user sends one of my messages to a plotter that uses me.
2. I send `setLineStyle:` with one of the symbols of `MRPlotter class>>dashPatterns`; the user of the trait stores it and redraws.

## Invariants and Assumptions

- My users implement `setLineStyle:` (protocol 'private - style').
"
Trait {
	#name : 'TMRLineStyled',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'options - line style' }
TMRLineStyled >> lineStyleDashdot [
	"Draw my lines with dashes and dots in turn."

	self setLineStyle: #dashdot
]

{ #category : 'options - line style' }
TMRLineStyled >> lineStyleDashed [
	"Draw my lines with dashes."

	self setLineStyle: #dashed
]

{ #category : 'options - line style' }
TMRLineStyled >> lineStyleDotted [
	"Draw my lines with dots."

	self setLineStyle: #dotted
]

{ #category : 'options - line style' }
TMRLineStyled >> lineStyleSolid [
	"Draw my lines solid, the default."

	self setLineStyle: #solid
]

{ #category : 'private - style' }
TMRLineStyled >> setLineStyle: aSymbol [
	"Store aSymbol, one of the keys of MRPlotter class>>dashPatterns, as my line style and redraw."

	self explicitRequirement
]
