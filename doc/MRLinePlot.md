# MRLinePlot

I am a line plot of a `MRChart`: a line through points given by their x and y values, with an optional marker at each point. The setters (`color:`, `lineWidth:`, `marker:`, `markerSize:`, `markerFaceColor:`, `markerEdgeColor:`, `markerEdgeWidth:`) set one property each, and `hideMarkers` removes the markers. The line style is chosen by a message (`lineStyleSolid`, `lineStyleDashed`, `lineStyleDotted`, `lineStyleDashdot`, see `TMRLineStyled`), and `hideLine` draws only the markers. `MRLinePlotPlotlyExamples` draws the line charts of the Plotly gallery with me.

## Examples

```
MRLinePlot exampleSine.
MRLinePlot examplePlotType.
MRLinePlot exampleFormats
```

## Design Rationale

- Seaborn's aggregating lineplot is not a class of its own: `MRLinePlot class>>meansOf:at:` draws the mean of the values of each x and, as a band, an `MRErrorInterval` around it (`showConfidenceIntervals`, the default, `showStandardDeviations`, `showStandardErrors`, as `MRDotIntervalPlot`); `bandFrom:to:` draws a band computed elsewhere; `showBand` / `hideBand`, `bandAlpha:`.
- My line is one `MRPolygonPatch` (open) through all the points, and each marker is a `MRMarkerPatch`, as in `MRScatterPlot`: interaction handlers (`whenPatch:do:`) can tell the line from the points.
- My defaults are 1.5 point wide lines, 6 point markers with 1 point edges, and dashes that grow with the width of the line (`dashPatterns`, in points for a one point line). Solid lines have projecting caps, dashed ones butt caps.
- Like all patches, mine are drawn above the grid.
- `texts:` writes a text next to each point, at the `textPosition:` (`#topCenter` by default): a `MRPointLabel` per point, given to the chart as my `annotations`.

## Usage

1. `MRLinePlot class>>xValues:yValues:` or `MRLinePlot class>>points:` creates me, and `MRChart>>addPlotter:` adds me to a chart, as `MRLinePlot class>>exampleFormats` does with three lines; see `MRPlotter` for the rest of the life cycle. `MRErrorBarPlot` adds error bars to my points.
2. My legend entry (`legendEntries`) is a short piece of my line with one marker in its middle.

## Invariants and Assumptions

- x and y have the same size (`xValues:yValues:` raises an error otherwise). Marker sizes are diameters in points, so a marker patch has an area of `markerSize squared`, as the `s` of `MRScatterPlot`.

## Base examples

### basePlotlyBasic



![basePlotlyBasic](images/MRLinePlotPlotlyExamples-basePlotlyBasic.png)

```smalltalk
| chart |
chart := MRChart new
	"type: 'scatter' with its default mode, lines: one MRLinePlot per trace."
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))

label: 'trace 0';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 16 5 11 9 ))
		label: 'trace 1';
		yourself);
	legend;
	yourself.
chart
```

### basePlotlyConnectedScatter



![basePlotlyConnectedScatter](images/MRLinePlotPlotlyExamples-basePlotlyConnectedScatter.png)

```smalltalk
| years chart |
years := (1952 to: 2007 by: 5) collect: [ :each | each printString ].
chart := MRChart new
	"px.line(df, x=""lifeExp"", y=""gdpPercap"", color=""country"", text=""year"", markers=True): one line per country, its points in the order of the years, not of x."
	addPlotter: ((MRLinePlot
		  xValues: #( 47.622 49.618 51.52 53.298 56.024 59.319 61.484 63.622 62.745 52.556 46.634 50.728 )
		  yValues: #( 851.2411407 918.2325349 983.6539764 1214.709294 2263.611114 3214.857818 4551.14215 6205.88385 7954.111645 8647.142313 11003.60508 12569.85177 ))
		label: 'Botswana';
		marker: MRMarker circle;
		markerSize: 8;
		texts: years;
		"fig.update_traces(textposition=""bottom right"")"
		textPosition: #bottomRight;
		yourself);
	addPlotter: ((MRLinePlot
		  xValues: #( 68.75 69.96 71.3 72.13 72.88 74.21 75.76 76.86 77.95 78.61 79.77 80.653 )
		  yValues: #( 11367.16112 12489.95006 13462.48555 16076.58803 18970.57086 22090.88306 22898.79214 26626.51503 26342.88426 28954.92589 33328.96507 36319.23501 ))
		label: 'Canada';
		marker: MRMarker circle;
		markerSize: 8;
		texts: years;
		textPosition: #bottomRight;
		yourself);

xLabel: 'lifeExp';
	yLabel: 'gdpPercap';
	legend;
	"At the upper right, the legend would hide the last points of Canada."
	legendLocation: #lowerRight;
	yourself.
chart
```

