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
	"The mean body mass of the penguins of each island, males beside females, as in the documentation of seaborn.barplot without the error bars. With two bars per island, no bar is above the middle of its group: the chart names the islands, not a bar plot."
	"self examplePenguinsByIslandAndSex show: 'bar Colors' "
	<example>
	| islands positions width males females chart figure |
	islands := #( 'Torgersen' 'Biscoe' 'Dream' ).
	positions := #( 0 1 2 ).
	width := 0.4.

	males := MRBarPlot barXValues: positions - (width / 2) heightValues: #( 4034.78 5104.52 3987.10 ).
	males
		width: width;
		label: 'Male'.

	females := MRBarPlot barXValues: positions + (width / 2) heightValues: #( 3395.83 4319.38 3446.31 ).
	females
		width: width;
		label: 'Female'.

	chart := MRChart new.
	chart
		addPlotter: males;
		addPlotter: females;
		title: 'Mean body mass (g) of the penguins by island';
		xTicks: positions;
		xTickFormatter: [ :position | islands at: position + 1 ];
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotExamples class >> examplePenguinsGrouped [
	"Three measures of three penguin species: the bars of a species are side by side, with its name below them. Each measure is a bar plot, shifted by hand."

	"self examplePenguinsGrouped show: 'bar Colors'"
	
	<example>
	| species positions width depths lengths flippers chart figure |
	species := #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	positions := #( 0 1 2 ).
	width := 0.25.

	depths := MRBarPlot barXValues: positions heightValues: #( 18.35 18.43 14.98 ).
	depths
		width: width;
		label: 'Bill Depth'.

	lengths := MRBarPlot barXValues: positions + width heightValues: #( 38.79 48.83 47.50 ).
	lengths
		width: width;
		label: 'Bill Length';
		tickLabel: species.

	flippers := MRBarPlot barXValues: positions + (2 * width) heightValues: #( 189.95 195.82 217.19 ).
	flippers
		width: width;
		label: 'Flipper Length'.

	chart := MRChart new.
	chart
		addPlotter: depths;
		addPlotter: lengths;
		addPlotter: flippers;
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
	| species positions thickness depths lengths flippers chart figure |
	species := #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	positions := #( 0 1 2 ).
	thickness := 0.25.

	depths := MRBarPlot barhYValues: positions widthValues: #( 18.35 18.43 14.98 ).
	depths
		width: thickness;
		label: 'Bill Depth'.

	lengths := MRBarPlot barhYValues: positions + thickness widthValues: #( 38.79 48.83 47.50 ).
	lengths
		width: thickness;
		label: 'Bill Length';
		tickLabel: species.

	flippers := MRBarPlot barhYValues: positions + (2 * thickness) widthValues: #( 189.95 195.82 217.19 ).
	flippers
		width: thickness;
		label: 'Flipper Length'.

	chart := MRChart new.
	chart
		addPlotter: depths;
		addPlotter: lengths;
		addPlotter: flippers;
		title: 'Penguin attributes by species';
		xLimits: #( 0 250 );
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotExamples class >> examplePenguinsStacked [
	"The number of penguins of each species below and above their average body mass: the second bar plot starts where the first one ends."

	<example>
	| species belowCounts below above chart figure |
	species := #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	belowCounts := #( 70 31 58 ).

	below := MRBarPlot barXValues: species heightValues: belowCounts.
	below
		width: 0.5;
		label: 'Below'.

	above := MRBarPlot barXValues: species heightValues: #( 82 37 66 ).
	above
		width: 0.5;
		label: 'Above';
		bottom: belowCounts.

	chart := MRChart new.
	chart
		addPlotter: below;
		addPlotter: above;
		title: 'Number of penguins with above average body mass';
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]
