"
I gather the bivariate density plots of the seaborn documentation of `kdeplot`: the bills of the penguins as contour lines, filled, one density per species, and few levels over the points.

## Examples

```
MRBivariateDensityPlotSeabornExamples examplePenguins
```

## Design Rationale

- The penguins come from `MRHexbinPlotSeabornExamples` and their species from `MRRegressionPlotSeabornExamples penguinSpecies`, so that the data stays in one place.

## Usage

1. The Studio lists my `<baseExampleOf: #MRBivariateDensityPlot>` methods among the base examples of `MRBivariateDensityPlot`.
2. `examplePenguins` opens the four of them in a figure.
"
Class {
	#name : 'MRBivariateDensityPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Contour',
	#package : 'Miroplo',
	#tag : 'Contour'
}

{ #category : 'base examples' }
MRBivariateDensityPlotSeabornExamples class >> baseSeabornPenguinsBySpecies [
	"One density per species: seaborn's kdeplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', hue='species')."

	<baseExampleOf: #MRBivariateDensityPlot>
	^ (self chartOf: (MRRegressionPlotSeabornExamples penguinSpecies collect: [ :each | self densityOf: each ]))
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRBivariateDensityPlotSeabornExamples class >> baseSeabornPenguinsFilled [
	"The density of the bills of the penguins, filled: seaborn's kdeplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', fill=True)."

	<baseExampleOf: #MRBivariateDensityPlot>
	^ self chartOf: { (MRBivariateDensityPlot instancePenguinBills
		   displayedAsAreas;
		   yourself) }
]

{ #category : 'base examples' }
MRBivariateDensityPlotSeabornExamples class >> baseSeabornPenguinsOverPoints [
	"Few levels in black over the points, the lowest enclosing 80% of the mass: seaborn's scatterplot then kdeplot(levels=5, thresh=.2, color='k'). The density is the first plotter, the one the Studio sets."

	<baseExampleOf: #MRBivariateDensityPlot>
	^ self chartOf: {
		  (MRBivariateDensityPlot instancePenguinBills
			   levels: 4;
			   threshold: 0.2;
			   color: Color black;
			   yourself).
		  ((MRScatterPlot xValues: MRHexbinPlotSeabornExamples penguinBillLengths yValues: MRHexbinPlotSeabornExamples penguinBillDepths)
			   alpha: 0.5;
			   yourself) }
]

{ #category : 'private' }
MRBivariateDensityPlotSeabornExamples class >> chartOf: somePlots [

	| chart |
	chart := MRChart new.
	somePlots do: [ :each | chart addPlotter: each ].
	^ chart
		  xLabel: 'bill_length_mm';
		  yLabel: 'bill_depth_mm';
		  yourself
]

{ #category : 'private' }
MRBivariateDensityPlotSeabornExamples class >> densityOf: aSpecies [
	"Answer the density of the bills of the penguins of aSpecies, an association from its name to its rows, labelled with its name."

	| lengths depths |
	lengths := MRHexbinPlotSeabornExamples penguinBillLengths.
	depths := MRHexbinPlotSeabornExamples penguinBillDepths.
	^ (MRBivariateDensityPlot
		   xValues: (aSpecies value collect: [ :each | lengths at: each ])
		   yValues: (aSpecies value collect: [ :each | depths at: each ]))
		  label: aSpecies key;
		  yourself
]

{ #category : 'examples' }
MRBivariateDensityPlotSeabornExamples class >> examplePenguins [
	"Show the densities of the bills of the penguins: lines, filled, one per species, and over the points."

	<example>
	^ self figureOfPenguins show: 'Densities of the penguin bills'
]

{ #category : 'private' }
MRBivariateDensityPlotSeabornExamples class >> figureOfPenguins [

	| figure |
	figure := MRFigure rows: 2 columns: 2.
	figure extent: 1000 @ 750.
	figure chartAtRow: 1 column: 1 put: (MRBivariateDensityPlot basePenguinBills
		 title: 'contour lines';
		 yourself).
	figure chartAtRow: 1 column: 2 put: (self baseSeabornPenguinsFilled
		 title: 'displayedAsAreas';
		 yourself).
	figure chartAtRow: 2 column: 1 put: (self baseSeabornPenguinsBySpecies
		 title: 'one per species';
		 yourself).
	figure chartAtRow: 2 column: 2 put: (self baseSeabornPenguinsOverPoints
		 title: 'levels: 4, threshold: 0.2, over the points';
		 yourself).
	^ figure
]
