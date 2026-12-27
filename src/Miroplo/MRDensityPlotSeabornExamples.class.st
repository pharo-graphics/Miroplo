"
I hold the univariate examples of seaborn's kdeplot (https://seaborn.pydata.org/generated/seaborn.kdeplot.html), drawn with `MRDensityPlot`, so that Miroplo's density API can be compared with seaborn's.

## Examples

```
MRDensityPlotSeabornExamples exampleTipsByTime.
MRDensityPlotSeabornExamples exampleTipsStacked
```

## Design Rationale

- Each example builds its chart with a `baseSeaborn…` method, marked `<baseExampleOf: #MRDensityPlot>`, so that the studio lists it among the base examples of `MRDensityPlot`; it names its classes, since the studio copies its body as code.
- The data are seaborn's `tips` (https://github.com/mwaskom/seaborn-data): the total bills of 244 meals, 68 at lunch and 176 at dinner.
- `hue=""time""` is one dataset per time, Lunch then Dinner; `y=""total_bill""` is `beHorizontal`; `multiple=""stack""` is `stacked`, `multiple=""fill""` is `stackedAsFractions`; `cut=0` is `cut: 0`.
- seaborn's `bw_adjust` multiplies Scott's factor, while `bandwidthFactor:` gives the factor itself: the examples pass Scott's factor for 244 values times bw_adjust.
- The colors are seaborn's default palette (deep).

## Not drawn yet

- With a hue, seaborn weights each layered curve by the share of its subset (common_norm); `MRDensityPlot` weights the densities only when stacked, so the layered lunch and dinner curves each have an area of 1.
- The bivariate, cumulative, weighted and log-scaled examples, and seaborn's theme.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRDensityPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTips [
	"The density of the total bills of all the meals."

	<baseExampleOf: #MRDensityPlot>
	^ MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
		   displayedAsOutlines;
		   color: MRDensityPlotSeabornExamples deepColors first;
		   yourself)
]

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTipsByTime [
	"One density per time of the meal, Lunch and Dinner."

	<baseExampleOf: #MRDensityPlot>
	^ (MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: { MRDensityPlotSeabornExamples tipsLunchBills. MRDensityPlotSeabornExamples tipsDinnerBills })
		   displayedAsOutlines;
		   color: MRDensityPlotSeabornExamples deepColors;
		   label: #( 'Lunch' 'Dinner' );
		   yourself))
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTipsFractions [
	"The stacked densities scaled to sum to 1 at each bill: the fraction of lunches and dinners around each bill, seaborn's multiple fill."

	<baseExampleOf: #MRDensityPlot>
	^ (MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: { MRDensityPlotSeabornExamples tipsLunchBills. MRDensityPlotSeabornExamples tipsDinnerBills })
		   stackedAsFractions;
		   alpha: 0.25;
		   color: MRDensityPlotSeabornExamples deepColors;
		   label: #( 'Lunch' 'Dinner' );
		   yourself))
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTipsLessSmoothing [
	"Less smoothing: Scott's factor times 0.2, seaborn's bw_adjust=.2."

	<baseExampleOf: #MRDensityPlot>
	^ MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
		   bandwidthFactor: 244 ** -0.2 * 0.2;
		   displayedAsOutlines;
		   color: MRDensityPlotSeabornExamples deepColors first;
		   yourself)
]

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTipsMoreSmoothingCut [
	"More smoothing, Scott's factor times 5, stopped at the extreme values: seaborn's bw_adjust=5, cut=0."

	<baseExampleOf: #MRDensityPlot>
	^ MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
		   bandwidthFactor: 244 ** -0.2 * 5;
		   cut: 0;
		   displayedAsOutlines;
		   color: MRDensityPlotSeabornExamples deepColors first;
		   yourself)
]

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTipsOnY [
	"The same density along the y axis."

	<baseExampleOf: #MRDensityPlot>
	^ MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: MRDensityPlotSeabornExamples tipsBills)
		   displayedAsOutlines;
		   beHorizontal;
		   color: MRDensityPlotSeabornExamples deepColors first;
		   yourself)
]

