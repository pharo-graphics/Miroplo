"
I hold the examples of Roassal's `RSViolinPlot`, drawn with `MRViolinPlot`, with the same data, so that both libraries can be compared.

## Examples

```
MRViolinPlotRoassalExamples exampleDays
```

## Design Rationale

- Each example builds its chart with a `baseRoassal…` method, marked `<baseExampleOf: #MRViolinPlot>`, so that the studio lists it among the base examples of `MRViolinPlot`; it names its classes, since the studio copies its body as code.
- Roassal's violins have an inner box and a density going on beyond the values: `showInnerBox` is the default, and `cut: 2` extends the bodies. Roassal fills them opaque: `alpha: 1`.
- Roassal adds violin plots with `+` to dodge them around the same ticks: `MRViolinPlot class>>groups:labels:` answers them dodged and labeled.
- Roassal's `bandwidth: 3` is a kernel width in data units, while `bandwidthFactor:` multiplies the standard deviation: those examples keep Scott's rule.
- Roassal's `borders` are `bodyEdgeColor:` with a line style.

## Not drawn yet

- `showBands` (a shaded band behind each violin), gradient fills, and plots built from models and a block.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRViolinPlotRoassalExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Violin',
	#package : 'Miroplo',
	#tag : 'Violin'
}

{ #category : 'base examples' }
MRViolinPlotRoassalExamples class >> baseRoassalColors [
	"Two violins of the same data, one green, one blue, of a density going on beyond the values: Roassal's exampleViolinPlotColors."

	<baseExampleOf: #MRViolinPlot>
	^ MRChart new
		addPlotter: ((MRViolinPlot values: #( #( -5 12 12 13 14 14 15 24 ) #( -5 12 12 13 14 14 15 24 ) ))
			cut: 2;
			hideExtrema;
			alpha: 1;
			faceColor: { Color green. Color blue };
			bodyEdgeColor: Color black;
			edgeColor: Color black;
			yourself);
		yourself
]

{ #category : 'base examples' }
MRViolinPlotRoassalExamples class >> baseRoassalDays [
	"Three groups of three violins, one per day: Roassal's exampleDays."

	<baseExampleOf: #MRViolinPlot>
	| chart |
	chart := MRChart new.
	(MRViolinPlot
		 groups: {
				 #( #( 1 2 3 4 5 ) #( 5 6 7 5 10 ) #( 12 12 13 14 15 24 ) ).
				 #( #( 1 2 2 2 3 4 3 5 12 ) #( 1 12 7 10 11 11 15 10 ) #( 12 12 13 15 18 20 21 24 ) ).
				 #( #( 1 2 3 3 3 5 3 5 5 7 8 5 6 10 11 ) #( 12 7 10 11 11 13 10 11 12 11 15 16 ) #( 12 12 13 15 18 20 21 24 25 24 25 26 24 23 23 25 25 ) ) }
		 labels: #( 'Day 1' 'Day 2' 'Day 3' )) do: [ :each |
		chart addPlotter: (each
				 cut: 2;
				 hideExtrema;
				 alpha: 1;
				 bodyEdgeColor: Color black;
				 edgeColor: Color black;
				 yourself) ].
	^ chart
]

{ #category : 'base examples' }
MRViolinPlotRoassalExamples class >> baseRoassalHorizontal [
	"Two horizontal violins: Roassal's example03HorizontalVionlins."

	<baseExampleOf: #MRViolinPlot>
	^ MRChart new
		addPlotter: ((MRViolinPlot values: #( #( 6 8 7 5 7 11 9 ) #( 2 2 2 3 3 12 4 2 4 2 2 2 6 2 2 8 2 5 9 2 2 2 2 2 ) ))
			beHorizontal;
			cut: 2;
			hideExtrema;
			alpha: 1;
			bodyEdgeColor: Color black;
			edgeColor: Color black;
			yourself);
		yourself
]

{ #category : 'base examples' }
MRViolinPlotRoassalExamples class >> baseRoassalStyledBorders [
	"Three violins outlined in red with dashes, and medians shown: Roassal's exampleStyleBorder."

	<baseExampleOf: #MRViolinPlot>
	^ MRChart new
		addPlotter: ((MRViolinPlot values: #( #( 12 12 13 15 18 20 21 24 ) #( 15 15 18 12 13 10 11 14 ) #( 14 14 16 12 13 10 11 14 ) ))
			cut: 2;
			hideExtrema;
			alpha: 1;
			bodyEdgeColor: { Color red. Color orange. Color green };
			bodyLineWidth: 2;
			lineStyleDashed;
			edgeColor: Color black;
			yourself);
		yourself
]

{ #category : 'examples' }
MRViolinPlotRoassalExamples class >> exampleDays [

	<example>
	^ self figureOf: self baseRoassalDays
]

{ #category : 'private' }
MRViolinPlotRoassalExamples class >> figureOf: aChart [

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]