### basePlotlyLabelledLines



![basePlotlyLabelledLines](images/MRLinePlotPlotlyExamples-basePlotlyLabelledLines.png)

```smalltalk
| chart |
chart := MRChart new

addPlotter: ((MRLinePlot xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 74 82 80 74 73 72 74 70 70 66 66 69 ))
		color: (Color r: 67 g: 67 b: 67 range: 255);
		lineWidth: 2;
		label: 'Television';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 45 42 50 46 36 36 34 35 32 31 31 28 ))
		color: (Color r: 115 g: 115 b: 115 range: 255);
		lineWidth: 2;
		label: 'Newspaper';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 13 14 20 24 20 24 24 40 35 41 43 50 ))
		"The line to look at: in blue and twice as wide."
		color: (Color r: 49 g: 130 b: 189 range: 255);
		lineWidth: 4;
		label: 'Internet';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2013 ) yValues: #( 18 21 18 21 16 14 13 18 17 16 19 23 ))
		color: (Color r: 189 g: 189 b: 189 range: 255);
		lineWidth: 2;
		label: 'Radio';
		yourself);
	title: 'Main Source for News';
	legend;
	yourself.
chart
```

### basePlotlyLineAndScatter



![basePlotlyLineAndScatter](images/MRLinePlotPlotlyExamples-basePlotlyLineAndScatter.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
		"mode: 'markers': a marker and no line."
		marker: MRMarker circle;
		hideLine;
		label: 'Scatter';
		yourself);
	"mode: 'lines': the default of a line."
	addPlotter: ((MRLinePlot xValues: #( 2 3 4 5 ) yValues: #( 16 5 11 9 ))
		label: 'Lines';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
		"mode: 'lines+markers'."
		marker: MRMarker circle;
		label: 'Scatter + Lines';
		yourself);
	title: 'Line and Scatter Plot';
	legend;
	yourself.
chart
```

### basePlotlyLineAndScatterStyling



![basePlotlyLineAndScatterStyling](images/MRLinePlotPlotlyExamples-basePlotlyLineAndScatterStyling.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
		marker: MRMarker circle;
		"mode: 'markers': a marker and no line."
		hideLine;
		"marker: { color: 'rgb(219, 64, 82)', size: 12 }."
		color: (Color r: 219 g: 64 b: 82 range: 255);
		markerSize: 12;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 2 3 4 5 ) yValues: #( 16 5 11 9 ))
		"line: { color: 'rgb(55, 128, 191)', width: 3 }."
		color: (Color r: 55 g: 128 b: 191 range: 255);
		lineWidth: 3;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
		marker: MRMarker circle;
		"The marker and the line in rgb(128, 0, 128), markers of 8, a line of 1."
		color: (Color r: 128 g: 0 b: 128 range: 255);
		markerSize: 8;
		lineWidth: 1;
		yourself);
	yourself.
chart
```

### basePlotlyLineDash



![basePlotlyLineDash](images/MRLinePlotPlotlyExamples-basePlotlyLineDash.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 5 ) yValues: #( 1 3 2 3 1 ))
		"dash: 'solid'."
		lineStyleSolid;
		lineWidth: 4;
		label: 'Solid';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 5 ) yValues: #( 6 8 7 8 6 ))
		"dash: 'dashdot'."
		lineStyleDashdot;
		lineWidth: 4;
		label: 'dashdot';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 5 ) yValues: #( 11 13 12 13 11 ))
		lineStyleSolid;
		lineWidth: 4;
		label: 'Solid';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 5 ) yValues: #( 16 18 17 18 16 ))
		"dash: 'dot'."
		lineStyleDotted;
		lineWidth: 4;
		label: 'dot';
		yourself);
	"xaxis range [0.75, 5.25] and yaxis range [0, 18.5], autorange false."
	xLimits: #( 0.75 5.25 );
	yLimits: #( 0 18.5 );
	legend;
	yourself.
