"
I hold the dot plots of the Plotly gallery (https://plotly.com/python/dot-plots/), with Plotly's data, so that the dot plot API of `MRDotIntervalPlot` can be compared with Plotly's. I am the dot plot counterpart of `MRLinePlotPlotlyExamples` and `MRBarPlotPlotlyExamples`.

## Examples

```
MRDotIntervalPlotPlotlyExamples exampleBasicDotPlot.
MRDotIntervalPlotPlotlyExamples exampleGenderEarnings.
MRDotIntervalPlotPlotlyExamples exampleGenderEarningsGraphObjects.
MRDotIntervalPlotPlotlyExamples exampleStyledCategoricalDotPlot
```

## Design Rationale

- Each example builds its chart with a `basePlotly…` method, then its figure (`MRFigure`). The `basePlotly…` methods are marked `<baseExampleOf: #MRDotIntervalPlot>`, so the studio (`MRStudioPresenter`) lists them among the base examples of `MRDotIntervalPlot`; they keep their data inline since the studio copies their body as code.
- A Plotly scatter trace with categories on y is one series added with `MRDotIntervalPlot>>addSeries:values:`, without interval, and `width: 0` puts all the traces on the line of their category. Plotly's `marker.symbol`, `marker.size`, `marker.color` and `marker.line` are `marker:`, `markerSize:`, `color:` and `markerEdgeColor:` / `markerEdgeWidth:`.
- The Basic Dot Plot uses `px.data.medals_long()`, whose values come from Plotly's `medals.csv.gz`: South Korea 24, 13 and 11, China 10, 15 and 8, Canada 9, 12 and 12 gold, silver and bronze medals.
- When Miroplo cannot yet draw everything Plotly shows, the example says what is missing in its comment: Plotly's own palette, the legend outside the plot, hiding the grid of one axis, and the axis line and outside ticks of the styled example.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRDotIntervalPlotPlotlyExamples',
	#superclass : 'Object',
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'base examples' }
MRDotIntervalPlotPlotlyExamples class >> basePlotlyBasicDotPlot [

	<baseExampleOf: #MRDotIntervalPlot>
	| plot |
	"px.scatter(df, y=""nation"", x=""count"", color=""medal"", symbol=""medal""): every series on the line of its nation."
	plot := MRDotIntervalPlot categories: #( 'South Korea' 'China' 'Canada' ).
	plot
		width: 0;
		markerSize: 10.
	(plot addSeries: 'gold' values: #( 24 10 9 )) marker: MRMarker circle.
	(plot addSeries: 'silver' values: #( 13 15 12 )) marker: MRMarker diamond.
	(plot addSeries: 'bronze' values: #( 11 8 12 )) marker: MRMarker square.
	^ MRChart new
		  addPlotter: plot;
		  xLabel: 'count';
		  yLabel: 'nation';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRDotIntervalPlotPlotlyExamples class >> basePlotlyGenderEarnings [

	<baseExampleOf: #MRDotIntervalPlot>
	| plot |
	plot := MRDotIntervalPlot categories: #( 'Brown' 'NYU' 'Notre Dame' 'Cornell' 'Tufts' 'Yale' 'Dartmouth' 'Chicago' 'Columbia' 'Duke' 'Georgetown' 'Princeton' 'U.Penn' 'Stanford' 'MIT' 'Harvard' ).
	plot width: 0.
	plot addSeries: 'Men' values: #( 92 94 100 107 112 114 114 118 119 124 131 137 141 151 152 165 ).
	plot addSeries: 'Women' values: #( 72 67 73 80 76 79 84 78 86 93 94 90 92 96 94 112 ).
	^ MRChart new
		  addPlotter: plot;
		  title: 'Gender Earnings Disparity';
		  xLabel: 'Annual Salary (in thousands)';
		  yLabel: 'school';
		  legend;
		  legendLocation: #lowerRight;
		  yourself
]

{ #category : 'base examples' }
MRDotIntervalPlotPlotlyExamples class >> basePlotlyGenderEarningsGraphObjects [

	<baseExampleOf: #MRDotIntervalPlot>
	| plot |
	plot := MRDotIntervalPlot categories: #( 'Brown' 'NYU' 'Notre Dame' 'Cornell' 'Tufts' 'Yale' 'Dartmouth' 'Chicago' 'Columbia' 'Duke' 'Georgetown' 'Princeton' 'U.Penn' 'Stanford' 'MIT' 'Harvard' ).
	plot
		width: 0;
		markerSize: 12.
	(plot addSeries: 'Women' values: #( 72 67 73 80 76 79 84 78 86 93 94 90 92 96 94 112 ))
		color: (Color r: 220 g: 20 b: 60 range: 255).
	(plot addSeries: 'Men' values: #( 92 94 100 107 112 114 114 118 119 124 131 137 141 151 152 165 ))
		color: (Color r: 255 g: 215 b: 0 range: 255).
	^ MRChart new
		  addPlotter: plot;
		  title: 'Gender Earnings Disparity';
		  xLabel: 'Annual Salary (in thousands)';
		  yLabel: 'School';
		  legend;
		  legendLocation: #lowerRight;
		  yourself
]

{ #category : 'base examples' }
MRDotIntervalPlotPlotlyExamples class >> basePlotlyStyledCategoricalDotPlot [

	<baseExampleOf: #MRDotIntervalPlot>
	| plot |
	plot := MRDotIntervalPlot categories: #( 'Switzerland (2011)' 'Chile (2013)' 'Japan (2014)' 'United States (2012)' 'Slovenia (2014)' 'Canada (2011)' 'Poland (2010)' 'Estonia (2015)' 'Luxembourg (2013)' 'Portugal (2011)' ).
	plot
		width: 0;
		markerSize: 16.
	(plot addSeries: 'Percent of estimated voting age population' values: #( 40 45.7 52 53.6 54.1 54.2 54.5 54.7 55.1 56.6 ))
		color: ((Color r: 156 g: 165 b: 196 range: 255) alpha: 0.95);
		markerEdgeColor: (Color r: 156 g: 165 b: 196 range: 255).
	(plot addSeries: 'Percent of estimated registered voters' values: #( 49.1 42 52.7 84.3 51.7 61.1 55.3 64.2 91.1 58.9 ))
		color: ((Color r: 204 g: 204 b: 204 range: 255) alpha: 0.95);
		markerEdgeColor: (Color r: 217 g: 217 b: 217 range: 255).
	^ MRChart new
		  addPlotter: plot;
		  title: 'Votes cast for ten lowest voting age population in OECD countries';
		  xTicks: (40 to: 90 by: 10);
		  legend;
		  legendLocation: #lowerRight;
		  yourself
]

{ #category : 'examples' }
MRDotIntervalPlotPlotlyExamples class >> exampleBasicDotPlot [

	<example>
	^ self figureOf: self basePlotlyBasicDotPlot
]

{ #category : 'examples' }
MRDotIntervalPlotPlotlyExamples class >> exampleGenderEarnings [

	<example>
	^ self figureOf: self basePlotlyGenderEarnings
]

{ #category : 'examples' }
MRDotIntervalPlotPlotlyExamples class >> exampleGenderEarningsGraphObjects [

	<example>
	^ self figureOf: self basePlotlyGenderEarningsGraphObjects
]

{ #category : 'examples' }
MRDotIntervalPlotPlotlyExamples class >> exampleStyledCategoricalDotPlot [

	<example>
	^ self figureOf: self basePlotlyStyledCategoricalDotPlot
]

{ #category : 'private' }
MRDotIntervalPlotPlotlyExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]
