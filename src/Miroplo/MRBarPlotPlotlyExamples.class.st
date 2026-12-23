"
I hold the bar charts of the Plotly gallery (https://plotly.com/javascript/bar-charts/), one example per section, with Plotly's data, so that Miroplo's bar API can be compared with Plotly's.

## Examples

```
MRBarPlotPlotlyExamples exampleBasic.
MRBarPlotPlotlyExamples exampleGrouped.
MRBarPlotPlotlyExamples exampleStacked.
MRBarPlotPlotlyExamples exampleColoredAndStyled.
MRBarPlotPlotlyExamples exampleWaterfall
```

## Design Rationale

- Each example builds its plot with a `basePlotly…` method, then its chart and figure (`MRFigure`). The `basePlotly…` methods are marked `<baseExampleOf: #MRBarPlot>`: they are listed among the base examples of `MRBarPlot`, in the studio (`MRStudioPresenter`) next to `MRBarPlot class>>baseFruitSupply`. They answer the plot only: the chart settings (title, legend) are set in the studio.
- When Miroplo cannot yet draw everything Plotly shows (rotated tick labels, axis titles, hover text...), the example draws what it can and its comment says what is missing: the list of what remains to do.
- Plotly's `bargap` is `1 - width:`, its `bargroupgap` is `barGap:`. Plotly's per bar `width` is `barWidth:`, which is also the width of a stacked column. Plotly's stack and relative bar modes are both `beStacked`, which stacks the values by sign.
- The sections Individual Bar Base and Rounded Corners are left out on purpose.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRBarPlotPlotlyExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Bar',
	#package : 'Miroplo',
	#tag : 'Bar'
}

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyBasic [
	"Plotly Basic Bar Chart: three animals."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories: #( 'giraffes' 'orangutans' 'monkeys' ).
	bars addSeries: 'animals' heightValues: #( 20 14 23 ).
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyColoredAndStyled [
	"Plotly Colored and Styled Bar Chart: the US export of plastic scrap per year, with gaps between and within the years."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot positions: (1995 to: 2012).
	bars
		addSeries: 'Rest of world' heightValues: #( 219 146 112 127 124 180 236 207 236 263 350 430 474 526 488 537 500 439 );
		addSeries: 'China' heightValues: #( 16 13 10 11 28 37 43 55 56 88 105 156 270 299 340 403 549 499 );
		width: 0.85;
		barGap: 0.1.
	bars series first color: (Color
		 r: 55
		 g: 83
		 b: 109
		 range: 255).
	bars series second color: (Color
		 r: 26
		 g: 118
		 b: 255
		 range: 255).
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyDirectLabels [
	"Plotly Bar Chart with Direct Labels: the sales of three products, translucent and outlined, with their values."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories: #( 'Product A' 'Product B' 'Product C' ).
	bars
		addSeries: 'sales' heightValues: #( 20 14 23 );
		alpha: 0.6;
		showValues.
	bars series first
		color: (Color
			 r: 158
			 g: 202
			 b: 225
			 range: 255);
		edgeColor: (Color
			 r: 8
			 g: 48
			 b: 107
			 range: 255);
		lineWidth: 1.5.
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyGrouped [
	"Plotly Grouped Bar Chart: the animals of two zoos."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories: #( 'giraffes' 'orangutans' 'monkeys' ).
	bars
		addSeries: 'SF Zoo' heightValues: #( 20 14 23 );
		addSeries: 'LA Zoo' heightValues: #( 12 18 29 ).
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyGroupedDirectLabels [
	"Plotly Grouped Bar Chart with Direct Labels: two series of sales, translucent and outlined, with their values."

	<baseExampleOf: #MRBarPlot>
	| bars edge |
	edge := Color
		        r: 8
		        g: 48
		        b: 107
		        range: 255.
	bars := MRBarPlot categories: #( 'Product A' 'Product B' 'Product C' ).
	bars
		addSeries: 'first' heightValues: #( 20 14 23 );
		addSeries: 'second' heightValues: #( 24 16 20 );
		showValues.
	bars series first
		color: (Color
			 r: 158
			 g: 202
			 b: 225
			 range: 255);
		alpha: 0.5;
		edgeColor: edge;
		lineWidth: 1.5.
	bars series second
		color: (Color
			 r: 58
			 g: 200
			 b: 225
			 range: 255);
		alpha: 0.5;
		edgeColor: edge;
		lineWidth: 1.5.
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyHoverText [
	"Plotly Bar Chart with Hover Text: the graphs made by six people, close bars."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories: #( 'Liam' 'Sophie' 'Jacob' 'Mia' 'William' 'Olivia' ).
	bars
		addSeries: 'graphs' heightValues: #( 8.0 8.0 12.0 12.0 13.0 20.0 );
		width: 0.95.
	bars series first color: (Color
		 r: 142
		 g: 124
		 b: 195
		 range: 255).
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyIndividualColors [
	"Plotly Customizing Individual Bar Colors: the least used feature in red."

	<baseExampleOf: #MRBarPlot>
	| bars gray |
	gray := Color
		        r: 204
		        g: 204
		        b: 204
		        range: 255.
	bars := MRBarPlot categories: #( 'Feature A' 'Feature B' 'Feature C' 'Feature D' 'Feature E' ).
	bars addSeries: 'use' heightValues: #( 20 14 23 25 22 ).
	bars series first colors: {
		gray.
		((Color
			  r: 222
			  g: 45
			  b: 38
			  range: 255) alpha: 0.8).
		gray.
		gray.
		gray }.
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyIndividualWidths [
	"Plotly Customizing Individual Bar Widths: numbers place the bars, one width per bar."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot positions: #( 1 2 3 5.5 10 ).
	bars
		addSeries: 'values' heightValues: #( 10 8 6 4 2 );
		width: #( 0.8 0.8 0.8 3.5 4 ).
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyRelative [
	"Plotly Bar Chart with Relative Barmode: four traces with negative values, stacked: the positive values go up from 0, the negative ones down."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot positions: #( 1 2 3 4 ).
	bars
		addSeries: 'Trace1' heightValues: #( 1 4 9 16 );
		addSeries: 'Trace2' heightValues: #( 6 -8 -4.5 8 );
		addSeries: 'Trace3' heightValues: #( -15 -3 4.5 -8 );
		addSeries: 'Trace4' heightValues: #( -1 3 -3 -4 );
		barWidth: 0.8;
		beStacked.
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyRotatedLabels [
	"Plotly Bar Chart with Rotated Labels: the sales of two products per month."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories: #( 'Jan' 'Feb' 'Mar' 'Apr' 'May' 'Jun' 'Jul' 'Aug' 'Sep' 'Oct' 'Nov' 'Dec' ).
	bars
		addSeries: 'Primary Product' heightValues: #( 20 14 25 16 18 22 19 15 12 16 14 17 );
		addSeries: 'Secondary Product' heightValues: #( 19 14 22 14 16 19 15 14 10 12 12 16 ).
	bars series first color: ((Color
		  r: 49
		  g: 130
		  b: 189
		  range: 255) alpha: 0.7).
	bars series second color: ((Color
		  r: 204
		  g: 204
		  b: 204
		  range: 255) alpha: 0.5).
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyStacked [
	"Plotly Stacked Bar Chart: the animals of two zoos, one on the other, in columns of 0.8."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories: #( 'giraffes' 'orangutans' 'monkeys' ).
	bars
		addSeries: 'SF Zoo' heightValues: #( 20 14 23 );
		addSeries: 'LA Zoo' heightValues: #( 12 18 29 );
		barWidth: 0.8;
		beStacked.
	^ bars
]

{ #category : 'base examples' }
MRBarPlotPlotlyExamples class >> basePlotlyWaterfall [
	"Plotly Waterfall Bar Chart: stacked series whose first one, transparent, lifts the others, with the amount of each column written in it."

	<baseExampleOf: #MRBarPlot>
	| bars |
	bars := MRBarPlot categories:
		        #( 'Product Revenue' 'Services Revenue' 'Total Revenue' 'Fixed Costs' 'Variable Costs' 'Total Costs' 'Total' ).
	bars
		addSeries: '_base' heightValues: #( 0 430 0 570 370 370 0 );
		addSeries: 'revenue' heightValues: #( 430 260 690 0 0 0 0 );
		addSeries: 'cost' heightValues: #( 0 0 0 120 200 320 0 );
		addSeries: 'profit' heightValues: #( 0 0 0 0 0 0 370 );
		barWidth: 0.8;
		beStacked;
		showValues.
	bars series first
		color: Color transparent;
		texts: #( '' '' '' '' '' '' '' ).
	(bars series at: 2) texts: #( '$430K' '$260K' '$690K' '' '' '' '' ).
	(bars series at: 3) texts: #( '' '' '' '$-120K' '$-200K' '$-320K' '' ).
	(bars series at: 4) texts: #( '' '' '' '' '' '' '$370K' ).
	{
		(2 -> (Color
			  r: 55
			  g: 128
			  b: 191
			  range: 255)).
		(3 -> (Color
			  r: 219
			  g: 64
			  b: 82
			  range: 255)).
		(4 -> (Color
			  r: 50
			  g: 171
			  b: 96
			  range: 255)) } do: [ :each |
			(bars series at: each key)
				color: (each value alpha: 0.7);
				edgeColor: each value;
				lineWidth: 2 ].
	^ bars
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleBasic [
	"Plotly: Basic Bar Chart. Complete."

	<example>
	| bars chart figure |
	bars := self basePlotlyBasic.

	chart := MRChart new.
	chart addPlotter: bars.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleColoredAndStyled [
	"Plotly: Colored and Styled Bar Chart. Plotly's bargap of 0.15 is width: 0.85, its bargroupgap of 0.1 is barGap: 0.1. Complete."

	<example>
	| bars chart figure |
	bars := self basePlotlyColoredAndStyled.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'US Export of Plastic Scrap';
		yLabel: 'USD (millions)';
		tickLabelFontSize: 14;
		tickLabelColor: (Color
			 r: 107
			 g: 107
			 b: 107
			 range: 255);
		legendLocation: #upperLeft;
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleDirectLabels [
	"Plotly: Bar Chart with Direct Labels. Complete: the values are written above the bars (Plotly puts them inside long bars). Plotly stacks its single trace, which changes nothing."

	<example>
	| bars chart figure |
	bars := self basePlotlyDirectLabels.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'January 2013 Sales Report'.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleGrouped [
	"Plotly: Grouped Bar Chart. Complete."

	<example>
	| bars chart figure |
	bars := self basePlotlyGrouped.

	chart := MRChart new.
	chart
		addPlotter: bars;
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleGroupedDirectLabels [
	"Plotly: Grouped Bar Chart with Direct Labels. Complete: the values are written above the bars, and each trace has its opacity, as Plotly's marker opacity, outline included."

	<example>
	| bars chart figure |
	bars := self basePlotlyGroupedDirectLabels.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'January 2013 Sales Report'.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleHoverText [
	"Plotly: Bar Chart with Hover Text. Plotly's bargap of 0.05 is width: 0.95, its tickangle of -45 is xTickLabelAngle: 45. Missing: the text shown when the mouse is over a bar ('4.17 below the mean'...), the Raleway font, the grid width."

	<example>
	| bars chart figure |
	bars := self basePlotlyHoverText.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Number of Graphs Made this Week';
		xTickLabelAngle: 45.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleIndividualColors [
	"Plotly: Customizing Individual Bar Colors. Complete."

	<example>
	| bars chart figure |
	bars := self basePlotlyIndividualColors.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Least Used Feature'.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleIndividualWidths [
	"Plotly: Customizing Individual Bar Widths. Complete: numbers place the bars, one width per bar."

	<example>
	| bars chart figure |
	bars := self basePlotlyIndividualWidths.

	chart := MRChart new.
	chart addPlotter: bars.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleRelative [
	"Plotly: Bar Chart with Relative Barmode: beStacked puts the positive values up from 0 and the negative ones down, on Plotly's zero line."

	<example>
	| bars chart figure |
	bars := self basePlotlyRelative.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Relative Barmode';
		xLabel: 'X axis';
		yLabel: 'Y axis';
		showYZeroLine;
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleRotatedLabels [
	"Plotly: Bar Chart with Rotated Labels. Plotly's tickangle of -45 is xTickLabelAngle: 45."

	<example>
	| bars chart figure |
	bars := self basePlotlyRotatedLabels.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: '2013 Sales Report';
		xTickLabelAngle: 45;
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleStacked [
	"Plotly: Stacked Bar Chart. Complete."

	<example>
	| bars chart figure |
	bars := self basePlotlyStacked.

	chart := MRChart new.
	chart
		addPlotter: bars;
		legend.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]

{ #category : 'examples' }
MRBarPlotPlotlyExamples class >> exampleWaterfall [
	"Plotly: Waterfall Bar Chart: stacked series whose first one, transparent, lifts the others; the amounts are the texts of the series, written in the columns. Missing: the background color, the names on two lines."

	<example>
	| bars chart figure |
	bars := self basePlotlyWaterfall.

	chart := MRChart new.
	chart
		addPlotter: bars;
		title: 'Annual Profit 2015'.

	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure
]