chart
```

### basePlotlyStyledTemperatures



![basePlotlyStyledTemperatures](images/MRLinePlotPlotlyExamples-basePlotlyStyledTemperatures.png)

```smalltalk
| chart |
chart := MRChart new
	"2014: solid lines, firebrick for the highs and royalblue for the lows, all of width 4."
	addPlotter: ((MRLinePlot xValues: (1 to: 12) asArray yValues: #( 28.8 28.5 37.0 56.8 69.7 79.7 78.5 77.8 74.1 62.6 45.3 39.9 ))
		color: (Color r: 178 g: 34 b: 34 range: 255);
		lineWidth: 4;
		label: 'High 2014';
		yourself);
	addPlotter: ((MRLinePlot xValues: (1 to: 12) asArray yValues: #( 12.7 14.3 18.6 35.5 49.9 58.0 60.0 58.6 51.7 45.2 32.2 29.1 ))
		color: (Color r: 65 g: 105 b: 225 range: 255);
		lineWidth: 4;
		label: 'Low 2014';
		yourself);
	"2007: dash='dash'."
	addPlotter: ((MRLinePlot xValues: (1 to: 12) asArray yValues: #( 36.5 26.6 43.6 52.3 71.5 81.4 80.5 82.2 76.0 67.3 46.1 35.0 ))
		color: (Color r: 178 g: 34 b: 34 range: 255);
		lineWidth: 4;
		lineStyleDashed;
		label: 'High 2007';
		yourself);
	addPlotter: ((MRLinePlot xValues: (1 to: 12) asArray yValues: #( 23.6 14.0 27.0 36.8 47.6 57.7 58.9 61.2 53.3 48.5 31.0 23.6 ))
		color: (Color r: 65 g: 105 b: 225 range: 255);
		lineWidth: 4;
		lineStyleDashed;
		label: 'Low 2007';
		yourself);
	"2000: dash='dot'."
	addPlotter: ((MRLinePlot xValues: (1 to: 12) asArray yValues: #( 32.5 37.6 49.9 53.0 69.1 75.4 76.5 76.6 70.7 60.6 45.1 29.3 ))
		color: (Color r: 178 g: 34 b: 34 range: 255);
		lineWidth: 4;
		lineStyleDotted;
		label: 'High 2000';
		yourself);
	addPlotter: ((MRLinePlot xValues: (1 to: 12) asArray yValues: #( 13.8 22.3 32.5 37.2 49.9 56.1 57.7 58.3 51.2 42.8 31.6 15.9 ))
		color: (Color r: 65 g: 105 b: 225 range: 255);
		lineWidth: 4;
		lineStyleDotted;
		label: 'Low 2000';
		yourself);

xTicks: (1 to: 12) asArray labels: #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' );
	xTickLabelAngle: 45;
	title: 'Average High and Low Temperatures in New York';
	xLabel: 'Month';
	yLabel: 'Temperature (degrees F)';
	legend;
	yourself.
chart
```

### basePlotlyStylingLinePlot



![basePlotlyStylingLinePlot](images/MRLinePlotPlotlyExamples-basePlotlyStylingLinePlot.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
		"line: { color: 'rgb(219, 64, 82)', width: 3 }."
		color: (Color r: 219 g: 64 b: 82 range: 255);
		lineWidth: 3;
		label: 'Red';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
		"line: { color: 'rgb(55, 128, 191)', width: 1 }."
		color: (Color r: 55 g: 128 b: 191 range: 255);
		lineWidth: 1;
		label: 'Blue';
		yourself);
	legend;
	yourself.
chart
```

### basePlotlyTitles



![basePlotlyTitles](images/MRLinePlotPlotlyExamples-basePlotlyTitles.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 10 15 13 17 ))
		marker: MRMarker circle;
		hideLine;
		label: 'Scatter';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 2 3 4 5 ) yValues: #( 16 5 11 9 ))
		label: 'Lines';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 12 9 15 12 ))
		marker: MRMarker circle;
		label: 'Scatter and Lines';
		yourself);
	"layout title, xaxis title and yaxis title."
	title: 'Title of the Graph';
	xLabel: 'x-axis title';
	yLabel: 'y-axis title';
	legend;
	yourself.
chart
```

### baseSeabornDotsCoherence

The firing rate over time, one line per coherence and choice: the color grows darker with the coherence, the line style tells the choice.

![baseSeabornDotsCoherence](images/MRLinePlotSeabornExamples-baseSeabornDotsCoherence.png)

```smalltalk
| chart coherences |
chart := MRChart new.
coherences := #( 0 3.2 6.4 12.8 25.6 51.2 ).
MRLinePlotSeabornExamples dotsGroups do: [ :group |
	| line |
	line := (MRLinePlot xValues: (group at: 3) yValues: (group at: 4))
		        color: (MRLinePlotSeabornExamples coherenceColors at: (coherences indexOf: group first));
		        label: group first printString , ' ' , group second;
		        yourself.
	group second = #T2 ifTrue: [ line lineStyleDashed ].
	chart addPlotter: line ].
chart := chart
	  xLabel: 'time';
	  yLabel: 'firing_rate';
	  legend;
	  yourself.
chart
```

### baseSeabornDotsSizes

The firing rate over time, the line width growing with the coherence from 0.75 to 3 points, the color telling the choice.

![baseSeabornDotsSizes](images/MRLinePlotSeabornExamples-baseSeabornDotsSizes.png)

```smalltalk
| chart |
chart := MRChart new.
MRLinePlotSeabornExamples dotsGroups do: [ :group |
	chart addPlotter: ((MRLinePlot xValues: (group at: 3) yValues: (group at: 4))
			 color: (MRLinePlotSeabornExamples deepColors at: (group second = #T1 ifTrue: [ 1 ] ifFalse: [ 2 ]));
			 lineWidth: 0.75 + (2.25 * group first / 51.2);
			 label: group first printString , ' ' , group second;
			 yourself) ].
chart := chart
	  xLabel: 'time';
	  yLabel: 'firing_rate';
	  legend;
	  yourself.
chart
```

### baseSeabornFlightsByMonth

One line per month, colored by month: twelve evenly spaced hues.

![baseSeabornFlightsByMonth](images/MRLinePlotSeabornExamples-baseSeabornFlightsByMonth.png)

```smalltalk
| chart months |
chart := MRChart new.
months := #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' ).
months doWithIndex: [ :month :index |
	chart addPlotter: ((MRLinePlot xValues: MRLinePlotSeabornExamples flightsYears yValues: (MRLinePlotSeabornExamples flightsPassengersByMonth at: index))
			 color: (MRLinePlotSeabornExamples huslColors at: index);
			 label: month;
			 yourself) ].
chart := chart
	  xLabel: 'year';
	  yLabel: 'passengers';
	  legend;
	  yourself.
chart
```

### baseSeabornFlightsMean

The mean passengers of each year over its months, with the 95% confidence interval of the mean as a band.

![baseSeabornFlightsMean](images/MRLinePlotSeabornExamples-baseSeabornFlightsMean.png)

```smalltalk
| years stats blue chart |
years := MRLinePlotSeabornExamples flightsYears.
stats := MRLinePlotSeabornExamples flightsMeanByYear.
blue := MRLinePlotSeabornExamples deepColors first.
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot xValues: years y1Values: stats second y2Values: stats third)
		faceColor: blue;
		alpha: 0.2;
		yourself);
	addPlotter: ((MRLinePlot xValues: years yValues: stats first)
		color: blue;
		yourself);
	xLabel: 'year';
	yLabel: 'passengers';
	yourself.
chart
```

### baseSeabornFlightsOrientedOnY

The mean passengers of each year, aggregated along the y axis: years on y, passengers on x, the band laid horizontally.

![baseSeabornFlightsOrientedOnY](images/MRLinePlotSeabornExamples-baseSeabornFlightsOrientedOnY.png)

```smalltalk
| years stats blue chart |
years := MRLinePlotSeabornExamples flightsYears.
stats := MRLinePlotSeabornExamples flightsMeanByYear.
blue := MRLinePlotSeabornExamples deepColors first.
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot yValues: years x1Values: stats second x2Values: stats third)
		faceColor: blue;
		alpha: 0.2;
		yourself);
	addPlotter: ((MRLinePlot xValues: stats first yValues: years)
		color: blue;
		yourself);
	xLabel: 'passengers';
	yLabel: 'year';
	yourself.
