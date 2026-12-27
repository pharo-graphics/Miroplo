"
I am a pie chart: a polar chart showing no ticks, no grid and no frame, whose radius leaves room for the labels of its pies. I hold one or more `MRPiePlot`s.

## Examples

```
MRPieChart examplePieFeatures.
MRPieChart examplePieLabels.
MRPieChart exampleInteraction
```

## Design Rationale

- A pie is drawn by a plotter, `MRPiePlot`, and I am only the polar coordinates it draws in, as every chart (see `MRChart` and `MRAbstractPolarChart`). Matplotlib draws a pie in ordinary axes; the grammar of graphics draws it as a stacked bar in polar coordinates, which is what I am. So where the first wedge starts and the direction of the wedges are mine (`startAngle:`, `clockwise`), as for the other polar charts.
- I show nothing of the axes by default: the angles and the radii of a pie are read from its wedges and its texts.
- My radii go from 0 to a quarter more than the farthest wedge, so that a pie of radius 1 is shown between -1.25 and 1.25 as in matplotlib, and an exploded wedge or a shadow stays inside.
- My disk shrinks so that the labels of the pies stay inside me (`labelsAroundTheDisk`, `MRPieLabel>>maxRadiusIn:with:`).
- My plot area does not clip its children: the labels outside the pie are drawn entirely.

## Usage

1. `MRFigure>>rows:columns:chartClass:` creates me, or `MRPiePlot>>liveElement` when a pie is shown alone.
2. `addPlotter:` adds a pie, which takes the next colors of my palette, one per wedge.
3. `legend` shows the labels of the wedges.
"
Class {
	#name : 'MRPieChart',
	#superclass : 'MRAbstractPolarChart',
	#category : 'Miroplo-Pie',
	#package : 'Miroplo',
	#tag : 'Pie'
}

