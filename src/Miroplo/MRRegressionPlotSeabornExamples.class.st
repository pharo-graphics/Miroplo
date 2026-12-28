"
I gather the regression plots of the seaborn documentation of `regplot` and `lmplot`, and of its regression tutorial: the penguins (bill depth against bill length, over all and per species) and Anscombe's quartet.

## Examples

```
MRRegressionPlotSeabornExamples exampleAnscombe.
MRRegressionPlotSeabornExamples examplePenguins
```

## Design Rationale

- The penguins come from `MRHexbinPlotSeabornExamples`; their species are the ranges of rows of seaborn's file (`penguinSpecies`), so the data stays in one place.
- Anscombe's quartet shows why to look at a regression rather than its numbers: four datasets with the same line, and the second one is a parabola (`order: 2`).

## Usage

1. The Studio lists my `<baseExampleOf: #MRRegressionPlot>` methods among the base examples of `MRRegressionPlot`.
2. My `example…` methods open figures.
"
Class {
	#name : 'MRRegressionPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Regression',
	#package : 'Miroplo',
	#tag : 'Regression'
}

{ #category : 'data' }
MRRegressionPlotSeabornExamples class >> anscombe [
	"Answer Anscombe's quartet: four datasets, as (x values -> y values), with the same means, variances and regression line, and very different shapes."

	^ {
		  (self anscombeX -> #( 8.04 6.95 7.58 8.81 8.33 9.96 7.24 4.26 10.84 4.82 5.68 )).
		  (self anscombeX -> #( 9.14 8.14 8.74 8.77 9.26 8.10 6.13 3.10 9.13 7.26 4.74 )).
		  (self anscombeX -> #( 7.46 6.77 12.74 7.11 7.81 8.84 6.08 5.39 8.15 6.42 5.73 )).
		  (#( 8 8 8 8 8 8 8 19 8 8 8 ) -> #( 6.58 5.76 7.71 8.84 8.47 7.04 5.25 12.50 5.56 7.91 6.89 )) }
]

{ #category : 'data' }
MRRegressionPlotSeabornExamples class >> anscombeX [
	"Answer the x values of the first three datasets of Anscombe's quartet."

	^ #( 10 8 13 9 11 14 6 4 12 7 5 )
]

{ #category : 'base examples' }
MRRegressionPlotSeabornExamples class >> baseSeabornAnscombeQuadratic [
	"The second dataset of Anscombe's quartet fitted by a parabola, which the line misses: seaborn's lmplot of the dataset II with order=2."

	<baseExampleOf: #MRRegressionPlot>
	| dataset |
	dataset := self anscombe second.
	^ MRChart new
		  addPlotter: ((MRRegressionPlot xValues: dataset key yValues: dataset value)
			   order: 2;
			   markerSize: 8;
			   yourself);
		  xLabel: 'x';
		  yLabel: 'y';
		  yourself
]

{ #category : 'base examples' }
MRRegressionPlotSeabornExamples class >> baseSeabornPenguins [
	"The bill depth against the bill length of all the penguins, with the fitted line and its 95% band: seaborn's regplot(data=penguins, x='bill_length_mm', y='bill_depth_mm')."

	<baseExampleOf: #MRRegressionPlot>
	^ self penguinChartOf:
		  { (MRRegressionPlot
			   xValues: MRHexbinPlotSeabornExamples penguinBillLengths
			   yValues: MRHexbinPlotSeabornExamples penguinBillDepths) }
]

{ #category : 'base examples' }
MRRegressionPlotSeabornExamples class >> baseSeabornPenguinsBySpecies [
	"One fit per species: seaborn's lmplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', hue='species'). Within each species deeper bills go with longer ones, though over all the penguins the line goes down: Simpson's paradox."

	<baseExampleOf: #MRRegressionPlot>
	^ (self penguinChartOf: (self penguinSpecies collect: [ :each | self regressionOf: each ]))
		  legend;
		  yourself
]

{ #category : 'examples' }
MRRegressionPlotSeabornExamples class >> exampleAnscombe [
	"Show the four datasets of Anscombe's quartet with their fitted lines, all the same, then the second one fitted by a parabola: seaborn's regression tutorial."

	<example>
	| figure |
	figure := MRFigure rows: 2 columns: 3.
	figure extent: 1300 @ 750.
	self anscombe withIndexDo: [ :each :index |
		figure chartAtRow: index - 1 // 2 + 1 column: index - 1 \\ 2 + 1 put: (MRChart new
			 addPlotter: ((MRRegressionPlot xValues: each key yValues: each value)
				  markerSize: 8;
				  yourself);
			 title: 'dataset ' , (#( 'I' 'II' 'III' 'IV' ) at: index);
			 yourself) ].
	figure chartAtRow: 1 column: 3 put: (self baseSeabornAnscombeQuadratic
		 title: 'II, order: 2';
		 yourself).
	figure chartAtRow: 2 column: 3 put: (MRChart new
		 addPlotter: ((MRRegressionPlot xValues: self anscombe third key yValues: self anscombe third value)
			  markerSize: 8;
			  hideBand;
			  extendToLimits;
			  yourself);
		 title: 'III, hideBand, extendToLimits';
		 yourself).
	^ figure show: 'Anscombe''s quartet'
]

{ #category : 'examples' }
MRRegressionPlotSeabornExamples class >> examplePenguins [
	"Show the regression of the bill depth on the bill length, over all the penguins and per species."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 2.
	figure extent: 1100 @ 450.
	figure chartAtRow: 1 column: 1 put: self baseSeabornPenguins.
	figure chartAtRow: 1 column: 2 put: self baseSeabornPenguinsBySpecies.
	^ figure show: 'Penguin bills'
]

{ #category : 'private' }
MRRegressionPlotSeabornExamples class >> penguinChartOf: somePlots [

	| chart |
	chart := MRChart new.
	somePlots do: [ :each | chart addPlotter: each ].
	^ chart
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'data' }
MRRegressionPlotSeabornExamples class >> penguinSpecies [
	"Answer the species of the penguins and the range of their rows in MRHexbinPlotSeabornExamples penguinBillLengths and penguinBillDepths, in the order of seaborn's file."

	^ {
		  ('Adelie' -> (1 to: 151)).
		  ('Chinstrap' -> (152 to: 219)).
		  ('Gentoo' -> (220 to: 342)) }
]

{ #category : 'private' }
MRRegressionPlotSeabornExamples class >> regressionOf: aSpecies [
	"Answer the regression of the bill depth on the bill length of the penguins of aSpecies, an association from its name to its rows, labelled with its name."

	| lengths depths |
	lengths := MRHexbinPlotSeabornExamples penguinBillLengths.
	depths := MRHexbinPlotSeabornExamples penguinBillDepths.
	^ (MRRegressionPlot
		   xValues: (aSpecies value collect: [ :each | lengths at: each ])
		   yValues: (aSpecies value collect: [ :each | depths at: each ]))
		  label: aSpecies key;
		  yourself
]