chart
```

### baseSeabornFmriByEvent

The mean signal of each event, with the 95% confidence interval of the mean as a band.

![baseSeabornFmriByEvent](images/MRLinePlotSeabornExamples-baseSeabornFmriByEvent.png)

```smalltalk
| chart timepoints |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
#( 'stim' 'cue' ) doWithIndex: [ :event :index |
	| stats color |
	stats := MRLinePlotSeabornExamples fmriByEvent at: index.
	color := MRLinePlotSeabornExamples deepColors at: index.
	chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: stats second y2Values: stats third)
			 faceColor: color;
			 alpha: 0.2;
			 yourself).
	chart addPlotter: ((MRLinePlot xValues: timepoints yValues: stats first)
			 color: color;
			 label: event;
			 yourself) ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornFmriErrorBars

The mean signal of each event with error bars of two standard errors instead of bands.

![baseSeabornFmriErrorBars](images/MRLinePlotSeabornExamples-baseSeabornFmriErrorBars.png)

```smalltalk
| chart timepoints |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
#( 'stim' 'cue' ) doWithIndex: [ :event :index |
	| stats |
	stats := MRLinePlotSeabornExamples fmriByEvent at: index.
	chart addPlotter: ((MRErrorBarPlot xValues: timepoints yValues: stats first)
			 yErrors: (stats fourth collect: [ :each | 2 * each ]);
			 color: (MRLinePlotSeabornExamples deepColors at: index);
			 label: event;
			 yourself) ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornFmriFrontalDeviations

The mean frontal signal of the stim event with one standard deviation of the subjects as band: seaborn's lineplot(..., errorbar='sd').

![baseSeabornFmriFrontalDeviations](images/MRLinePlotSeabornExamples-baseSeabornFmriFrontalDeviations.png)

```smalltalk
| rows plot chart |
rows := MRLinePlotSeabornExamples fmriFrontalRowsOf: 1.
plot := (MRLinePlot meansOf: rows first at: rows second)
	  showStandardDeviations;
	  label: 'stim';
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornFmriFrontalMeans

