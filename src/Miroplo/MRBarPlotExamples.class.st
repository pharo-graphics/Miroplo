"
I hold the examples in which the API of the bar plots (`MRBarPlot`) is worked out as a whole. Each example is a complete script, from the data to the figure (`MRFigure`), so that what is repeated, computed by hand or badly named can be seen in one place.

## Examples

```
MRBarPlotExamples examplePenguinsGrouped.
MRBarPlotExamples examplePenguinsByIslandAndSex.
MRBarPlotExamples examplePenguinsStacked.
MRBarPlotExamples examplePenguinsHorizontal
```

## Design Rationale

- My examples are self-contained: they do not build on `instance…` methods, unlike the ones of the other classes, and repeat their data. A reader sees the whole API in one method, and can copy it into a playground.
- They answer their figure without opening a window: inspect it to see it and use it in the Live pane, or send it `show:` for a window. They can so be checked without a window.
- They always run with the current API. An improvement goes into `MRBarPlot` or `MRChart`, then into my examples; I have no behavior of my own.
- The grouped, stacked and horizontal charts show the same kind of data: the less they differ, the better the API.

## Usage

I have no instances: evaluate and inspect my class-side examples. `MRBarPlot class` has the examples of the single settings, such as one color per bar or the interaction.
"
Class {
	#name : 'MRBarPlotExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Bar',
	#package : 'Miroplo',
	#tag : 'Bar'
}

{ #category : 'examples' }
MRBarPlotExamples class >> examplePenguinsByIslandAndSex [
	"The mean body mass of the penguins of each island, males beside females, as in the documentation of seaborn.barplot without the error bars."
	"
	self examplePenguinsByIslandAndSex show: 'examplePenguinsByIslandAndSex' 
	"
	<example>
	| bars chart figure |
	bars := MRBarPlot categories: #( 'Torgersen' 'Biscoe' 'Dream' ).
	bars
		addSeries: 'Male' heightValues: #( 4034.78 5104.52 3987.10 );
		addSeries: 'Female' heightValues: #( 3395.83 4319.38 3446.31 ).

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Mean body mass (g) of the penguins by island';
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotExamples class >> examplePenguinsGrouped [
	"Three measures of three penguin species: the bars of a species are side by side, with its name below them."
	"self examplePenguinsGrouped show: "
	<example>

	| bars chart figure |
	bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Bill Depth' heightValues: #( 18.35 18.43 14.98 );
		addSeries: 'Bill Length' heightValues: #( 38.79 48.83 47.50 );
		addSeries: 'Flipper Length' heightValues: #( 189.95 195.82 217.19 );
		width: 0.75.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Penguin attributes by species';
		yLimits: #( 0 250 );
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotExamples class >> examplePenguinsHorizontal [
	"The chart of `MRBarPlotExamples class>>examplePenguinsGrouped` turned sideways: the species are on the y axis and the bars grow to the right."

	<example>
	| bars chart figure |
	bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Bill Depth' heightValues: #( 18.35 18.43 14.98 );
		addSeries: 'Bill Length' heightValues: #( 38.79 48.83 47.50 );
		addSeries: 'Flipper Length' heightValues: #( 189.95 195.82 217.19 );
		width: 0.75;
		beHorizontal.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Penguin attributes by species';
		xLimits: #( 0 250 );
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotExamples class >> examplePenguinsStacked [
	"The number of penguins of each species below and above their average body mass: the bars of the second series start where the ones of the first end. The group width of 1 is shared by the two series, giving columns half a unit wide."

	<example>
	| bars chart figure |
	bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Below' heightValues: #( 70 31 58 );
		addSeries: 'Above' heightValues: #( 82 37 66 );
		width: 1;
		beStacked.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Number of penguins with above average body mass';
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]