{ #category : 'base examples' }
MRDensityPlotSeabornExamples class >> baseSeabornTipsStacked [
	"The densities of lunch and dinner stacked, each weighted by its share of the meals: seaborn's multiple stack."

	<baseExampleOf: #MRDensityPlot>
	^ (MRDensityPlotSeabornExamples chartOf: ((MRDensityPlot values: { MRDensityPlotSeabornExamples tipsLunchBills. MRDensityPlotSeabornExamples tipsDinnerBills })
		   stacked;
		   alpha: 0.25;
		   color: MRDensityPlotSeabornExamples deepColors;
		   label: #( 'Lunch' 'Dinner' );
		   yourself))
		  legend;
		  yourself
]

{ #category : 'private' }
MRDensityPlotSeabornExamples class >> chartOf: aDensityPlot [
	"Answer a chart of aDensityPlot, with the labels of seaborn."

	^ MRChart new
		addPlotter: aDensityPlot;
		xLabel: (aDensityPlot isHorizontal ifTrue: [ 'Density' ] ifFalse: [ 'total_bill' ]);
		yLabel: (aDensityPlot isHorizontal ifTrue: [ 'total_bill' ] ifFalse: [ 'Density' ]);
		yourself
]

{ #category : 'private - data' }
MRDensityPlotSeabornExamples class >> deepColors [
	"Answer the first two colors of the default palette."

	^ {
		  (Color r: 76 g: 114 b: 176 range: 255).
		  (Color r: 221 g: 132 b: 82 range: 255) }
]

{ #category : 'examples' }
MRDensityPlotSeabornExamples class >> exampleTipsByTime [

	<example>
	^ self figureOf: self baseSeabornTipsByTime
]

{ #category : 'examples' }
MRDensityPlotSeabornExamples class >> exampleTipsStacked [

	<example>
	^ self figureOf: self baseSeabornTipsStacked
]

{ #category : 'private' }
MRDensityPlotSeabornExamples class >> figureOf: aChart [

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - data' }
MRDensityPlotSeabornExamples class >> tipsBills [
	"Answer the total bills of all the meals."

	^ self tipsLunchBills , self tipsDinnerBills
]

{ #category : 'private - data' }
MRDensityPlotSeabornExamples class >> tipsDinnerBills [
	"Answer the total bills of the meals at dinner."

	^ #( 16.99 10.34 21.01 23.68 24.59 25.29 8.77 26.88 15.04 14.78 10.27 35.26 15.42 18.43 14.83 21.58 10.33 16.29 16.97 20.65 17.92 20.29 15.77 39.42 19.82 17.81 13.37 12.69 21.7 19.65 9.55 18.35 15.06 20.69 17.78 24.06 16.31 16.93 18.69 31.27 16.04 17.46 13.94 9.68 30.4 18.29 22.23 32.4 28.55 18.04 12.54 10.29 34.81 9.94 25.56 19.49 38.01 26.41 11.24 48.27 20.29 13.81 11.02 18.29 17.59 20.08 16.45 3.07 20.23 15.01 12.02 17.07 26.86 25.28 14.73 10.51 17.92 28.97 22.49 5.75 16.32 22.75 40.17 27.28 12.03 21.01 12.46 11.35 15.38 44.3 22.42 20.92 15.36 20.49 25.21 18.24 14.31 14 7.25 38.07 23.95 25.71 17.31 29.93 14.07 13.13 17.26 24.55 19.77 29.85 48.17 25 13.39 16.49 21.5 12.66 16.21 13.81 17.51 24.52 20.76 31.71 10.59 10.63 50.81 15.81 7.25 31.85 16.82 32.9 17.89 14.48 9.6 34.63 34.65 23.33 45.35 23.17 40.55 20.69 20.9 30.46 18.15 23.1 15.69 26.59 38.73 24.27 12.76 30.06 25.89 48.33 13.27 28.17 12.9 28.15 11.59 7.74 30.14 20.45 13.28 22.12 24.01 15.69 11.61 10.77 15.53 10.07 12.6 32.83 35.83 29.03 27.18 22.67 17.82 18.78 )
]

{ #category : 'private - data' }
MRDensityPlotSeabornExamples class >> tipsLunchBills [
	"Answer the total bills of the meals at lunch."

	^ #( 27.2 22.76 17.29 19.44 16.66 10.07 32.68 15.98 34.83 13.03 18.28 24.71 21.16 10.65 12.43 24.08 11.69 13.42 14.26 15.95 12.48 29.8 8.52 14.52 11.38 22.82 19.08 20.27 11.17 12.26 18.26 8.51 10.33 14.15 16 13.16 17.47 34.3 41.19 27.05 16.43 8.35 18.64 11.87 9.78 7.51 19.81 28.44 15.48 16.58 7.56 10.34 43.11 13 13.51 18.71 12.74 13 16.4 20.53 16.47 12.16 13.42 8.58 15.98 13.42 16.27 10.09 )
]