The mean frontal signal of each event over the 14 subjects, computed by the line plots from the rows, with its 95% confidence interval as band: seaborn's lineplot of the frontal rows, x='timepoint', y='signal', hue='event'.

![baseSeabornFmriFrontalMeans](images/MRLinePlotSeabornExamples-baseSeabornFmriFrontalMeans.png)

```smalltalk
| chart |
chart := MRChart new.
#( 'stim' 'cue' ) doWithIndex: [ :event :index |
	| rows |
	rows := MRLinePlotSeabornExamples fmriFrontalRowsOf: index.
	chart addPlotter: ((MRLinePlot meansOf: rows first at: rows second)
		 color: (MRLinePlotSeabornExamples deepColors at: index);
		 label: event;
		 yourself) ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornFmriMarkers

The mean signal of each event marked at each timepoint, a circle for stim and a cross for cue, without dashes.

![baseSeabornFmriMarkers](images/MRLinePlotSeabornExamples-baseSeabornFmriMarkers.png)

```smalltalk
| chart timepoints markers |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
markers := { MRMarker circle. MRMarker filledCross }.
#( 'stim' 'cue' ) doWithIndex: [ :event :index |
	| stats color |
	stats := MRLinePlotSeabornExamples fmriByEvent at: index.
	color := MRLinePlotSeabornExamples deepColors at: index.
	chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: stats second y2Values: stats third)
			 faceColor: color;
			 alpha: 0.2;
			 yourself).
	chart addPlotter: ((MRLinePlot xValues: timepoints yValues: stats first)
			 color: color;
			 marker: (markers at: index);
			 label: event;
			 yourself) ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornFmriRegionAndEvent

Two groupings at once: the color tells the region, the line style the event; each mean with its confidence band.

![baseSeabornFmriRegionAndEvent](images/MRLinePlotSeabornExamples-baseSeabornFmriRegionAndEvent.png)

```smalltalk
| chart timepoints index |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
index := 0.
#( 'parietal' 'frontal' ) doWithIndex: [ :region :regionIndex |
	#( 'stim' 'cue' ) do: [ :event |
		| stats color line |
		index := index + 1.
		stats := MRLinePlotSeabornExamples fmriByRegionAndEvent at: index.
		color := MRLinePlotSeabornExamples deepColors at: regionIndex.
		chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: stats second y2Values: stats third)
				 faceColor: color;
				 alpha: 0.2;
				 yourself).
		line := (MRLinePlot xValues: timepoints yValues: stats first)
			        color: color;
			        label: region , ' ' , event;
			        yourself.
		event = 'cue' ifTrue: [ line lineStyleDashed ].
		chart addPlotter: line ] ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornFmriSubjects

One thin line per subject in the frontal region, without aggregation, colored by event.

![baseSeabornFmriSubjects](images/MRLinePlotSeabornExamples-baseSeabornFmriSubjects.png)

```smalltalk
| chart timepoints |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
#( 'stim' 'cue' ) doWithIndex: [ :event :index |
	(MRLinePlotSeabornExamples fmriFrontalBySubject at: index) doWithIndex: [ :signal :subject |
		| line |
		line := (MRLinePlot xValues: timepoints yValues: signal)
			        color: (MRLinePlotSeabornExamples deepColors at: index);
			        lineWidth: 1;
			        yourself.
		subject = 1 ifTrue: [ line label: event ].
		chart addPlotter: line ] ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornMayFlights

The passengers of May, year by year: one line from x and y.

![baseSeabornMayFlights](images/MRLinePlotSeabornExamples-baseSeabornMayFlights.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: MRLinePlotSeabornExamples flightsYears yValues: (MRLinePlotSeabornExamples flightsPassengersByMonth at: 5))
		color: MRLinePlotSeabornExamples deepColors first;
		yourself);
	xLabel: 'year';
	yLabel: 'passengers';
	yourself.
