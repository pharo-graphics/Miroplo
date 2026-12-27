"
I gather the heatmaps of the seaborn documentation of `heatmap`, drawn with `MRHeatmapPlot` on the flights: the passengers (thousands) of each month, one row per month, of each year from 1949 to 1960, one column per year.

## Examples

```
MRHeatmapPlotSeabornExamples exampleFlightsAnnotated.
MRHeatmapPlotSeabornExamples exampleMonthCorrelations
```

## Design Rationale

- My `base…` methods carry `<baseExampleOf: #MRHeatmapPlot>`, so that the Studio lists them with the base examples of `MRHeatmapPlot`.
- The passengers are read from `MRLinePlotSeabornExamples`, not copied.
- I color with `MRInterpolatedPalette class>>rocket`, an approximation of the default color map of seaborn. Seaborn switches to its icefire map when a center is given; I use the red to blue map of `MRHeatmapPlot class>>divergingMap` instead.
- The correlations of the months are computed when asked, and their upper triangle is missing (nil), as seaborn's mask.
"
Class {
	#name : 'MRHeatmapPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Heatmap',
	#package : 'Miroplo',
	#tag : 'Heatmap'
}

{ #category : 'examples' }
MRHeatmapPlotSeabornExamples class >> baseSeabornFlights [
	"The passengers of each month and year: seaborn's heatmap(flights)."

	<baseExampleOf: #MRHeatmapPlot>
	^ self chartOf: self flights
]

{ #category : 'examples' }
MRHeatmapPlotSeabornExamples class >> baseSeabornFlightsAnnotated [
	"The same heatmap with the numbers in the cells and thin white edges between them: seaborn's annot=True, fmt='d', linewidths=.5."

	<baseExampleOf: #MRHeatmapPlot>
	^ self chartOf: (self flights
		   showAmounts;
		   edgeColor: Color white;
		   lineWidth: 0.5;
		   yourself)
]

{ #category : 'examples' }
MRHeatmapPlotSeabornExamples class >> baseSeabornFlightsCentered [
	"The months above and below January 1955 in diverging colors: seaborn's center=flights.loc['Jan', 1955]."

	<baseExampleOf: #MRHeatmapPlot>
	^ self chartOf: (self flights
		   colorMap: MRHeatmapPlot divergingMap;
		   center: (MRLinePlotSeabornExamples flightsPassengersByMonth first at: 7);
		   yourself)
]

{ #category : 'examples' }
MRHeatmapPlotSeabornExamples class >> baseSeabornFlightsSquare [
	"The same heatmap in square cells, framed by thin lines: seaborn's square=True, linewidths=1, linecolor='white'."

	<baseExampleOf: #MRHeatmapPlot>
	^ self chartOf: (self flights
		   squareCells;
		   edgeColor: Color white;
		   lineWidth: 1;
		   yourself)
]

{ #category : 'private - demo' }
MRHeatmapPlotSeabornExamples class >> chartOf: aHeatmap [
	"Answer a chart of aHeatmap with its color bar, labeled as seaborn labels it."

	| chart |
	chart := MRChart new.
	chart addColorBarFor: (chart addPlotter: aHeatmap).
	^ chart
		  xLabel: 'year';
		  yLabel: 'month';
		  yourself
]

{ #category : 'examples' }
MRHeatmapPlotSeabornExamples class >> exampleFlightsAnnotated [

	<example>
	^ self figureOf: self baseSeabornFlightsAnnotated
]

{ #category : 'examples' }
MRHeatmapPlotSeabornExamples class >> exampleFlightsSquare [

	<example>
	^ self figureOf: self baseSeabornFlightsSquare
]

{ #category : 'private - demo' }
MRHeatmapPlotSeabornExamples class >> figureOf: aChart [

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - demo' }
MRHeatmapPlotSeabornExamples class >> flights [
	"Answer a heatmap of the passengers of each month and year, colored with rocket."

	^ (MRHeatmapPlot matrix: MRLinePlotSeabornExamples flightsPassengersByMonth)
		  rowNames: self monthNames;
		  columnNames: (MRLinePlotSeabornExamples flightsYears collect: [ :each | each printString ]);
		  colorMap: MRInterpolatedPalette rocket;
		  yourself
]

{ #category : 'data' }
MRHeatmapPlotSeabornExamples class >> monthNames [

	^ #( 'Jan' 'Feb' 'Mar' 'Apr' 'May' 'Jun' 'Jul' 'Aug' 'Sep' 'Oct' 'Nov' 'Dec' )
]
