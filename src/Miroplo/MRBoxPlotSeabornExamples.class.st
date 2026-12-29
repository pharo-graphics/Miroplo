"
I gather the box plots of the seaborn documentation of `boxplot`, drawn with `MRBoxPlot` on the ages of the Titanic passengers, the data of `MRViolinPlotSeabornExamples`.

## Examples

```
MRBoxPlotSeabornExamples exampleTitanicDodged.
MRBoxPlotSeabornExamples exampleTitanicNotched
```

## Design Rationale

- My `base…` methods carry `<baseExampleOf: #MRBoxPlot>`, so that the Studio lists them with the base examples of `MRBoxPlot`.
- `seabornStyled:color:` gives the boxes the look of seaborn: filled with a color of its deep palette, every line in dark gray, fliers as gray diamonds.
- The ages are not copied: I read them from `MRViolinPlotSeabornExamples`.
"
Class {
	#name : 'MRBoxPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Box',
	#package : 'Miroplo',
	#tag : 'Box'
}

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicAge [
	"The ages of the passengers, one horizontal box: seaborn's boxplot(x=titanic['age'])."

	<baseExampleOf: #MRBoxPlot>
	^ MRChart new
		  addPlotter: ((self
			    seabornStyled: (MRBoxPlot values: (MRViolinPlotSeabornExamples titanicAgesByClass flatCollect: [ :each | each ]))
			    color: MRViolinPlotSeabornExamples deepColors first)
				   beHorizontal;
				   widths: 0.8;
				   yourself);
		  xLabel: 'age';
		  hideYTicks;
		  yourself
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicAgeByClass [
	"The ages of the passengers of each class, horizontal boxes: seaborn's boxplot(data=titanic, x='age', y='class')."

	<baseExampleOf: #MRBoxPlot>
	^ MRChart new
		  addPlotter: ((self
			    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			    color: MRViolinPlotSeabornExamples deepColors first)
				   beHorizontal;
				   widths: 0.8;
				   positionLabels: self classLabels;
				   yourself);
		  xLabel: 'age';
		  yLabel: 'class';
		  yourself
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicDodged [
	"The ages in each class of the passengers who died and who survived, side by side: seaborn's hue='alive'."

	<baseExampleOf: #MRBoxPlot>
	| chart |
	chart := MRChart new.
	(MRBoxPlot
		 groups: {
			 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1).
			 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) }
		 labels: self classLabels) withIndexDo: [ :boxes :index |
			chart addPlotter: ((self seabornStyled: boxes color: (MRViolinPlotSeabornExamples deepColors at: index))
				 label: (#( 'no' 'yes' ) at: index);
				 yourself) ].
	^ chart
		  xLabel: 'class';
		  yLabel: 'age';
		  legend;
		  yourself
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicExtrema [
	"The ages of each class, narrower boxes whose whiskers reach the extrema: seaborn's whis=(0, 100), width=.5."

	<baseExampleOf: #MRBoxPlot>
	^ MRChart new
		  addPlotter: ((self
			    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			    color: MRViolinPlotSeabornExamples deepColors first)
				   whiskersAtExtrema;
				   widths: 0.5;
				   positionLabels: self classLabels;
				   yourself);
		  xLabel: 'class';
		  yLabel: 'age';
		  yourself
]

{ #category : 'base examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicLetterValues [
	"The ages of the passengers of each class as letter-value boxes: seaborn's boxenplot(data=titanic, x='class', y='age')."

	<baseExampleOf: #MRBoxPlot>
	^ MRChart new
		  addPlotter: ((self
			    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			    color: MRViolinPlotSeabornExamples deepColors first)
				   showLetterValues;
				   widths: 0.8;
				   positionLabels: self classLabels;
				   yourself);
		  xLabel: 'class';
		  yLabel: 'age';
		  yourself
]

{ #category : 'base examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicLetterValuesDodged [
	"The ages in each class of the passengers who died and who survived, as letter-value boxes side by side, three letter values each: seaborn's boxenplot(data=titanic, x='class', y='age', hue='alive', k_depth=3)."

	<baseExampleOf: #MRBoxPlot>
	| chart |
	chart := MRChart new.
	(MRBoxPlot
		 groups: {
			 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1).
			 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) }
		 labels: self classLabels) withIndexDo: [ :boxes :index |
			chart addPlotter: ((self seabornStyled: boxes color: (MRViolinPlotSeabornExamples deepColors at: index))
				 showLetterValues;
				 letterValueDepth: 3;
				 label: (#( 'no' 'yes' ) at: index);
				 yourself) ].
	^ chart
		  xLabel: 'class';
		  yLabel: 'age';
		  legend;
		  yourself
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicNotched [
	"The ages of each class in notched boxes without caps, crosses as fliers and thick red medians: seaborn's notch=True, showcaps=False, flierprops, medianprops."

	<baseExampleOf: #MRBoxPlot>
	^ MRChart new
		  addPlotter: ((self
			    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			    color: ((Color r: 0.3 g: 0.5 b: 0.7) alpha: 0.5))
				   beHorizontal;
				   widths: 0.8;
				   showNotches;
				   hideCaps;
				   flierMarker: MRMarker cross;
				   medianColor: Color red;
				   positionLabels: self classLabels;
				   yourself);
		  xLabel: 'age';
		  yLabel: 'class';
		  yourself
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> baseSeabornTitanicOutlines [
	"The same groups drawn as outlines in the colors of the groups: seaborn's fill=False."

	<baseExampleOf: #MRBoxPlot>
	| chart |
	chart := MRChart new.
	(MRBoxPlot
		 groups: {
			 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1).
			 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) }
		 labels: self classLabels) withIndexDo: [ :boxes :index |
			| color |
			color := MRViolinPlotSeabornExamples deepColors at: index.
			chart addPlotter: (boxes
				 displayedAsOutlines;
				 color: color;
				 medianColor: color;
				 flierColor: color;
				 lineWidth: 1.25;
				 label: (#( 'no' 'yes' ) at: index);
				 yourself) ].
	^ chart
		  xLabel: 'class';
		  yLabel: 'age';
		  legend;
		  yourself
]

{ #category : 'private - demo' }
MRBoxPlotSeabornExamples class >> classLabels [

	^ #( 'First' 'Second' 'Third' )
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> exampleTitanicDodged [

	<example>
	^ self figureOf: self baseSeabornTitanicDodged
]

{ #category : 'examples' }
MRBoxPlotSeabornExamples class >> exampleTitanicNotched [

	<example>
	^ self figureOf: self baseSeabornTitanicNotched
]

{ #category : 'private - demo' }
MRBoxPlotSeabornExamples class >> figureOf: aChart [

	| figure |
	figure := MRFigure new.
	figure chartAtRow: 1 column: 1 put: aChart.
	^ figure
]

{ #category : 'private - demo' }
MRBoxPlotSeabornExamples class >> seabornStyled: aBoxPlot color: aColor [
	"Answer aBoxPlot drawn as seaborn draws boxes: filled with aColor, the lines and fliers in dark gray, the fliers as diamonds."

	| gray |
	gray := Color gray: 0.26.
	^ aBoxPlot
		  displayedAsAreas;
		  faceColor: aColor;
		  edgeColor: gray;
		  medianColor: gray;
		  flierColor: gray;
		  flierFaceColor: gray;
		  flierMarker: MRMarker diamond;
		  flierSize: 5;
		  lineWidth: 1.25;
		  yourself
]