chart
```

### baseSeabornRandomWalk

A random walk of 5000 steps in the plane, drawn in the order of its points, not sorted by x.

![baseSeabornRandomWalk](images/MRLinePlotSeabornExamples-baseSeabornRandomWalk.png)

```smalltalk
| random x y points chart |
random := Random seed: 0.
x := 0.
y := 0.
points := (1 to: 5000) collect: [ :each |
	          x := x + (random nextNormalMean: 0 deviation: 1).
	          y := y + (random nextNormalMean: 0 deviation: 1).
	          x @ y ].
chart := MRChart new
	addPlotter: ((MRLinePlot points: points)
		color: MRLinePlotSeabornExamples deepColors first;
		lineWidth: 1;
		yourself);
	yourself.
chart
```

### baseSine

A sine over one period, sampled at 25 points.

![baseSine](images/MRLinePlot-baseSine.png)

```smalltalk
| plot chart |
plot := MRLinePlot xValues: (0 to: 2 * Float pi by: Float pi / 12) asArray yValues: ((0 to: 2 * Float pi by: Float pi / 12) collect: [ :each | each sin ]).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSineWithMarkers

The sine with a circle at each point.

![baseSineWithMarkers](images/MRLinePlot-baseSineWithMarkers.png)

```smalltalk
| plot chart |
plot := (MRLinePlot xValues: (0 to: 2 * Float pi by: Float pi / 12) asArray yValues: ((0 to: 2 * Float pi by: Float pi / 12) collect: [ :each | each sin ]))
	marker: MRMarker circle;
	yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseThreeCurves

Three curves in one chart, told apart by their color, line style and markers, with a legend.

![baseThreeCurves](images/MRLinePlot-baseThreeCurves.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRLinePlot xValues: (0 to: 2 by: 0.25) asArray yValues: (0 to: 2 by: 0.25) asArray)
		label: 'linear';
		yourself);
	addPlotter: ((MRLinePlot xValues: (0 to: 2 by: 0.25) asArray yValues: ((0 to: 2 by: 0.25) collect: [ :each | each squared ]))
		label: 'quadratic';
		lineStyleDashed;
		yourself);
	addPlotter: ((MRLinePlot xValues: (0 to: 2 by: 0.25) asArray yValues: ((0 to: 2 by: 0.25) collect: [ :each | each raisedTo: 3 ]))
		label: 'cubic';
		marker: MRMarker triangleUp;
		yourself);
	legend;
	legendLocation: #upperLeft;
	yourself.
chart
```

## Parameters of MRLinePlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the line solid, with dashes, dots, or both. |
| Line width | `lineWidth:` | `1.5` | Set the width of the line, in points. |
| Color | `color:` | `-` | Set the color of the line and, by default, of its markers. Without it, the line takes the next color of the palette of its chart. |
| Marker | `hideMarkers, marker:` | `#none` | Draw no marker, or a circle, a square or a triangle at each point. |
| Marker size | `markerSize:` | `6` | Set the size of the markers, in points. |
| Marker face color | `markerFaceColor:` | `-` | Fill the markers with another color than the line. |
| Marker edge width | `markerEdgeWidth:` | `1` | Set the width of the edges of the markers, in points. |
| Band | `hideBand, showBand` | `true` | Draw the band around the line, for a line of means (meansOf:at:) or with bandFrom:to:. |
| Error interval | `showConfidenceIntervals, showStandardDeviations, showStandardErrors` | `#confidence` | For a line of means: draw as band the 95% confidence interval of each mean, one standard deviation or one standard error. |
| Band alpha | `bandAlpha:` | `0.2` | Set the opacity of the band. |
| Text position | `textPosition:` | `#topCenter` | Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Line style

Draw the line solid, with dashes, dots, or both. Shown on `baseSine`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRLinePlot-lineStyle-solid.png) | ![dashed](images/MRLinePlot-lineStyle-dashed.png) | ![dotted](images/MRLinePlot-lineStyle-dotted.png) | ![dashdot](images/MRLinePlot-lineStyle-dashdot.png) |

### Line width

Set the width of the line, in points. Shown on `baseSine`.

| `lineWidth: 1.5` | `lineWidth: 4` |
| --- | --- |
| ![1.5](images/MRLinePlot-lineWidth-1.5.png) | ![4](images/MRLinePlot-lineWidth-4.png) |

### Color

Set the color of the line and, by default, of its markers. Without it, the line takes the next color of the palette of its chart. Shown on `baseSine`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRLinePlot-color-orange.png) | ![gray](images/MRLinePlot-color-gray.png) |

