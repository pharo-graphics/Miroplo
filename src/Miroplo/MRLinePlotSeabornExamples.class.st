"
I hold the examples of seaborn's lineplot (https://seaborn.pydata.org/generated/seaborn.lineplot.html), drawn with `MRLinePlot`, so that Miroplo's line API can be compared with seaborn's. seaborn's examples are Miroplo's main reference; I am the line counterpart of `MRFillBetweenPlotSeabornExamples`.

## Examples

```
MRLinePlotSeabornExamples exampleMayFlights.
MRLinePlotSeabornExamples exampleFlightsByMonth.
MRLinePlotSeabornExamples exampleFlightsMean.
MRLinePlotSeabornExamples exampleFlightsOrientedOnY.
MRLinePlotSeabornExamples exampleFmriByEvent.
MRLinePlotSeabornExamples exampleFmriRegionAndEvent.
MRLinePlotSeabornExamples exampleFmriMarkers.
MRLinePlotSeabornExamples exampleFmriErrorBars.
MRLinePlotSeabornExamples exampleFmriSubjects.
MRLinePlotSeabornExamples exampleDotsCoherence.
MRLinePlotSeabornExamples exampleDotsSizes.
MRLinePlotSeabornExamples exampleRandomWalk.
MRLinePlotSeabornExamples exampleFmriFacets
```

## Design Rationale

