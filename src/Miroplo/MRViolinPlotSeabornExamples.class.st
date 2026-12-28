"
I hold examples of seaborn's violinplot (https://seaborn.pydata.org/generated/seaborn.violinplot.html), drawn with `MRViolinPlot`, so that Miroplo's violin API can be compared with seaborn's.

## Examples

```
MRViolinPlotSeabornExamples exampleTitanicAgeByClass.
MRViolinPlotSeabornExamples exampleTitanicSplit
```

## Design Rationale

- Each example builds its chart with a `baseSeaborn…` method, marked `<baseExampleOf: #MRViolinPlot>`, so that the studio lists it among the base examples of `MRViolinPlot`; it names its classes, since the studio copies its body as code.
- The data are seaborn's `titanic` (https://github.com/mwaskom/seaborn-data): the ages of the 714 passengers whose age is known, by class and by whether they survived.
- `hue=""alive""` is `MRViolinPlot class>>groups:labels:`, one violin plot per value of alive, dodged around each class; `split=True` puts them at the same positions, one `displayedAsLowHalf`, the other `displayedAsHighHalf`. `inner=""quart""` is `quantiles: #( 0.25 0.5 0.75 )` without extrema.
- A categorical axis is the positions 1, 2, 3 labeled with `positionLabels:`; seaborn's default inner box is `showInnerBox`, the default, and its cut=2 is `cut: 2`.
- The colors are seaborn's default palette (deep).

## Not drawn yet

- The points and sticks of `inner=""point""` and `""stick""`, `fill=False`, `density_norm=""count""` and `gap`.

## Usage

I have no instances: evaluate and inspect my class-side examples, or send `show:` to their figure for a window.
"
Class {
	#name : 'MRViolinPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Violin',
	#package : 'Miroplo',
	#tag : 'Violin'
}