### Marker

Draw no marker, or a circle, a square or a triangle at each point. Shown on `baseSine`.

| `hideMarkers` | `marker: MRMarker circle` | `marker: MRMarker square` | `marker: MRMarker triangleUp` |
| --- | --- | --- | --- |
| ![none](images/MRLinePlot-marker-none.png) | ![circle](images/MRLinePlot-marker-circle.png) | ![square](images/MRLinePlot-marker-square.png) | ![triangleUp](images/MRLinePlot-marker-triangleUp.png) |

### Marker size

Set the size of the markers, in points. Shown on `baseSineWithMarkers`.

| `markerSize: 6` | `markerSize: 12` |
| --- | --- |
| ![6](images/MRLinePlot-markerSize-6.png) | ![12](images/MRLinePlot-markerSize-12.png) |

### Marker face color

Fill the markers with another color than the line. Shown on `baseSineWithMarkers`.

| `markerFaceColor: Color white` |
| --- |
| ![white](images/MRLinePlot-markerFaceColor-white.png) |

### Marker edge width

Set the width of the edges of the markers, in points. Shown on `baseSineWithMarkers`.

| `markerEdgeWidth: 1` | `markerEdgeWidth: 3` |
| --- | --- |
| ![1](images/MRLinePlot-markerEdgeWidth-1.png) | ![3](images/MRLinePlot-markerEdgeWidth-3.png) |

### Band

Draw the band around the line, for a line of means (meansOf:at:) or with bandFrom:to:. Shown on `baseSeabornFmriFrontalDeviations`.

| `hideBand` | `showBand` |
| --- | --- |
| ![false](images/MRLinePlot-showsBand-false.png) | ![true](images/MRLinePlot-showsBand-true.png) |

### Error interval

For a line of means: draw as band the 95% confidence interval of each mean, one standard deviation or one standard error. Shown on `baseSeabornFmriFrontalDeviations`.

| `showConfidenceIntervals` | `showStandardDeviations` | `showStandardErrors` |
| --- | --- | --- |
| ![confidence](images/MRLinePlot-errorInterval-confidence.png) | ![deviation](images/MRLinePlot-errorInterval-deviation.png) | ![error](images/MRLinePlot-errorInterval-error.png) |

### Band alpha

Set the opacity of the band. Shown on `baseSeabornFmriFrontalDeviations`.

| `bandAlpha: 0.5` |
| --- |
| ![0.5](images/MRLinePlot-bandAlpha-0.5.png) |

### Text position

Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. Shown on `basePlotlyConnectedScatter`.

