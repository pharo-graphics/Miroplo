"
I hold the line charts of the Plotly gallery (https://plotly.com/javascript/line-charts/, and the Style Line Plots section of https://plotly.com/python/line-charts/), one example per section Miroplo can draw, with Plotly's data, so that Miroplo's line API (`MRLine`) can be compared with Plotly's. I am the line counterpart of `MRBarPlotPlotlyExamples` and `MRHistogramPlotlyExamples`.

## Examples

```
MRLinePlotlyExamples exampleBasic.
MRLinePlotlyExamples exampleLineAndScatter.
MRLinePlotlyExamples exampleLineAndScatterStyling.
MRLinePlotlyExamples exampleStylingLinePlot.
MRLinePlotlyExamples exampleTitles.
MRLinePlotlyExamples exampleLineDash.
MRLinePlotlyExamples exampleStyledTemperatures.
MRLinePlotlyExamples exampleLabelledLines
```

## Design Rationale

- Each example builds its chart with a `basePlotly…` method, then its figure (`MRFigure`). The `basePlotly…` methods are marked `<baseExampleOf: #MRLine>`: they are listed among the base examples of `MRLine`, in the studio (`MRStudioPresenter`) next to `MRLine class>>baseSine`. A Plotly trace is one `MRLine`, so they answer a chart holding one line per trace, and name their classes, since the studio copies their body as code.
- The data are Plotly's literal arrays. Plotly names unnamed traces `trace 0`, `trace 1`…: the examples give these names with `label:`.
- When Miroplo cannot yet draw everything Plotly shows, the example draws what it can and its comment says what is missing: the list of what remains to do.
- Plotly's `mode` 'lines' is the default of a line, 'markers' is `marker:` with `hideLine`, 'lines+markers' is `marker:`; `line.dash` 'dash', 'dot' and 'dashdot' are `lineStyleDashed`, `lineStyleDotted` and `lineStyleDashdot`; `line.width`, `marker.size` and the colors are `lineWidth:`, `markerSize:` and `color:`; a fixed axis `range` is `xLimits:` and `yLimits:`.
- Left out: the Python sections on Plotly Express datasets (gapminder, stocks: data frames and date axes), sparklines (facets), the Colored and Styled Scatter Plot (a scatter plot), Line Shape Options (spline, hv, vh, hvh and vhv interpolation), Connect Gaps Between Data (missing values), Filled Lines (bands around a line), and Dash.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRLinePlotlyExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Line',
	#package : 'Miroplo',
	#tag : 'Line'
}

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyBasic [
	"Plotly Basic Line Plot: two traces over the same four x values."

	<baseExampleOf: #MRLine>
	^ MRChart new
		"type: 'scatter' with its default mode, lines: one MRLine per trace."
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
			"Plotly names unnamed traces trace 0, trace 1..."
			label: 'trace 0';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 16 5 11 9 ))
			label: 'trace 1';
			yourself);
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyConnectedScatter [
	"Plotly (Python) Connected Scatterplots: the trajectory of Botswana and Canada from 1952 to 2007 through life expectancy and GDP per capita (gapminder), the points joined in the order of the years, each point labeled with its year."

	<baseExampleOf: #MRLine>
	| years |
	years := (1952 to: 2007 by: 5) collect: [ :each | each printString ].
	^ MRChart new
		"px.line(df, x=""lifeExp"", y=""gdpPercap"", color=""country"", text=""year""): one line per country, its points in the order of the years, not of x."
		addPlotter: ((MRLine
			  xValues: #( 47.622 49.618 51.52 53.298 56.024 59.319 61.484 63.622 62.745 52.556 46.634 50.728 )
			  yValues: #( 851.2411407 918.2325349 983.6539764 1214.709294 2263.611114 3214.857818 4551.14215 6205.88385 7954.111645 8647.142313 11003.60508 12569.85177 ))
			label: 'Botswana';
			texts: years;
			"fig.update_traces(textposition=""bottom right"")"
			textPosition: #bottomRight;
			yourself);
		addPlotter: ((MRLine
			  xValues: #( 68.75 69.96 71.3 72.13 72.88 74.21 75.76 76.86 77.95 78.61 79.77 80.653 )
			  yValues: #( 11367.16112 12489.95006 13462.48555 16076.58803 18970.57086 22090.88306 22898.79214 26626.51503 26342.88426 28954.92589 33328.96507 36319.23501 ))
			label: 'Canada';
			texts: years;
			textPosition: #bottomRight;
			yourself);
		"Plotly Express names the axes after the columns."
		xLabel: 'lifeExp';
		yLabel: 'gdpPercap';
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyLabelledLines [
	"Plotly Labelling Lines with Annotations, partly: the main source for news from 2001 to 2013, the Internet line thicker. Missing: the annotations giving the name and the first value at the left end of each line and the last value at its right end, the markers at the ends, and the hidden y axis."

	<baseExampleOf: #MRLine>
	^ MRChart new
		"Plotly skips 2012 in its x values."
		addPlotter: ((MRLine xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 74 82 80 74 73 72 74 70 70 66 66 69 ))
			color: (Color r: 67 g: 67 b: 67 range: 255);
			lineWidth: 2;
			label: 'Television';
			yourself);
		addPlotter: ((MRLine xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 45 42 50 46 36 36 34 35 32 31 31 28 ))
			color: (Color r: 115 g: 115 b: 115 range: 255);
			lineWidth: 2;
			label: 'Newspaper';
			yourself);
		addPlotter: ((MRLine xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 13 14 20 24 20 24 24 40 35 41 43 50 ))
			"The line to look at: in blue and twice as wide."
			color: (Color r: 49 g: 130 b: 189 range: 255);
			lineWidth: 4;
			label: 'Internet';
			yourself);
		addPlotter: ((MRLine xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 18 21 18 21 16 14 13 18 17 16 19 23 ))
			color: (Color r: 189 g: 189 b: 189 range: 255);
			lineWidth: 2;
			label: 'Radio';
			yourself);
		title: 'Main Source for News';
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyLineAndScatter [
	"Plotly Line and Scatter Plot, with the names of Adding Names to Line and Scatter Plot: markers, lines, and both."

	<baseExampleOf: #MRLine>
	^ MRChart new
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
			"mode: 'markers': a marker and no line."
			marker: MRMarker circle;
			hideLine;
			label: 'Scatter';
			yourself);
		"mode: 'lines': the default of a line."
		addPlotter: ((MRLine xValues: #( 2 3 4 5 ) yValues: #( 16 5 11 9 ))
			label: 'Lines';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
			"mode: 'lines+markers'."
			marker: MRMarker circle;
			label: 'Scatter + Lines';
			yourself);
		title: 'Line and Scatter Plot';
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyLineAndScatterStyling [
	"Plotly Line and Scatter Styling: the colors and sizes of the markers and the lines."

	<baseExampleOf: #MRLine>
	^ MRChart new
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
			marker: MRMarker circle;
			"mode: 'markers': a marker and no line."
			hideLine;
			"marker: { color: 'rgb(219, 64, 82)', size: 12 }."
			color: (Color r: 219 g: 64 b: 82 range: 255);
			markerSize: 12;
			yourself);
		addPlotter: ((MRLine xValues: #( 2 3 4 5 ) yValues: #( 16 5 11 9 ))
			"line: { color: 'rgb(55, 128, 191)', width: 3 }."
			color: (Color r: 55 g: 128 b: 191 range: 255);
			lineWidth: 3;
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
			marker: MRMarker circle;
			"The marker and the line in rgb(128, 0, 128), markers of 8, a line of 1."
			color: (Color r: 128 g: 0 b: 128 range: 255);
			markerSize: 8;
			lineWidth: 1;
			yourself);
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyLineDash [
	"Plotly Line Dash: four lines of width 4, solid, dash-dotted, solid and dotted, in fixed axis ranges."

	<baseExampleOf: #MRLine>
	^ MRChart new
		addPlotter: ((MRLine xValues: #( 1 2 3 4 5 ) yValues: #( 1 3 2 3 1 ))
			"dash: 'solid'."
			lineStyleSolid;
			lineWidth: 4;
			label: 'Solid';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 5 ) yValues: #( 6 8 7 8 6 ))
			"dash: 'dashdot'."
			lineStyleDashdot;
			lineWidth: 4;
			label: 'dashdot';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 5 ) yValues: #( 11 13 12 13 11 ))
			lineStyleSolid;
			lineWidth: 4;
			label: 'Solid';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 5 ) yValues: #( 16 18 17 18 16 ))
			"dash: 'dot'."
			lineStyleDotted;
			lineWidth: 4;
			label: 'dot';
			yourself);
		"xaxis range [0.75, 5.25] and yaxis range [0, 18.5], autorange false."
		xLimits: #( 0.75 5.25 );
		yLimits: #( 0 18.5 );
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyStyledTemperatures [
	"Plotly (Python) Style Line Plots: the average high and low temperatures in New York in 2014, 2007 and 2000, a year per line style."

	<baseExampleOf: #MRLine>
	^ MRChart new
		"2014: solid lines, firebrick for the highs and royalblue for the lows, all of width 4."
		addPlotter: ((MRLine xValues: (1 to: 12) asArray yValues: #( 28.8 28.5 37.0 56.8 69.7 79.7 78.5 77.8 74.1 62.6 45.3 39.9 ))
			color: (Color r: 178 g: 34 b: 34 range: 255);
			lineWidth: 4;
			label: 'High 2014';
			yourself);
		addPlotter: ((MRLine xValues: (1 to: 12) asArray yValues: #( 12.7 14.3 18.6 35.5 49.9 58.0 60.0 58.6 51.7 45.2 32.2 29.1 ))
			color: (Color r: 65 g: 105 b: 225 range: 255);
			lineWidth: 4;
			label: 'Low 2014';
			yourself);
		"2007: dash='dash'."
		addPlotter: ((MRLine xValues: (1 to: 12) asArray yValues: #( 36.5 26.6 43.6 52.3 71.5 81.4 80.5 82.2 76.0 67.3 46.1 35.0 ))
			color: (Color r: 178 g: 34 b: 34 range: 255);
			lineWidth: 4;
			lineStyleDashed;
			label: 'High 2007';
			yourself);
		addPlotter: ((MRLine xValues: (1 to: 12) asArray yValues: #( 23.6 14.0 27.0 36.8 47.6 57.7 58.9 61.2 53.3 48.5 31.0 23.6 ))
			color: (Color r: 65 g: 105 b: 225 range: 255);
			lineWidth: 4;
			lineStyleDashed;
			label: 'Low 2007';
			yourself);
		"2000: dash='dot'."
		addPlotter: ((MRLine xValues: (1 to: 12) asArray yValues: #( 32.5 37.6 49.9 53.0 69.1 75.4 76.5 76.6 70.7 60.6 45.1 29.3 ))
			color: (Color r: 178 g: 34 b: 34 range: 255);
			lineWidth: 4;
			lineStyleDotted;
			label: 'High 2000';
			yourself);
		addPlotter: ((MRLine xValues: (1 to: 12) asArray yValues: #( 13.8 22.3 32.5 37.2 49.9 56.1 57.7 58.3 51.2 42.8 31.6 15.9 ))
			color: (Color r: 65 g: 105 b: 225 range: 255);
			lineWidth: 4;
			lineStyleDotted;
			label: 'Low 2000';
			yourself);
		"The months are the x values, named by the tick labels; Plotly turns them when they do not fit."
		xTicks: (1 to: 12) asArray labels: #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' );
		xTickLabelAngle: 45;
		title: 'Average High and Low Temperatures in New York';
		xLabel: 'Month';
		yLabel: 'Temperature (degrees F)';
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyStylingLinePlot [
	"Plotly Styling Line Plot: a thick red line and a thin blue one."

	<baseExampleOf: #MRLine>
	^ MRChart new
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
			"line: { color: 'rgb(219, 64, 82)', width: 3 }."
			color: (Color r: 219 g: 64 b: 82 range: 255);
			lineWidth: 3;
			label: 'Red';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
			"line: { color: 'rgb(55, 128, 191)', width: 1 }."
			color: (Color r: 55 g: 128 b: 191 range: 255);
			lineWidth: 1;
			label: 'Blue';
			yourself);
		legend;
		yourself
]

{ #category : 'base examples' }
MRLinePlotlyExamples class >> basePlotlyTitles [
	"Plotly Graph and Axes Titles: the three traces of Line and Scatter Plot under a title and axis titles."

	<baseExampleOf: #MRLine>
	^ MRChart new
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
			marker: MRMarker circle;
			hideLine;
			label: 'Scatter';
			yourself);
		addPlotter: ((MRLine xValues: #( 2 3 4 5 ) yValues: #( 16 5 11 9 ))
			label: 'Lines';
			yourself);
		addPlotter: ((MRLine xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
			marker: MRMarker circle;
			label: 'Scatter and Lines';
			yourself);
		"layout title, xaxis title and yaxis title."
		title: 'Title of the Graph';
		xLabel: 'x-axis title';
		yLabel: 'y-axis title';
		legend;
		yourself
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleBasic [
	"Plotly: Basic Line Plot. Complete."

	<example>
	^ self figureOf: self basePlotlyBasic
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleLabelledLines [
	"Plotly: Labelling Lines with Annotations. Partial: no annotations at the ends of the lines, no end markers, the y axis shown."

	<example>
	^ self figureOf: self basePlotlyLabelledLines
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleLineAndScatter [
	"Plotly: Line and Scatter Plot, and Adding Names to Line and Scatter Plot. mode 'markers' is marker: with hideLine. Complete."

	<example>
	^ self figureOf: self basePlotlyLineAndScatter
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleLineAndScatterStyling [
	"Plotly: Line and Scatter Styling. Complete."

	<example>
	^ self figureOf: self basePlotlyLineAndScatterStyling
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleLineDash [
	"Plotly: Line Dash. Complete, except the legend in reversed order and its font size."

	<example>
	^ self figureOf: self basePlotlyLineDash
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleStyledTemperatures [
	"Plotly (Python): Style Line Plots. Complete."

	<example>
	^ self figureOf: self basePlotlyStyledTemperatures
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleStylingLinePlot [
	"Plotly: Styling Line Plot. Complete, except the size of the figure (500 by 500)."

	<example>
	^ self figureOf: self basePlotlyStylingLinePlot
]

{ #category : 'examples' }
MRLinePlotlyExamples class >> exampleTitles [
	"Plotly: Graph and Axes Titles. Complete."

	<example>
	^ self figureOf: self basePlotlyTitles
]

{ #category : 'private' }
MRLinePlotlyExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]