{ #category : 'examples' }
MRPieChart class >> exampleInteraction [
	"Interaction handlers on wedges: hovering a wedge pulls it out, clicking it writes its value in the title."

	<example>
	| plot chart |
	plot := MRPiePlot frogs.
	chart := self with: plot title: 'Click a wedge'.
	plot
		whenPatch: BlMouseEnterEvent do: [ :event :wedge |
			plot explode: ((1 to: plot values size) collect: [ :each |
				 each = wedge index
					 ifTrue: [ 0.1 ]
					 ifFalse: [ 0 ] ]) ];
		whenPatch: BlMouseLeaveEvent do: [ :event :wedge | plot explode: #(  ) ];
		whenPatch: BlClickEvent do: [ :event :wedge |
			chart title: ('{1}: {2} ({3})' format: {
				 wedge label.
				 wedge amount.
				 (MRTextFormatter printf: '%1.1f%%' with: wedge fraction * 100) }) ].
	^ chart show: 'Pie interaction'
]

{ #category : 'examples' }
MRPieChart class >> examplePieFeatures [
	"Show the features of pies: labels, percentages, colors, swapped labels and percentages, explode with shadow and start angle, small radius, and white edges."

	<example>
	^ self
		  showAll: {
			  self instanceLabels.
			  self instancePercentages.
			  self instanceColors.
			  self instanceSwapLabelsAndPercentages.
			  self instanceExplodeShadowRotate.
			  self instanceSmallRadius.
			  self instanceWhiteEdges }
		  title: 'Pie features'
]

{ #category : 'examples' }
MRPieChart class >> examplePieLabels [
	"Show the ways to label a pie with `MRPiePlot>>addLabels:`: labels inside, outside or rotated, absolute values, percentages, both, styled text, and several label sets on one pie."

	<example>
	^ self
		  showAll: {
			  self instanceLabelsInside.
			  self instanceLabelsOutside.
			  self instanceLabelsRotated.
			  self instanceAbsoluteValues.
			  self instanceFractions.
			  self instanceValuesAndFractions.
			  self instanceLabelsTextStyle.
			  self instanceSeveralLabelSets }
		  title: 'Pie labels'
]

{ #category : 'instances' }
MRPieChart class >> instanceAbsoluteValues [
	"Answer a pie showing the value of each wedge with one decimal."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: '{absval:.1f}';
			   yourself)
		  title: 'Absolute values'
]

{ #category : 'instances' }
MRPieChart class >> instanceColors [
	"Answer a pie with its labels and the wedge colors of the palette set2."

	<sampleInstance>
	^ self
		  with: (MRPiePlot frogs
			   colors: MRQualitativePalette set2 colors;
			   yourself)
		  title: 'Color slices'
]

{ #category : 'instances' }
MRPieChart class >> instanceExplodeShadowRotate [
	"Answer a pie whose second wedge is pulled out, with shadows, percentages, and the first wedge starting at the top."

	<sampleInstance>
	^ (self
		   with: (MRPiePlot frogs
			    explode: #( 0 0.1 0 0 );
			    percentFormat: '%1.1f%%';
			    showShadows;
			    yourself)
		   title: 'Explode, shadow, rotate')
		  startAngle: 90;
		  yourself
]

{ #category : 'instances' }
MRPieChart class >> instanceFractions [
	"Answer a pie showing the percentage of each wedge with one decimal, written by a format string."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: '{frac:.1%}';
			   yourself)
		  title: 'Percentages'
]

{ #category : 'instances' }
MRPieChart class >> instanceLabels [
	"Answer a pie with one label per wedge, given by `MRPiePlot>>labels:`."

	<sampleInstance>
	^ self with: MRPiePlot frogs title: 'Label slices'
]

{ #category : 'instances' }
MRPieChart class >> instanceLabelsInside [
	"Answer a pie with one label per wedge, added with `MRPiePlot>>addLabels:`."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: MRPiePlot spamLabels;
			   yourself)
		  title: 'Basic labels'
]

{ #category : 'instances' }
MRPieChart class >> instanceLabelsOutside [
	"Answer a pie with one label per wedge, outside it at 1.1 times the radius."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: MRPiePlot spamLabels distance: 1.1;
			   yourself)
		  title: 'Labels outside'
]

{ #category : 'instances' }
MRPieChart class >> instanceLabelsRotated [
	"Answer a pie whose labels are turned along their wedge."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: MRPiePlot spamLabels
			   distance: 0.6
			   rotate: true
			   textStyle: nil;
			   yourself)
		  title: 'Rotated labels'
]

{ #category : 'instances' }
MRPieChart class >> instanceLabelsTextStyle [
	"Answer a pie whose labels are written large and white."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: MRPiePlot spamLabels
			   distance: 0.6
			   rotate: false
			   textStyle: [ :text |
				   text
					   fontSize: 18;
					   foreground: Color white ];
			   yourself)
		  title: 'Font styling'
]

{ #category : 'instances' }
MRPieChart class >> instancePercentages [
	"Answer a pie with its labels and the percentage of each wedge with one decimal."

	<sampleInstance>
	^ self
		  with: (MRPiePlot frogs
			   percentFormat: '%1.1f%%';
			   yourself)
		  title: 'Auto-label slices'
]

{ #category : 'instances' }
MRPieChart class >> instanceSeveralLabelSets [
	"Answer a pie with three label sets: the names outside, the percentages at 0.7 and the values at 0.4 of the radius."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: MRPiePlot spamLabels distance: 1.1;
			   addLabels: '{frac:.1%}' distance: 0.7;
			   addLabels: '{absval:d}' distance: 0.4;
			   yourself)
		  title: 'Multiple label sets'
]

{ #category : 'instances' }
MRPieChart class >> instanceSmallRadius [
	"Answer a pie of half the radius of another one, with small percentages without decimals: the radius of a pie is in data units, so it shows next to another pie."

	<sampleInstance>
	| chart |
	chart := self
		         with: (MRPiePlot frogs
			          percentFormat: '%.0f%%';
			          textStyle: [ :text | text fontSize: 9 ];
			          radius: 0.5;
			          yourself)
		         title: 'Shrink pie'.
	chart addPlotter: ((MRPiePlot values: #( 1 ))
		 colors: { Color transparent };
		 yourself).
	^ chart
]

{ #category : 'instances' }
MRPieChart class >> instanceSwapLabelsAndPercentages [
	"Answer a pie with its percentages outside, at 1.25 times the radius, and its labels inside, at 0.6."

	<sampleInstance>
	^ self
		  with: (MRPiePlot frogs
			   percentFormat: '%1.1f%%';
			   percentDistance: 1.25;
			   labelDistance: 0.6;
			   yourself)
		  title: 'Swap labels and percents'
]

{ #category : 'instances' }
MRPieChart class >> instanceValuesAndFractions [
	"Answer a pie showing the value and, below it, the percentage of each wedge."

	<sampleInstance>
	^ self
		  with: (MRPiePlot spam
			   addLabels: '{absval:d}\n{frac:.1%}';
			   yourself)
		  title: 'Values and percentages'
]

{ #category : 'instances' }
MRPieChart class >> instanceWhiteEdges [
	"Answer a pie whose wedges are separated by a white outline 3 points wide."

	<sampleInstance>
	^ self
		  with: (MRPiePlot frogs
			   edgeColor: Color white;
			   lineWidth: 3;
			   yourself)
		  title: 'Wedge style'
]

{ #category : 'description' }
MRPieChart class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for pie charts. Not those of charts: a pie chart has no x and y axes."

	(aBuilder string: #title:)
		default: '';
		showing: #( 'Pets' );
		help: 'Write a title above the pie.'.
	(aBuilder boolean: #legend)
		option: true send: #legend;
		default: false;
		help: 'Show a legend with the label of each wedge.'.
	(aBuilder number: #startAngle:)
		default: 0;
		minimum: 0;
		maximum: 360;
		step: 15;
		showing: #( 90 );
		help: 'Set where the first wedge starts, in degrees, counterclockwise from the right: 90 starts at the top.'.
	(aBuilder choice: #direction)
		option: #counterclockwise send: #counterclockwise;
		option: #clockwise send: #clockwise;
		default: #counterclockwise;
		help: 'Put the wedges one after the other counterclockwise, or clockwise.'.
	(aBuilder color: #backgroundColor:)
		default: Color white;
		showing: { (Color r: 0.92 g: 0.92 b: 0.95) };
		help: 'Fill the disk of the pie with this color.'
]

{ #category : 'private - demo' }
MRPieChart class >> showAll: aCollectionOfCharts title: aString [
	"Show aCollectionOfCharts in a figure of four columns, in a window titled aString."

	| figure |
	figure := MRFigure rows: (aCollectionOfCharts size / 4) ceiling columns: 4.
	figure extent: 1200 @ (300 * (aCollectionOfCharts size / 4) ceiling).
	aCollectionOfCharts withIndexDo: [ :each :index | figure chartAtRow: index - 1 // 4 + 1 column: index - 1 \\ 4 + 1 put: each ].
	^ figure show: aString
]

{ #category : 'private - demo' }
MRPieChart class >> with: aPiePlot title: aString [
	"Answer a pie chart showing aPiePlot under aString."

	^ self new
		  addPlotter: aPiePlot;
		  title: aString;
		  yourself
]

{ #category : 'private - building' }
MRPieChart >> autoScale: anAxis [
	"Answer a full turn for the angles, and for the radii 0 to the farthest one my plotters reach, with a margin of a quarter: a pie of radius 1 is shown between -1.25 and 1.25, as in matplotlib."

	| values |
	anAxis = #x ifTrue: [ ^ super autoScale: anAxis ].
	values := self dataValuesOn: anAxis.
	values ifEmpty: [ ^ #( 0 1.25 ) ].
	^ {
		  0.
		  (values max * 1.25) }
]

{ #category : 'initialization' }
MRPieChart >> initialize [

	super initialize.
	plotArea clipChildren: false
]

{ #category : 'initialization' }
MRPieChart >> initializeSettings [

	super initializeSettings.
	showGrid := false.
	showsFrame := false.
	xTicksVisible := false.
	yTicksVisible := false
]

{ #category : 'layout' }
MRPieChart >> labelsAroundTheDisk [
	"Answer the texts of my plotters, measured: my disk leaves room for the labels of the pies (`MRPieLabel>>maxRadiusIn:with:`)."

	| labels |
	labels := plotArea annotations.
	labels do: [ :each | each measure: BlExtentMeasurementSpec unspecified ].
	^ labels
]