| `textPosition: #topLeft` | `textPosition: #topCenter` | `textPosition: #topRight` | `textPosition: #middleLeft` | `textPosition: #middleCenter` | `textPosition: #middleRight` | `textPosition: #bottomLeft` | `textPosition: #bottomCenter` | `textPosition: #bottomRight` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ![topLeft](images/MRLinePlot-textPosition-topLeft.png) | ![topCenter](images/MRLinePlot-textPosition-topCenter.png) | ![topRight](images/MRLinePlot-textPosition-topRight.png) | ![middleLeft](images/MRLinePlot-textPosition-middleLeft.png) | ![middleCenter](images/MRLinePlot-textPosition-middleCenter.png) | ![middleRight](images/MRLinePlot-textPosition-middleRight.png) | ![bottomLeft](images/MRLinePlot-textPosition-bottomLeft.png) | ![bottomCenter](images/MRLinePlot-textPosition-bottomCenter.png) | ![bottomRight](images/MRLinePlot-textPosition-bottomRight.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseSine`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRLinePlot-alpha-0.4.png) | ![1](images/MRLinePlot-alpha-1.png) |

## API

### instance creation (class side)

- `meansOf: someValues at: someXs`: Answer a line through the mean of the values of each distinct x value, in increasing x, with the 95% confidence interval of the mean as band, as seaborn's lineplot aggregates its rows. someValues and someXs have one element per row.
- `points: aCollectionOfPoints`: Answer a line through aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }, in their order.
- `xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers`: Answer a line through the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size.

### accessing

- `annotations`: Answer the label of each of my points when I was given texts.
- `xValues`
- `yValues`: Answer the y value of each of my points; for a line of means (see class side meansOf:at:), the means.

### accessing - band

- `bandFrom: someLows to: someHighs`: Draw a band around my line, from someLows to someHighs, one of each per point: an interval computed elsewhere.
- `bandHighs`
- `bandLows`
- `errorInterval`
- `samples`: Answer the observations of each of my points, when I show their means (see class side meansOf:at:).
- `samples: someSamples`: Show the mean of the observations of each point (one collection per x value, in the order of my x values) and, as a band, my error interval around it.

### accessing - results

- `linePatch`
- `markerPatches`
- `points`

### accessing - style

- `color: aColor`: Set the color of my line and, by default, of my markers.
- `lineWidth: aNumber`: Set the width of my line, in points.
- `marker: aMarker`: Set the marker drawn at each point, such as MRMarker circle. hideMarkers removes them.
- `markerEdgeColor: aColor`: Set the color of the edges of my markers; by default it is the color of my line.
- `markerEdgeWidth: aNumber`: Set the width of the edges of my markers, in points.
- `markerFaceColor: aColor`: Set the fill color of my markers; by default it is the color of my line.
- `markerSize: aNumber`: Set the size of my markers, in points.

### accessing - texts

- `textPosition: aSymbol`: Write my texts at this position around their point: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition).
- `texts: aCollectionOfStrings`: Write these texts next to my points, one per point, at my text position (Plotly's text).

### axes

- `legendEntries`: Answer my label with a short piece of my line, with one marker in its middle.

### configuring

- `bandAlpha: aFraction`: Set the opacity of my band (0.2 by default).
- `errorInterval: anErrorInterval`: Set the band drawn around the means of my observations: an MRConfidenceInterval (the default, at 95%), an MRStandardDeviationInterval or an MRStandardErrorInterval.
- `hideBand`: Draw my line without its band.
- `showBand`: Draw my band, when I have one, the default.
- `showConfidenceIntervals`: Draw as band the 95% confidence interval of each mean, the default (see errorInterval:).
- `showStandardDeviations`: Draw as band one standard deviation of the observations on each side of each mean (see errorInterval:).
- `showStandardErrors`: Draw as band one standard error on each side of each mean (see errorInterval:).

### options

- `hideLine`: Draw no line between the points, only the markers: Plotly's mode 'markers'.
- `hideMarkers`: Draw no marker at my points, the default.

### testing

- `hasBand`: Answer whether I have a band around my line (see bandFrom:to: and class side meansOf:at:).
- `showsBand`

## API inherited from MRPlotter

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer whether my instances can stand in the main chart of a composite chart of aCompositeClass (see `MRCompositeChart`). By default they cannot: the plotters showing pairs of values answer what the composite needs.

### studio (class side)

- `firstParagraph`: Answer the first paragraph of my comment, which says what I am.
- `summary`: Answer the first paragraph of my comment, which says what I am, then the composite charts I can stand in, asking them at the time (see `canBeDisplayedIn:`).

### testing (class side)

- `readsTables`: Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane.

### accessing

- `alpha`: Answer the opacity of my patches, from 0 to 1.
- `annotations`: Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them.
- `chart`
- `chart: aChart`
- `patches`: Answer the patches I currently draw.

### accessing - style

- `alpha: aNumber`: Set the opacity of my patches, between 0 (transparent) and 1 (opaque).
- `label: aStringOrCollection`: Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets.

### axes

- `allPatches`: Answer all my patches, as a flat collection.
- `aspectRatio`: Answer the ratio of the width to the height that my chart must give its plot area, or nil to let it fill the room.
- `colorCount`: Answer how many colors of the palette of my chart I take.
- `defaultColors: aCollectionOfColors`: Set the colors my chart gives me from its palette, one per color I need (colorCount).
- `invertedAxes`: Answer the axes (#x, #y) I turn around: their values go down to the left or to the top, unless the limits of my chart are given.
- `legendEntries`: Answer my legend entries: associations from a label to a swatch element.
- `logAxes`: Answer the axes (#x, #y) I put on a log scale.
- `managedTicksOn: anAxis`: Answer the ticks I place on anAxis, as location -> label associations, or nil to let my chart choose them.
- `palette`: Answer the palette of my chart, or the default one while I am in no chart.
- `requiredValuesOn: anAxis`: Answer values on anAxis (#x or #y) that autoscaling must cover besides my patches.
- `showsNumbersByColors`: Answer whether the colors of my patches show numbers, on the `MRColorScale` answered by colorScale: I can then have a color bar.
- `stickyValuesOn: anAxis`: Answer the values autoscaling margins must not go past on anAxis (#x or #y).

### composites

- `colorOfPoints`: Answer the color standing for my data, for the marginal plots of a composite chart: the first color my chart gave me, or the first of my palette.

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### options

- `opaque`: Draw my patches opaque, without changing the transparency of their colors, the default.

### testing

- `fillsPlotArea`: Answer whether my patches cover my whole plot area, leaving no room for a legend inside it: the automatic legend location then puts it beside.
- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