{ #category : 'base examples' }
MRViolinPlotSeabornExamples class >> baseSeabornTitanicAge [
	"The ages of the passengers, one horizontal violin with its inner box: seaborn's default."

	<baseExampleOf: #MRViolinPlot>
	^ MRChart new
		addPlotter: ((MRViolinPlot values: (MRViolinPlotSeabornExamples titanicAgesByClass flatCollect: [ :each | each ]))
			beHorizontal;
			widths: 0.8;
			cut: 2;
			hideExtrema;
			color: MRViolinPlotSeabornExamples deepColors first;
			edgeColor: Color darkGray;
			yourself);
		xLabel: 'age';
		hideYTicks;
		yourself
]

{ #category : 'base examples' }
MRViolinPlotSeabornExamples class >> baseSeabornTitanicAgeByClass [
	"The ages of the passengers of each class, horizontal violins along the age axis, with their inner boxes."

	<baseExampleOf: #MRViolinPlot>
	^ MRChart new
		addPlotter: ((MRViolinPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			beHorizontal;
			widths: 0.8;
			cut: 2;
			hideExtrema;
			color: MRViolinPlotSeabornExamples deepColors first;
			edgeColor: Color darkGray;
			positionLabels: #( 'First' 'Second' 'Third' );
			yourself);
		xLabel: 'age';
		yLabel: 'class';
		yourself
]

{ #category : 'base examples' }
MRViolinPlotSeabornExamples class >> baseSeabornTitanicDodged [
	"The ages in each class of the passengers who died and who survived, side by side: seaborn's hue alive."

	<baseExampleOf: #MRViolinPlot>
	| chart |
	chart := MRChart new.
	(MRViolinPlot groups: { (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1). (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) } labels: #( 'First' 'Second' 'Third' ))
		withIndexDo: [ :violins :index |
			chart addPlotter: (violins
					 cut: 2;
					 hideExtrema;
					 edgeColor: Color darkGray;
					 color: (MRViolinPlotSeabornExamples deepColors at: index);
					 label: (#( 'no' 'yes' ) at: index);
					 yourself) ].
	^ chart
		xLabel: 'class';
		yLabel: 'age';
		legend;
		yourself
]

{ #category : 'base examples' }
MRViolinPlotSeabornExamples class >> baseSeabornTitanicSplit [
	"The same ages as split violins: who died on the left half, who survived on the right half, with their quartiles; seaborn's split=True, inner quart."

	<baseExampleOf: #MRViolinPlot>
	^ MRChart new
		addPlotter: ((MRViolinPlot values: (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1))
			displayedAsLowHalf;
			widths: 0.8;
			cut: 2;
			quantiles: #( 0.25 0.5 0.75 );
			hideExtrema;
			hideInnerBox;
			color: MRViolinPlotSeabornExamples deepColors first;
			positionLabels: #( 'First' 'Second' 'Third' );
			label: 'no';
			yourself);
		addPlotter: ((MRViolinPlot values: (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2))
			displayedAsHighHalf;
			widths: 0.8;
			cut: 2;
			quantiles: #( 0.25 0.5 0.75 );
			hideExtrema;
			hideInnerBox;
			color: MRViolinPlotSeabornExamples deepColors last;
			positionLabels: #( 'First' 'Second' 'Third' );
			label: 'yes';
			yourself);
		xLabel: 'class';
		yLabel: 'age';
		legend;
		yourself
]

{ #category : 'private - data' }
MRViolinPlotSeabornExamples class >> deepColors [
	"Answer the first two colors of the default palette."

	^ {
		  (Color r: 76 g: 114 b: 176 range: 255).
		  (Color r: 221 g: 132 b: 82 range: 255) }
]

{ #category : 'examples' }
MRViolinPlotSeabornExamples class >> exampleTitanicAgeByClass [

	<example>
	^ self figureOf: self baseSeabornTitanicAgeByClass
]

{ #category : 'examples' }
MRViolinPlotSeabornExamples class >> exampleTitanicSplit [

	<example>
	^ self figureOf: self baseSeabornTitanicSplit
]

{ #category : 'private' }
MRViolinPlotSeabornExamples class >> figureOf: aChart [

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - data' }
MRViolinPlotSeabornExamples class >> titanicAges [
	"Answer the ages of the passengers whose age is known, by class (First, Second, Third), then by alive (no, yes)."

	^ #( #( #( 54 19 40 28 42 65 45 28 46 71 21 47 24 54 37 24 51 61 56 50 44 62 52 40 37 2 45.5 38 29 45 22 27 50 64 30 65 47 56 58 55 71 25 18 47 45 50 64 62 36 61 58 47 31 60 49 36 70 19 29 46 39 38 31 33 ) #( 38 35 58 28 49 38 23 23 19 22 45 44 58 40 31 32 38 35 37 30 35 58 35 63 26 19 50 0.92 17 30 24 18 31 40 36 16 41 24 22 60 24 25 42 35 36 23 33 28 14 4 34 52 49 48 25 35 54 16 36 54 30 44 30 22 36 17 48 39 53 36 39 39 18 60 52 49 35 27 40 42 21 80 32 24 48 56 50 36 27 15 31 18 35 42 22 24 48 38 27 29 35 21 33 36 51 43 17 49 11 33 52 62 39 30 16 45 51 48 47 56 19 26 ) ) #( #( 35 66 27 32 21 34 29 21 32.5 25 23 18 19 36.5 42 51 30 19 24 30 42 30 27 18 59 24 44 19 33 29 54 36 36 30 26 43 54 28 25 36 38 29 18 46 23 34 30 31 36 48 34 23 27 28 54 47 37 26 57 31 24 23 32 25 70 60 25 52 39 52 34 50 25 23 23 18 57 16 39 34 39 35 31 16 28 44 21 24 28 27 ) #( 14 55 34 3 29 21 5 29 0.83 17 34 32.5 29 40 1 32 3 35 19 8 24 50 41 42 24 30 22 36 2 24 40 36 17 28 3 34 18 28 19 42 24 45 28 13 50 33 23 33 34 36 50 2 7 32 19 8 62 34 25 24 22 24 4 28 18 40 31 45 27 6 30 30 4 48 0.67 54 31 1 0.83 42 27 28 25 ) ) #( #( 22 35 2 20 39 14 2 31 8 21 18 40 18 7 21 28.5 11 22 4 19 26 16 26 25 22 16 24 29 20 26 59 28 33 37 28 38 14.5 22 20 17 21 70.5 2 45 33 20 47 16 19 9 55.5 40.5 30 44 26 17 1 45 28 4 21 18 36 9 40 36 42 28 34 45.5 2 32 24 22 51 22 20.5 29 22 30 25 29 30 41 16 45 7 65 28 16 33 22 24 24 23.5 19 28 22 27 61 16 42 23 15 25 28 40 45 35 30 18 19 3 20 19 32 1 28 22 31 26 21 28 20 51 21 10 21 29 28 18 17 21 20 25 34 38 38 22 29 22 9 50 30 21 21 24 17 21 37 28 24 32 22 40.5 39 17 30 9 11 33 40 24 19 29 16 19 22 35 47 36 49 44 36 30 39 35 34 26 27 21 21 26 51 9 32 41 20 2 19 21 18 32 40 36 43 18 24.5 43 20 14 14 19 18 25 44 42 18 25 26 29 19 33 17 20 25 11 28.5 48 24 16 31 33 23 28 34 41 16 30.5 32 24 48 18 25 25 8 25 30 30 31 18 26 39 6 30.5 23 43 10 2 23 18 21 20 34.5 17 42 35 4 74 9 41 26 47 20 19 33 22 25 39 32 ) #( 26 27 4 15 38 14 19 17 32 30 29 33 21 12 24 22 24 27 16 9 1 4 19 18 26 16 27 16 5 29 3 25 25 35 19 30 22 26 31 45 3 22 1 21 24 39 44 32 5 29 0.75 2 63 9 26 29 22 22 36 32 32 20 0.75 23 20 18 4 31 6 20 5 13 18 1 31 0.42 27 27 27 15 32 18 24 4 15 ) ) )
]

{ #category : 'private - data' }
MRViolinPlotSeabornExamples class >> titanicAgesByClass [
	"Answer the ages of the passengers of each class, First, Second and Third."

	^ self titanicAges collect: [ :each | each first , each last ]
]

{ #category : 'private - data' }
MRViolinPlotSeabornExamples class >> titanicAgesOfAlive: anIndex [
	"Answer the ages in each class of the passengers who died (1) or survived (2)."

	^ self titanicAges collect: [ :each | each at: anIndex ]
]

{ #category : 'data' }
MRViolinPlotSeabornExamples class >> titanicRows [
	"Answer the passengers whose age is known, as three columns of the same size: their ages, their classes ('First', 'Second', 'Third') and whether they survived ('no', 'yes')."

	| ages classes alive |
	ages := OrderedCollection new.
	classes := OrderedCollection new.
	alive := OrderedCollection new.
	#( 'no' 'yes' ) doWithIndex: [ :answer :aliveIndex |
		(self titanicAgesOfAlive: aliveIndex) doWithIndex: [ :someAges :classIndex |
			someAges do: [ :each |
				ages add: each.
				classes add: (#( 'First' 'Second' 'Third' ) at: classIndex).
				alive add: answer ] ] ].
	^ {
		  ages asArray.
		  classes asArray.
		  alive asArray }
]