- Each example builds its chart with a `baseSeaborn…` method marked `<baseExampleOf: #MRLinePlot>`, so that the studio lists it among the base examples of `MRLinePlot`; it names its classes, since the studio copies its body as code.
- seaborn maps columns of a data frame on semantics (hue, style, size) and aggregates repeated values with a stat; Miroplo has neither: a semantic is one `MRLinePlot` per value with its `color:`, line style or `lineWidth:`, and the aggregates are computed beforehand into data methods from the seaborn datasets (https://github.com/mwaskom/seaborn-data): the mean and its 95% bootstrap confidence interval (1000 resamples), or its standard error. A confidence band is a `MRFillBetweenPlot` drawn under its line, as seaborn does.
- The colors are seaborn's: its default """"deep"""" palette (`deepColors`) for up to 10 values, evenly spaced HUSL hues for more (`huslColors`), and its default cubehelix ramp for a numeric hue (`coherenceColors`).
- seaborn's dashes for the second, third and fourth style values are `lineStyleDashed`, `lineStyleDotted` and `lineStyleDashdot`.

## Not drawn yet

- Styles beyond four values: seaborn has a dash pattern per month, Miroplo four line styles (`exampleFlightsByMonth` uses color only).
- The palettes of the last dots examples (flare with a log norm, mako), and seaborn's theme (grey background, white grid).
- A legend of a numeric hue or size as a ramp: the legend lists the values.
- The examples only reading data (head) and plotting a Series against its index, the same chart as `exampleMayFlights`.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRLinePlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Line',
	#package : 'Miroplo',
	#tag : 'Line'
}

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornDotsCoherence [
	"The firing rate over time, one line per coherence and choice: the color grows darker with the coherence, the line style tells the choice."

	<baseExampleOf: #MRLinePlot>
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
	^ chart
		  xLabel: 'time';
		  yLabel: 'firing_rate';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornDotsSizes [
	"The firing rate over time, the line width growing with the coherence from 0.75 to 3 points, the color telling the choice."

	<baseExampleOf: #MRLinePlot>
	| chart |
	chart := MRChart new.
	MRLinePlotSeabornExamples dotsGroups do: [ :group |
		chart addPlotter: ((MRLinePlot xValues: (group at: 3) yValues: (group at: 4))
				 color: (MRLinePlotSeabornExamples deepColors at: (group second = #T1 ifTrue: [ 1 ] ifFalse: [ 2 ]));
				 lineWidth: 0.75 + (2.25 * group first / 51.2);
				 label: group first printString , ' ' , group second;
				 yourself) ].
	^ chart
		  xLabel: 'time';
		  yLabel: 'firing_rate';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFlightsByMonth [
	"One line per month, colored by month: twelve evenly spaced hues."

	<baseExampleOf: #MRLinePlot>
	| chart months |
	chart := MRChart new.
	months := #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' ).
	months doWithIndex: [ :month :index |
		chart addPlotter: ((MRLinePlot xValues: MRLinePlotSeabornExamples flightsYears yValues: (MRLinePlotSeabornExamples flightsPassengersByMonth at: index))
				 color: (MRLinePlotSeabornExamples huslColors at: index);
				 label: month;
				 yourself) ].
	^ chart
		  xLabel: 'year';
		  yLabel: 'passengers';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFlightsMean [
	"The mean passengers of each year over its months, with the 95% confidence interval of the mean as a band."

	<baseExampleOf: #MRLinePlot>
	| years stats blue |
	years := MRLinePlotSeabornExamples flightsYears.
	stats := MRLinePlotSeabornExamples flightsMeanByYear.
	blue := MRLinePlotSeabornExamples deepColors first.
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot xValues: years y1Values: stats second y2Values: stats third)
			faceColor: blue;
			alpha: 0.2;
			yourself);
		addPlotter: ((MRLinePlot xValues: years yValues: stats first)
			color: blue;
			yourself);
		xLabel: 'year';
		yLabel: 'passengers';
		yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFlightsOrientedOnY [
	"The mean passengers of each year, aggregated along the y axis: years on y, passengers on x, the band laid horizontally."

	<baseExampleOf: #MRLinePlot>
	| years stats blue |
	years := MRLinePlotSeabornExamples flightsYears.
	stats := MRLinePlotSeabornExamples flightsMeanByYear.
	blue := MRLinePlotSeabornExamples deepColors first.
	^ MRChart new
		addPlotter: ((MRFillBetweenPlot yValues: years x1Values: stats second x2Values: stats third)
			faceColor: blue;
			alpha: 0.2;
			yourself);
		addPlotter: ((MRLinePlot xValues: stats first yValues: years)
			color: blue;
			yourself);
		xLabel: 'passengers';
		yLabel: 'year';
		yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriByEvent [
	"The mean signal of each event, with the 95% confidence interval of the mean as a band."

	<baseExampleOf: #MRLinePlot>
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
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriErrorBars [
	"The mean signal of each event with error bars of two standard errors instead of bands."

	<baseExampleOf: #MRLinePlot>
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
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriFrontalDeviations [
	"The mean frontal signal of the stim event with one standard deviation of the subjects as band: seaborn's lineplot(..., errorbar='sd')."

	<baseExampleOf: #MRLinePlot>
	| rows |
	rows := self fmriFrontalRowsOf: 1.
	^ (MRLinePlot meansOf: rows first at: rows second)
		  showStandardDeviations;
		  label: 'stim';
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriFrontalMeans [
	"The mean frontal signal of each event over the 14 subjects, computed by the line plots from the rows, with its 95% confidence interval as band: seaborn's lineplot of the frontal rows, x='timepoint', y='signal', hue='event'."

	<baseExampleOf: #MRLinePlot>
	| chart |
	chart := MRChart new.
	#( 'stim' 'cue' ) doWithIndex: [ :event :index |
		| rows |
		rows := self fmriFrontalRowsOf: index.
		chart addPlotter: ((MRLinePlot meansOf: rows first at: rows second)
			 color: (self deepColors at: index);
			 label: event;
			 yourself) ].
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriMarkers [
	"The mean signal of each event marked at each timepoint, a circle for stim and a cross for cue, without dashes."

	<baseExampleOf: #MRLinePlot>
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
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriRegionAndEvent [
	"Two groupings at once: the color tells the region, the line style the event; each mean with its confidence band."

	<baseExampleOf: #MRLinePlot>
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
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornFmriSubjects [
	"One thin line per subject in the frontal region, without aggregation, colored by event."

	<baseExampleOf: #MRLinePlot>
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
	^ chart
		  xLabel: 'timepoint';
		  yLabel: 'signal';
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornMayFlights [
	"The passengers of May, year by year: one line from x and y."

	<baseExampleOf: #MRLinePlot>
	^ MRChart new
		addPlotter: ((MRLinePlot xValues: MRLinePlotSeabornExamples flightsYears yValues: (MRLinePlotSeabornExamples flightsPassengersByMonth at: 5))
			color: MRLinePlotSeabornExamples deepColors first;
			yourself);
		xLabel: 'year';
		yLabel: 'passengers';
		yourself
]

{ #category : 'base examples' }
MRLinePlotSeabornExamples class >> baseSeabornRandomWalk [
	"A random walk of 5000 steps in the plane, drawn in the order of its points, not sorted by x."

	<baseExampleOf: #MRLinePlot>
	| random x y points |
	random := Random seed: 0.
	x := 0.
	y := 0.
	points := (1 to: 5000) collect: [ :each |
		          x := x + (random nextNormalMean: 0 deviation: 1).
		          y := y + (random nextNormalMean: 0 deviation: 1).
		          x @ y ].
	^ MRChart new
		addPlotter: ((MRLinePlot points: points)
			color: MRLinePlotSeabornExamples deepColors first;
			lineWidth: 1;
			yourself);
		yourself
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> coherenceColors [
	"Answer the colors of the 6 coherences, from light to dark as their value grows."

	^ { (Color r: 0.9308 g: 0.819 b: 0.7961). (Color r: 0.9104 g: 0.7634 b: 0.752). (Color r: 0.8877 g: 0.7079 b: 0.7141). (Color r: 0.8318 g: 0.5993 b: 0.6533). (Color r: 0.665 g: 0.4048 b: 0.561). (Color r: 0.1764 g: 0.1191 b: 0.2436) }
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> deepColors [
	"Answer the first four colors of the default palette: blue, orange, green and red."

	^ {
		  (Color r: 76 g: 114 b: 176 range: 255).
		  (Color r: 221 g: 132 b: 82 range: 255).
		  (Color r: 85 g: 168 b: 104 range: 255).
		  (Color r: 196 g: 78 b: 82 range: 255) }
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> dotsGroups [
	"Answer the dots aligned on the dots, one entry per choice and coherence: the coherence, the choice, the times, and the firing rates."

	^ #( #( 0 #T1 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 640 660 680 700 720 ) #( 33.19 32.8685 34.5618 35.3586 36.255 38.496 36.2052 34.761 36.5538 33.5159 31.6733 32.1215 34.4622 37.5858 41.3876 45.2146 44.4267 43.5177 45.1838 44.5806 42.1883 41.7882 43.8889 46.794 45.4824 45.2294 47.5705 47.9965 47.4222 48.4254 49.8484 51.4958 53.884 53.0431 52.1063 51.9723 51.4947 51.3666 52.674 52.6807 51.2996 ) ) #( 3.2 #T1 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 640 660 680 ) #( 31.6917 35.119 34.8958 31.1012 32.3661 33.4821 34.375 34.6726 32.3661 31.5476 30.878 30.0971 33.0191 39.2062 43.0009 44.0532 45.558 46.4807 46.7681 47.7403 46.1092 45.6334 47.8812 46.0363 45.3564 47.3708 47.8963 49.759 50.2088 49.8925 49.3954 48.0666 48.6515 50.9289 50.461 49.6072 53.7183 56.9613 57.0799 ) ) #( 6.4 #T1 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 ) #( 34.2798 34.8411 34.9633 35.5134 36.9193 36.1858 36.7971 38.2029 35.5746 33.0073 31.9682 31.1736 33.6797 38.4799 42.8316 44.5503 45.3353 45.9757 47.6079 47.9453 46.9298 47.6742 50.4308 50.235 48.8165 51.0427 52.8451 54.6072 56.3631 56.316 55.6257 52.6625 51.2678 55.3879 58.3763 58.4313 ) ) #( 12.8 #T1 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 ) #( 32.6319 35.6481 36.4712 34.5165 35.6996 36.0082 35.3909 35.6481 33.7449 32.2666 32.7986 31.1928 31.9923 38.2791 44.1882 46.0072 45.2545 45.978 49.4179 50.8849 50.5476 49.8453 50.5637 51.8396 52.3135 54.3442 56.5905 57.6418 57.3362 57.8834 56.7031 56.5966 57.4459 ) ) #( 25.6 #T1 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 ) #( 35.0605 33.6106 32.5342 34.7847 35.8611 34.8826 36.9863 38.0137 35.5675 32.2896 29.6967 29.3053 33.0684 38.0284 43.2053 46.6656 48.058 51.4983 53.4064 53.9922 54.2706 55.4833 57.6132 57.9308 58.2719 58.7792 ) ) #( 51.2 #T1 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 ) #( 34.9876 34.2773 35.0098 36.6699 37.0605 35.8887 36.2793 37.793 37.3535 35.2539 33.3496 31.3593 31.4144 35.2982 44.0021 49.4456 52.8139 56.0063 56.5709 ) ) #( 0 #T2 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 640 660 680 700 720 ) #( 34.9701 33.8491 35.2031 35.1064 34.1393 35.9768 36.3636 34.7195 35.3965 31.8665 29.6905 31.528 33.4623 38.2071 42.7578 44.5909 43.3291 43.3132 44.0351 42.9985 39.846 38.2946 38.7832 37.7038 39.7429 41.3684 40.6496 42.7507 41.6796 38.0762 40.302 41.3667 42.1411 40.6285 38.6261 41.6314 41.3094 40.66 42.4549 43.465 41.9871 ) ) #( 3.2 #T2 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 640 660 680 700 720 ) #( 36.7858 35.6811 35.5263 34.9845 36.1455 38.3901 40.4025 37.4613 34.0557 33.2817 32.1207 30.5728 31.9399 37.8712 42.2897 45.3417 45.5698 43.3326 40.7781 40.6293 38.6302 39.236 40.5202 37.8558 37.7697 38.8927 39.9099 39.6852 38.2747 38.7039 38.7682 37.1782 39.4878 41.2385 38.986 40.9941 42.9421 39.3419 37.8063 38.9946 41.7161 ) ) #( 6.4 #T2 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 580 600 620 640 ) #( 34.4785 35.5943 35.0129 36.3695 37.8553 36.9509 35.9819 35.4005 33.5917 31.3953 30.9493 32.4889 34.1883 38.5042 42.995 45.4001 46.086 43.3792 42.3075 42.5743 41.2208 41.5256 40.2438 38.1467 37.2829 36.7203 38.0157 38.5202 38.0981 39.3994 37.1403 35.8264 36.8214 36.1423 36.4593 35.3408 37.8523 ) ) #( 12.8 #T2 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 460 480 500 520 540 560 ) #( 34.9914 33.2285 34.9057 36.3208 36.0063 36.8973 37.8407 37.0545 36.0063 33.3333 30.5064 30.6956 33.411 38.4719 41.5088 41.8566 41.9136 41.911 38.8755 37.7959 35.5155 34.3093 37.3473 36.4565 36.5348 35.1082 35.2695 36.5037 34.066 36.6778 36.8786 33.7657 33.7327 ) ) #( 25.6 #T2 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 340 360 380 400 420 440 ) #( 32.2415 34.0196 34.7059 34.8529 34.4118 34.3627 35.9804 35.8824 35.3431 33.6765 31.2745 31.3725 33.0303 37.0775 41.8176 42.4235 39.0738 37.9124 38.1345 36.2919 33.623 31.187 30.9096 30.4265 27.8518 27.8614 29.8167 ) ) #( 51.2 #T2 #( -80 -60 -40 -20 0 20 40 60 80 100 120 140 160 180 200 220 240 260 280 300 320 ) #( 32.633 33.8663 33.0911 35.3198 35.6105 33.8178 36.1919 37.8391 35.6589 32.655 30.6686 31.4085 33.4367 38.2634 43.1075 40.6229 37.4852 36.7127 35.9808 34.176 33.7686 ) ) )
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleDotsCoherence [

	<example>
	^ self figureOf: self baseSeabornDotsCoherence
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleDotsSizes [

	<example>
	^ self figureOf: self baseSeabornDotsSizes
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFlightsByMonth [

	<example>
	^ self figureOf: self baseSeabornFlightsByMonth
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFlightsMean [

	<example>
	^ self figureOf: self baseSeabornFlightsMean
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFlightsOrientedOnY [

	<example>
	^ self figureOf: self baseSeabornFlightsOrientedOnY
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFmriByEvent [

	<example>
	^ self figureOf: self baseSeabornFmriByEvent
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFmriErrorBars [

	<example>
	^ self figureOf: self baseSeabornFmriErrorBars
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFmriFacets [
	"One chart per region, side by side, each with the mean signal of each event, its line style and its confidence band, on the same y limits."

	<example>
	| figure timepoints |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 900 @ 400.
	timepoints := (0 to: 18) asArray.
	#( 'parietal' 'frontal' ) doWithIndex: [ :region :regionIndex |
		| chart |
		chart := MRChart new.
		#( 'stim' 'cue' ) doWithIndex: [ :event :eventIndex |
			| stats color line |
			stats := self fmriByRegionAndEvent at: regionIndex - 1 * 2 + eventIndex.
			color := self deepColors at: eventIndex.
			chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: stats second y2Values: stats third)
					 faceColor: color;
					 alpha: 0.2;
					 yourself).
			line := (MRLinePlot xValues: timepoints yValues: stats first)
				        color: color;
				        yourself.
			eventIndex = 2 ifTrue: [ line lineStyleDashed ].
			regionIndex = 2 ifTrue: [ line label: event ].
			chart addPlotter: line ].
		chart
			title: 'region = ' , region;
			yLimits: #( -0.15 0.35 );
			xLabel: 'timepoint'.
		regionIndex = 1 ifTrue: [ chart yLabel: 'signal' ] ifFalse: [ chart legend ].
		figure chartAtRow: 1 column: regionIndex put: chart ].
	^ figure
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFmriMarkers [

	<example>
	^ self figureOf: self baseSeabornFmriMarkers
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFmriRegionAndEvent [

	<example>
	^ self figureOf: self baseSeabornFmriRegionAndEvent
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleFmriSubjects [

	<example>
	^ self figureOf: self baseSeabornFmriSubjects
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleMayFlights [

	<example>
	^ self figureOf: self baseSeabornMayFlights
]

{ #category : 'examples' }
MRLinePlotSeabornExamples class >> exampleRandomWalk [

	<example>
	^ self figureOf: self baseSeabornRandomWalk
]

{ #category : 'private' }
MRLinePlotSeabornExamples class >> figureOf: aChart [
	"Answer a figure showing aChart alone."

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> flightsMeanByYear [
	"Answer the mean number of passengers of each year over its months, and the lower and upper bounds of its 95% bootstrap confidence interval."

	^ #( #( 126.6667 139.6667 170.1667 197 225 238.9167 284 328.25 368.4167 381 428.3333 476.1667 ) #( 119.3333 129.8333 160.6667 185.25 209.3333 218.9167 260.8333 303.8333 338.5 350.0833 393.1667 436.8333 ) #( 134.1667 150.3333 180.6667 210 239.5833 258.6667 307.5833 354.5 402.5 418.5833 468.1667 521.3333 ) )
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> flightsPassengersByMonth [
	"Answer, for each month from January to December, its number of passengers in each year, in thousands."

	^ #( #( 112 115 145 171 196 204 242 284 315 340 360 417 ) #( 118 126 150 180 196 188 233 277 301 318 342 391 ) #( 132 141 178 193 236 235 267 317 356 362 406 419 ) #( 129 135 163 181 235 227 269 313 348 348 396 461 ) #( 121 125 172 183 229 234 270 318 355 363 420 472 ) #( 135 149 178 218 243 264 315 374 422 435 472 535 ) #( 148 170 199 230 264 302 364 413 465 491 548 622 ) #( 148 170 199 242 272 293 347 405 467 505 559 606 ) #( 136 158 184 209 237 259 312 355 404 404 463 508 ) #( 119 133 162 191 211 229 274 306 347 359 407 461 ) #( 104 114 146 172 180 203 237 271 305 310 362 390 ) #( 118 140 166 194 201 229 278 306 336 337 405 432 ) )
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> flightsYears [
	"Answer the years of the flights data."

	^ #( 1949 1950 1951 1952 1953 1954 1955 1956 1957 1958 1959 1960 )
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> fmriByEvent [
	"Answer, for the events stim and cue at the timepoints 0 to 18: the mean signal, the bounds of its 95% bootstrap confidence interval, and its standard error."

	^ #( #( #( -0.0152 -0.028 -0.0149 0.0488 0.1451 0.22 0.2274 0.1657 0.0719 -0.0115 -0.0643 -0.0874 -0.0884 -0.0783 -0.0627 -0.0492 -0.0411 -0.038 -0.0387 ) #( -0.0263 -0.0407 -0.0303 0.0246 0.1123 0.1807 0.1859 0.1192 0.0325 -0.0416 -0.0858 -0.1086 -0.1067 -0.0974 -0.079 -0.0634 -0.0547 -0.05 -0.0506 ) #( -0.0033 -0.0145 -0.0006 0.0736 0.1804 0.2619 0.2737 0.2087 0.1148 0.0222 -0.0427 -0.0693 -0.0706 -0.0612 -0.0464 -0.0363 -0.029 -0.0258 -0.0265 ) #( 0.0061 0.0067 0.0079 0.0127 0.0181 0.0216 0.0236 0.0236 0.0211 0.0165 0.0116 0.0098 0.0099 0.0094 0.0083 0.0072 0.0065 0.0064 0.0062 ) ) #( #( -0.0182 -0.022 -0.0108 0.0201 0.0513 0.0555 0.0277 -0.0144 -0.045 -0.0526 -0.043 -0.029 -0.0167 -0.0088 -0.0046 -0.0026 -0.0038 -0.0047 -0.005 ) #( -0.0268 -0.0306 -0.0213 0.0048 0.0307 0.0331 0.0117 -0.0304 -0.0647 -0.0696 -0.0582 -0.0422 -0.0293 -0.0194 -0.0131 -0.0109 -0.0128 -0.0145 -0.0156 ) #( -0.0096 -0.0134 -0 0.0356 0.0753 0.0796 0.046 0.0012 -0.0281 -0.0355 -0.0276 -0.0159 -0.0045 0.0015 0.0047 0.0057 0.0047 0.0055 0.0064 ) #( 0.0046 0.0047 0.0054 0.0083 0.0116 0.0117 0.0088 0.0081 0.0095 0.009 0.0078 0.0072 0.0065 0.0056 0.0047 0.0043 0.0046 0.0051 0.006 ) ) )
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> fmriByRegionAndEvent [
	"Answer, for parietal stim, parietal cue, frontal stim and frontal cue at the timepoints 0 to 18: the mean signal and the bounds of its 95% bootstrap confidence interval."

	^ #( #( #( -0.025 -0.0405 -0.0201 0.0612 0.1771 0.2672 0.283 0.2214 0.1188 0.0191 -0.0531 -0.0929 -0.1041 -0.0987 -0.0836 -0.0682 -0.0578 -0.0538 -0.0545 ) #( -0.0397 -0.0562 -0.0432 0.0237 0.1305 0.2228 0.2251 0.1593 0.0573 -0.0259 -0.0854 -0.1257 -0.1371 -0.1237 -0.1054 -0.0876 -0.0755 -0.0695 -0.0686 ) #( -0.0114 -0.0232 0.0042 0.0974 0.2257 0.3212 0.3483 0.2894 0.1812 0.0702 -0.0169 -0.0652 -0.0765 -0.0739 -0.0628 -0.0495 -0.0425 -0.0382 -0.0413 ) ) #( #( -0.0232 -0.0283 -0.0155 0.0219 0.0613 0.0693 0.0395 -0.0081 -0.0449 -0.0589 -0.055 -0.0431 -0.029 -0.0172 -0.0092 -0.0055 -0.0076 -0.0102 -0.0124 ) #( -0.0356 -0.0431 -0.0319 -0.0031 0.0321 0.0405 0.0142 -0.0325 -0.0728 -0.0831 -0.0767 -0.0667 -0.0463 -0.0311 -0.0204 -0.0174 -0.0183 -0.0218 -0.0278 ) #( -0.0108 -0.0148 0.0015 0.0476 0.0967 0.1012 0.0696 0.0154 -0.022 -0.0381 -0.0364 -0.0251 -0.0123 -0.0045 0.003 0.0057 0.0048 0.0023 0.0033 ) ) #( #( -0.0053 -0.0156 -0.0098 0.0364 0.1131 0.1727 0.1718 0.11 0.0249 -0.042 -0.0756 -0.0819 -0.0726 -0.0578 -0.0418 -0.0301 -0.0243 -0.0222 -0.0228 ) #( -0.0196 -0.0325 -0.0274 0.0094 0.0696 0.1216 0.1148 0.0643 -0.0127 -0.0739 -0.1027 -0.1048 -0.094 -0.0783 -0.0597 -0.0447 -0.0387 -0.0367 -0.0384 ) #( 0.0134 0.003 0.0093 0.0652 0.1588 0.2347 0.2327 0.1639 0.0665 -0.0041 -0.0496 -0.0596 -0.0521 -0.038 -0.0251 -0.0161 -0.0112 -0.0079 -0.0073 ) ) #( #( -0.0131 -0.0156 -0.0062 0.0182 0.0413 0.0416 0.0158 -0.0207 -0.0451 -0.0463 -0.0311 -0.0149 -0.0044 -0.0004 0 0.0003 0.0001 0.0007 0.0023 ) #( -0.0237 -0.0267 -0.0189 -0.0021 0.0146 0.0121 -0.0036 -0.0392 -0.074 -0.0726 -0.0491 -0.0316 -0.0208 -0.0161 -0.0119 -0.0111 -0.0137 -0.0128 -0.0124 ) #( -0.0019 -0.0043 0.0052 0.0399 0.0727 0.0747 0.0338 -0.0025 -0.02 -0.0231 -0.0128 0.0005 0.0106 0.016 0.013 0.0122 0.014 0.016 0.0208 ) ) )
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> fmriFrontalBySubject [
	"Answer, for the events stim and cue, the frontal signal of each of the 14 subjects at the timepoints 0 to 18."

	^ #( #( #( -0.0215 -0.0211 -0.009 0.0267 0.0706 0.0854 0.0594 0.008 -0.0428 -0.0701 -0.0604 -0.0261 0.0031 0.0033 -0.0027 -0.012 -0.0214 -0.0393 -0.0484 ) #( -0.046 -0.0603 -0.0375 0.0576 0.2021 0.3159 0.3213 0.2049 0.0367 -0.0928 -0.1433 -0.1336 -0.0934 -0.0527 -0.021 -0.0051 -0.0027 -0.0157 -0.0359 ) #( -0.017 -0.0364 -0.0107 0.0575 0.1282 0.1499 0.1011 0.0148 -0.0573 -0.0861 -0.0759 -0.0494 -0.027 -0.0161 -0.0104 -0.0138 -0.0306 -0.0491 -0.0585 ) #( 0.0111 -0.0103 -0.0573 -0.0752 -0.0018 0.148 0.2822 0.319 0.2483 0.1278 0.0125 -0.0675 -0.1035 -0.1074 -0.0904 -0.0631 -0.034 -0.0144 -0.0109 ) #( -0.0175 -0.0505 -0.0228 0.1205 0.3243 0.4556 0.4107 0.2185 0.011 -0.1087 -0.1324 -0.1079 -0.0804 -0.0712 -0.0707 -0.0709 -0.0659 -0.0625 -0.0633 ) #( -0.023 -0.0272 0.0038 0.0866 0.186 0.236 0.1964 0.0882 -0.0257 -0.0974 -0.1185 -0.1039 -0.0795 -0.0546 -0.0377 -0.028 -0.0268 -0.0299 -0.031 ) #( -0.0079 0.0096 0.0254 0.0611 0.1349 0.2135 0.2468 0.2039 0.1088 0.0086 -0.076 -0.1382 -0.1555 -0.1328 -0.0885 -0.0401 -0.0029 0.0386 0.0465 ) #( -0.0209 -0.0235 0.0018 0.064 0.1335 0.1762 0.1711 0.1268 0.0665 0.0121 -0.0249 -0.0426 -0.0425 -0.0262 -0.0009 0.0152 0.0143 0.0012 -0.0196 ) #( 0.0189 -0.0092 -0.0425 -0.047 -0.0121 0.0428 0.0861 0.1028 0.0875 0.0468 -0.0087 -0.0607 -0.0968 -0.1094 -0.1022 -0.0848 -0.0645 -0.0427 -0.0111 ) #( 0.0029 -0.0056 -0.0144 0.0021 0.0406 0.059 0.0328 -0.0182 -0.0671 -0.0966 -0.1012 -0.0928 -0.0837 -0.0755 -0.0618 -0.048 -0.0367 -0.0301 -0.01 ) #( 0.0744 0.0636 0.0309 0.0096 0.03 0.0727 0.0922 0.0711 0.0283 -0.0027 -0.0154 -0.0201 -0.0194 -0.0137 -0.0072 -0.0041 -0.0031 -0.0046 -0.0089 ) #( -0.0284 -0.0462 -0.0552 -0.015 0.076 0.1607 0.1761 0.1009 -0.0173 -0.1143 -0.1598 -0.1546 -0.1154 -0.0652 -0.0296 -0.0169 -0.0208 -0.0253 -0.0308 ) #( 0.0384 0.0448 0.0751 0.1127 0.123 0.091 0.0328 -0.0156 -0.0416 -0.0473 -0.0436 -0.0354 -0.0326 -0.0327 -0.0398 -0.0497 -0.0595 -0.0601 -0.0623 ) #( -0.0383 -0.0465 -0.0242 0.0483 0.1477 0.2112 0.1959 0.1149 0.0136 -0.0681 -0.1103 -0.1142 -0.0901 -0.0552 -0.0225 -0.0001 0.0141 0.0235 0.0244 ) ) #( #( 0.0078 0.0164 0.0243 0.0479 0.0698 0.0671 0.0508 0.0346 0.0182 0.01 0.011 0.0075 -0.0071 -0.0217 -0.0241 -0.0196 -0.0172 -0.0104 -0.0035 ) #( -0.0409 -0.0456 -0.0271 0.0377 0.1125 0.1286 0.0588 -0.0538 -0.1361 -0.146 -0.098 -0.0328 0.0123 0.0284 0.0202 0.0126 0.0046 -0.0004 -0.0015 ) #( 0.0078 -0.0105 -0.009 0.0099 0.0132 -0.0134 -0.0544 -0.0784 -0.0697 -0.0377 -0.0038 0.0227 0.0424 0.0479 0.039 0.0247 0.0145 0.0103 0.0153 ) #( -0.0005 0.0007 0.0025 0.0199 0.0534 0.0804 0.0739 0.0267 -0.0338 -0.0775 -0.0933 -0.089 -0.0707 -0.0476 -0.0306 -0.0224 -0.0168 -0.0141 -0.0234 ) #( -0.0391 -0.0317 0.0188 0.1185 0.2042 0.1885 0.0635 -0.0868 -0.1608 -0.1366 -0.0666 -0.0247 -0.017 -0.0215 -0.0268 -0.0325 -0.0409 -0.0448 -0.0456 ) #( -0.027 -0.0185 0.0021 0.0257 0.0408 0.0358 0.0126 -0.0144 -0.0283 -0.0288 -0.0255 -0.0233 -0.0181 -0.015 -0.0172 -0.0195 -0.0101 0.0059 0.0225 ) #( 0.0187 0.0141 0.0092 0.0089 0.0024 -0.0077 -0.0215 -0.0423 -0.064 -0.0709 -0.0642 -0.052 -0.0437 -0.0377 -0.0208 0.0101 0.0315 0.0204 0.0122 ) #( -0.043 -0.0452 -0.043 -0.0397 -0.0308 -0.0179 -0.0033 0.0088 0.0158 0.0144 0.0056 -0.0051 -0.014 -0.0175 -0.0198 -0.0275 -0.0397 -0.0445 -0.0374 ) #( 0.0104 -0.0047 -0.0125 -0.005 0.0078 0.0183 0.0224 0.019 0.0073 -0.0057 -0.0151 -0.0148 -0.0074 0.0084 0.0218 0.0254 0.0163 0.0138 0.0144 ) #( -0.0081 0.0053 0.028 0.0486 0.0549 0.047 0.0269 0.0036 -0.0087 -0.0031 0.0105 0.0204 0.0243 0.0201 0.0105 0.0022 -0.0043 -0.0049 -0.0006 ) #( -0.0124 -0.0225 -0.0199 -0.0124 -0.0041 -0.009 -0.0275 -0.0471 -0.0525 -0.0393 -0.0161 -0.0015 0.0057 0.0044 0.0072 0.0112 0.0102 0.0052 -0.0033 ) #( -0.05 -0.0588 -0.0568 -0.0368 -0.0045 0.0153 0.0057 -0.0254 -0.0449 -0.0361 -0.0041 0.0305 0.0558 0.0595 0.0501 0.0471 0.0571 0.0738 0.0905 ) #( 0.0052 -0.0072 -0.0075 -0.0022 -0.0005 -0.0068 -0.0089 -0.0049 -0.0032 -0.0077 -0.0094 -0.0063 -0.003 -0.0044 -0.0033 -0.0045 -0.0017 0.0037 0.0044 ) #( -0.0126 -0.0103 0.0044 0.0341 0.0587 0.0567 0.0224 -0.0291 -0.071 -0.083 -0.0663 -0.0404 -0.0207 -0.0094 -0.0057 -0.0031 -0.0025 -0.0042 -0.0122 ) ) )
]

{ #category : 'data' }
MRLinePlotSeabornExamples class >> fmriFrontalRowsOf: anEventIndex [
	"Answer the rows of the frontal signal of the event at anEventIndex (1 for stim, 2 for cue): the signals and their timepoints, one per subject and timepoint."

	| signals timepoints |
	signals := OrderedCollection new.
	timepoints := OrderedCollection new.
	(self fmriFrontalBySubject at: anEventIndex) do: [ :subject |
		subject doWithIndex: [ :each :index |
			signals add: each.
			timepoints add: index - 1 ] ].
	^ {
		  signals asArray.
		  timepoints asArray }
]

{ #category : 'private - data' }
MRLinePlotSeabornExamples class >> huslColors [
	"Answer the 12 colors of a categorical variable of more than 10 values: evenly spaced hues of equal lightness."

	^ { (Color r: 0.9709 g: 0.4518 b: 0.544). (Color r: 0.9154 g: 0.5166 b: 0.1894). (Color r: 0.744 g: 0.6017 b: 0.188). (Color r: 0.5985 g: 0.6491 b: 0.1871). (Color r: 0.312 g: 0.7011 b: 0.186). (Color r: 0.1965 g: 0.6963 b: 0.5226). (Color r: 0.2037 g: 0.6854 b: 0.6508). (Color r: 0.211 g: 0.6735 b: 0.7578). (Color r: 0.2259 g: 0.647 b: 0.9391). (Color r: 0.6487 g: 0.5574 b: 0.9625). (Color r: 0.9128 g: 0.4127 b: 0.962). (Color r: 0.9669 g: 0.4177 b: 0.7643) }
]
