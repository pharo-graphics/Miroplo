"
I gather the strip and swarm plots of the seaborn documentation of `stripplot` and `swarmplot`, drawn with `MRStripPlot` on the ages of the Titanic passengers, the data of `MRViolinPlotSeabornExamples`.

## Examples

```
MRStripPlotSeabornExamples exampleTitanic.
MRStripPlotSeabornExamples exampleTitanicSwarms
```

## Design Rationale

- My `base…` methods carry `<baseExampleOf: #MRStripPlot>`, so that the Studio lists them with the base examples of `MRStripPlot`.
- The colors are the ones of seaborn's deep palette, and the hue of seaborn is one strip plot per group (`hueGroups`), mixed in the same strips or dodged.
- The ages are not copied: I read them from `MRViolinPlotSeabornExamples`; the strip over box plots reuses `MRBoxPlotSeabornExamples>>seabornStyled:color:`.
"
Class {
	#name : 'MRStripPlotSeabornExamples',
	#superclass : 'Object',
	#category : 'Miroplo-Strip',
	#package : 'Miroplo',
	#tag : 'Strip'
}

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicAgeByClass [
	"The ages of the Titanic passengers in each class, one point each: seaborn's stripplot(data=titanic, x='class', y='age')."

	<baseExampleOf: #MRStripPlot>
	^ self chartOf: { ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		   positionLabels: self classLabels;
		   color: MRViolinPlotSeabornExamples deepColors first;
		   yourself) }
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicDodged [
	"The passengers who died and who survived side by side in each class: seaborn's hue='alive', dodge=True."

	<baseExampleOf: #MRStripPlot>
	| groups |
	groups := self hueGroups.
	groups withIndexDo: [ :each :index | each dodgedAt: index among: groups size ].
	^ (self chartOf: groups)
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicHorizontal [
	"The same strips laid along the x axis, with a wider jitter: seaborn's stripplot(x='age', y='class', jitter=0.25)."

	<baseExampleOf: #MRStripPlot>
	^ (self chartOf: { ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		    positionLabels: self classLabels;
		    color: MRViolinPlotSeabornExamples deepColors first;
		    jitter: 0.25;
		    beHorizontal;
		    yourself) })
		  xLabel: 'age';
		  yLabel: 'class';
		  yourself
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicHue [
	"The ages in each class of the passengers who died and who survived, mixed in the same strips: seaborn's hue='alive'."

	<baseExampleOf: #MRStripPlot>
	^ (self chartOf: self hueGroups)
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicOverBoxes [
	"Small gray points over box plots without fliers, a frequent pairing in seaborn's documentation: the boxes summarize, the points show every passenger."

	<baseExampleOf: #MRStripPlot>
	| chart |
	chart := MRChart new.
	chart addPlotter: ((MRBoxPlotSeabornExamples
		  seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		  color: MRViolinPlotSeabornExamples deepColors first)
			 hideFliers;
			 positionLabels: self classLabels;
			 yourself).
	chart addPlotter: ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		 color: (Color gray: 0.2);
		 markerSize: 3;
		 alpha: 0.6;
		 yourself).
	^ chart
		  xLabel: 'class';
		  yLabel: 'age';
		  yourself
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicSwarm [
	"The ages in each class as a swarm, the points side by side without overlapping: seaborn's swarmplot(data=titanic, x='class', y='age', size=3)."

	<baseExampleOf: #MRStripPlot>
	^ self chartOf: { ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		   positionLabels: self classLabels;
		   color: MRViolinPlotSeabornExamples deepColors first;
		   markerSize: 3;
		   swarmed;
		   yourself) }
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicSwarmDodged [
	"The passengers who died and who survived in two swarms side by side in each class: seaborn's swarmplot with hue='alive', dodge=True."

	<baseExampleOf: #MRStripPlot>
	| groups |
	groups := self hueGroups.
	groups withIndexDo: [ :each :index |
		each
			dodgedAt: index among: groups size;
			markerSize: 3;
			swarmed ].
	^ (self chartOf: groups)
		  legend;
		  yourself
]

{ #category : 'base examples' }
MRStripPlotSeabornExamples class >> baseSeabornTitanicSwarmOverViolins [
	"A swarm of small white points over violins: seaborn's catplot(kind='violin') with a swarmplot on top, the violins summarizing and the points showing every passenger. The swarm is the first plotter, the one the Studio sets."

	<baseExampleOf: #MRStripPlot>
	| chart |
	chart := MRChart new.
	chart
		addPlotter: ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			 color: Color white;
			 edgeColor: (Color gray: 0.3);
			 lineWidth: 0.5;
			 markerSize: 3;
			 swarmed;
			 positionLabels: self classLabels;
			 yourself);
		addPlotter: ((MRViolinPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
			 widths: 0.8;
			 cut: 0;
			 hideExtrema;
			 hideInnerBox;
			 color: MRViolinPlotSeabornExamples deepColors first;
			 positionLabels: self classLabels;
			 yourself).
	^ chart
		  xLabel: 'class';
		  yLabel: 'age';
		  yourself
]

{ #category : 'private' }
MRStripPlotSeabornExamples class >> chartOf: someStripPlots [
	"Answer a chart of someStripPlots, with seaborn's axis titles."

	| chart |
	chart := MRChart new.
	someStripPlots do: [ :each | chart addPlotter: each ].
	^ chart
		  xLabel: 'class';
		  yLabel: 'age';
		  yourself
]

{ #category : 'private' }
MRStripPlotSeabornExamples class >> classLabels [

	^ #( 'First' 'Second' 'Third' )
]

{ #category : 'examples' }
MRStripPlotSeabornExamples class >> exampleTitanic [
	"Show the strips of the Titanic passengers: by class, dodged by survival, and over box plots."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 3.
	figure extent: 1400 @ 450.
	figure chartAtRow: 1 column: 1 put: self baseSeabornTitanicAgeByClass.
	figure chartAtRow: 1 column: 2 put: self baseSeabornTitanicDodged.
	figure chartAtRow: 1 column: 3 put: self baseSeabornTitanicOverBoxes.
	^ figure show: 'Strip plots of the Titanic passengers'
]

{ #category : 'examples' }
MRStripPlotSeabornExamples class >> exampleTitanicSwarms [
	"Show the swarms of the Titanic passengers: by class, dodged by survival, and over violins."

	<example>
	| figure |
	figure := MRFigure rows: 1 columns: 3.
	figure extent: 1400 @ 450.
	figure chartAtRow: 1 column: 1 put: self baseSeabornTitanicSwarm.
	figure chartAtRow: 1 column: 2 put: self baseSeabornTitanicSwarmDodged.
	figure chartAtRow: 1 column: 3 put: self baseSeabornTitanicSwarmOverViolins.
	^ figure show: 'Swarm plots of the Titanic passengers'
]

{ #category : 'private' }
MRStripPlotSeabornExamples class >> hueGroups [
	"Answer the strip plots of the passengers who died and who survived, in the colors of seaborn's deep palette, at the same positions."

	^ (1 to: 2) collect: [ :index |
		  (MRStripPlot values: (MRViolinPlotSeabornExamples titanicAgesOfAlive: index))
			  positionLabels: self classLabels;
			  color: (MRViolinPlotSeabornExamples deepColors at: index);
			  label: (#( 'no' 'yes' ) at: index);
			  yourself ]
]
