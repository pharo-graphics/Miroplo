"
I gather the point plots of the seaborn documentation of `pointplot`, drawn with `MRErrorBarPlot` on the body mass of the penguins of the three islands: a mean per island with its error bar.

## Examples

```
MRErrorBarPlotSeabornExamples examplePenguinsBySex.
MRErrorBarPlotSeabornExamples examplePenguinsDodged
```

## Design Rationale

- My `base…` methods carry `<baseExampleOf: #MRErrorBarPlot>`, so that the Studio lists them with the base examples of `MRErrorBarPlot`.
- The statistics are precomputed from seaborn-data `penguins.csv` (the 342 penguins whose mass is known), in `penguinMassOfAll`, `penguinMassOfMales` and `penguinMassOfFemales`: per island the mean, the standard deviation and the half-width of the 95% confidence interval. Seaborn bootstraps that interval; I use 1.96 standard errors, which differs from it by a few grams and keeps the charts deterministic.
- The islands sit at 0, 1 and 2, in the order of seaborn, and are named by `xTicks:labels:`.
"
Class {
	#name : 'MRErrorBarPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-ErrorBar',
	#package : 'Miroplo',
	#tag : 'ErrorBar'
}

{ #category : 'examples' }
MRErrorBarPlotSeabornExamples class >> baseSeabornPenguinsBySex [
	"The same means for the males and the females: seaborn's hue='sex'."

	<baseExampleOf: #MRErrorBarPlot>
	^ (self chartOf: {
		   ((self
			     pointsOf: self penguinMassOfMales
			     shiftedBy: 0
			     errors: 3
			     color: MRLinePlotSeabornExamples deepColors first)
			    label: 'Male';
			    yourself).
		   ((self
			     pointsOf: self penguinMassOfFemales
			     shiftedBy: 0
			     errors: 3
			     color: (MRLinePlotSeabornExamples deepColors at: 2))
			    label: 'Female';
			    yourself) })
		  legend;
		  yourself
]

{ #category : 'examples' }
MRErrorBarPlotSeabornExamples class >> baseSeabornPenguinsDodged [
	"The means of each sex side by side, without lines, with error bars of one standard deviation ending with caps: seaborn's dodge=.4, linestyle='none', errorbar='sd', capsize=.4."

	<baseExampleOf: #MRErrorBarPlot>
	^ (self chartOf: ({
		    self penguinMassOfMales.
		    self penguinMassOfFemales } withIndexCollect: [ :stats :index |
			    (self
				     pointsOf: stats
				     shiftedBy: index * 0.4 - 0.6
				     errors: 2
				     color: (MRLinePlotSeabornExamples deepColors at: index))
				    hideLine;
				    capSize: 8;
				    label: (#( 'Male' 'Female' ) at: index);
				    yourself ]))
		  legend;
		  yourself
]

{ #category : 'examples' }
MRErrorBarPlotSeabornExamples class >> baseSeabornPenguinsMass [
	"The mean body mass of the penguins of each island and its 95% confidence interval: seaborn's pointplot(data=penguins, x='island', y='body_mass_g')."

	<baseExampleOf: #MRErrorBarPlot>
	^ self chartOf: { (self
		   pointsOf: self penguinMassOfAll
		   shiftedBy: 0
		   errors: 3
		   color: MRLinePlotSeabornExamples deepColors first) }
]

{ #category : 'private - demo' }
MRErrorBarPlotSeabornExamples class >> chartOf: somePlotters [
	"Answer a chart of somePlotters over the islands, labeled as seaborn labels it."

	| chart |
	chart := MRChart new.
	somePlotters do: [ :each | chart addPlotter: each ].
	^ chart
		  xTicks: #( 0 1 2 ) labels: self islands;
		  xLimits: #( -0.5 2.5 );
		  xLabel: 'island';
		  yLabel: 'body_mass_g';
		  yourself
]

{ #category : 'examples' }
MRErrorBarPlotSeabornExamples class >> examplePenguinsBySex [

	<example>
	^ self figureOf: self baseSeabornPenguinsBySex
]

{ #category : 'examples' }
MRErrorBarPlotSeabornExamples class >> examplePenguinsDodged [

	<example>
	^ self figureOf: self baseSeabornPenguinsDodged
]

{ #category : 'private - demo' }
MRErrorBarPlotSeabornExamples class >> figureOf: aChart [

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'data' }
MRErrorBarPlotSeabornExamples class >> islands [

	^ #( 'Torgersen' 'Biscoe' 'Dream' )
]

{ #category : 'data' }
MRErrorBarPlotSeabornExamples class >> penguinMassOfAll [
	"Answer the body mass (g) of the penguins of Torgersen, Biscoe and Dream: the means, the standard deviations and the half-widths of the 95% confidence intervals, one per island."

	^ #( #( 3706.4 4716.0 3712.9 ) #( 445.1 782.9 416.6 ) #( 122.2 118.7 73.3 ) )
]

{ #category : 'data' }
MRErrorBarPlotSeabornExamples class >> penguinMassOfFemales [
	"Answer the statistics of `penguinMassOfAll` for the females."

	^ #( #( 3395.8 4319.4 3446.3 ) #( 259.1 659.7 269.5 ) #( 103.7 144.6 67.6 ) )
]

{ #category : 'data' }
MRErrorBarPlotSeabornExamples class >> penguinMassOfMales [
	"Answer the statistics of `penguinMassOfAll` for the males."

	^ #( #( 4034.8 5104.5 3987.1 ) #( 372.5 714.2 349.5 ) #( 152.2 153.7 87.0 ) )
]

{ #category : 'private - demo' }
MRErrorBarPlotSeabornExamples class >> pointsOf: someStatistics shiftedBy: aNumber errors: anIndex color: aColor [
	"Answer the means of someStatistics (see `penguinMassOfAll`) at the islands shifted by aNumber, with the errors at anIndex (2 the standard deviations, 3 the confidence intervals), in aColor."

	^ (MRErrorBarPlot xValues: (#( 0 1 2 ) collect: [ :each | each + aNumber ]) yValues: someStatistics first)
		  yErrors: (someStatistics at: anIndex);
		  marker: MRMarker circle;
		  color: aColor;
		  errorLineWidth: 1.5;
		  yourself
]
