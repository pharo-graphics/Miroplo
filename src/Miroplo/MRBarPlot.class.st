"
I am a bar plot: for each category or position, a group of bars, one per series (`MRBarSeries`). Each bar is a rectangle (`MRRectanglePatch`) standing on its base at the position of its group and as long as its height on the value axis. A plot of one series is a group of one bar per position.

## Examples

```
MRBarPlot examplePlotType.
MRBarPlot exampleBarColors.
MRBarPlot exampleGrouped.
MRBarPlot exampleStacked.
MRBarPlot exampleHorizontal.
MRBarPlot exampleInteraction
```

`MRBarPlotExamples` shows the whole API in complete scripts.

## Design Rationale

- Marimekko charts and mosaic plots are not classes of their own: `normalized` draws each bar as its share of its group (`absolute` is the default), `proportionalWidths` makes each group as wide as its share of the total, the groups side by side from 0 to 1 (`equalWidths` is the default); stacked, both make a Marimekko chart (`baseMarimekkoMarkets`), and `MRBarPlot class>>mosaicOf:hue:` a mosaic plot of counts.
- Seaborn's countplot is not a class of its own: `MRBarPlot class>>countsOf:` and `countsOf:hue:` count the rows of each label (and hue label) and answer an ordinary bar plot, keeping one bar vocabulary.
- I lay out my series myself, so that the user never shifts bars by hand: grouped (`beGrouped`, the default), the bars of a group share its `width:` side by side, in the order of the series, and the group is centered on its position; stacked (`beStacked`), each bar starts on the end of the bars of the previous series of the same sign, so that positive values go up from the bottom and negative ones down (Plotly's relative bar mode), in a column as wide as a bar of a group, so that switching between the two keeps the bars as wide, centered on its position.
- `MRBarPlot class>>categories:` and `MRBarPlot class>>positions:` say how the groups are placed: categories at 0, 1, 2… and named on the position axis (any objects, numbers too), positions at their numbers, the chart choosing the ticks. `tickLabel:` names the groups at their positions instead.
- `MRBarPlot class>>table:` builds me from rows of data, as a user gives them: a header row, then a category and one value per series in each row. `table` answers my data in that form, so the studio can show the data of an example for the user to edit.
- What describes a measure belongs to its series (heights, label, colors, outline); what describes the layout belongs to me (`width:` for a group or `barWidth:` for a bar, `barGap:`, `showValues` and `valueFormat:` for the labels of the bars, `bottom:`, `align:`, `log:`, `beHorizontal` / `beVertical`). Hence my `label:` is not used: the legend has an entry per series.
- My vocabulary does not depend on my orientation: the position axis holds the groups, the value axis the heights; `beHorizontal` swaps the two axes once, in `oriented:`.
- `MRBarPlot class>>barXValues:heightValues:`, `MRBarPlot class>>barhYValues:widthValues:` and `xValues:heightValues:` are shortcuts for one series, as matplotlib `bar(x, height)`: strings are categories, numbers positions, and a single value is given to every bar.
- The bottoms of the bars of my first series are sticky on the value axis: autoscaling adds no margin below them.

## Usage

1. My class creates me with my groups (`categories:` or `positions:`), `addSeries:heightValues:` adds each series and answers it, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette per series (`colorCount`).
2. My chart reads my `stickyValuesOn:` (the bottoms), `managedTicksOn:` (categories or tick labels) and `logAxes` (the value axis when `log:` is true).

- Each bar knows its series (`dataset`), its group (`bin`) and its height (`amount`), so that a handler given to `whenPatch:do:` can tell them apart.
- I am mutable: each setter, mine or of a series, rebuilds my bars.

## Implementation Notes

- Not supported yet: error bars (xerr, yerr, ecolor, capsize), hatches, bar labels.

## Invariants and Assumptions

- Each series has one height per category or position; `addSeries:heightValues:` checks it.
- `xValues:heightValues:` changes my only series: it raises an error when I have several.
"
Class {
	#name : 'MRBarPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'width',
		'bottom',
		'align',
		'tickLabel',
		'log',
		'positions',
		'categories',
		'xValues',
		'series',
		'stacked',
		'barGap',
		'widthIsPerBar',
		'valuesShown',
		'valueFormat',
		'isHorizontal',
		'isNormalized',
		'hasProportionalWidths',
		'groupFractions'
	],
	#category : 'Miroplo-Bar',
	#package : 'Miroplo',
	#tag : 'Bar'
}

{ #category : 'instance creation' }
MRBarPlot class >> barXValues: aCollectionOrValue heightValues: aCollectionOrNumber [
	"Answer vertical bars of a single series, as matplotlib bar(x, height): see `MRBarPlot>>xValues:heightValues:`."

	^ self new
		  xValues: aCollectionOrValue heightValues: aCollectionOrNumber;
		  yourself
]

{ #category : 'instance creation' }
MRBarPlot class >> barhYValues: aCollectionOrValue widthValues: aCollectionOrNumber [
	"Answer horizontal bars of a single series, as matplotlib barh(y, width): the bars are at the positions aCollectionOrValue on the y axis and aCollectionOrNumber long."

	^ self new
		  beHorizontal;
		  xValues: aCollectionOrValue heightValues: aCollectionOrNumber;
		  yourself
]

{ #category : 'base examples' }
MRBarPlot class >> baseFruitSupply [
	"The supply of four fruits, one series."

	<baseExample>
	| bars |
	bars := MRBarPlot categories: #( 'apple' 'blueberry' 'cherry' 'orange' ).
	bars addSeries: 'supply' heightValues: #( 40 100 30 55 ).
	^ bars
]

{ #category : 'base examples' }
MRBarPlot class >> baseMarimekkoMarkets [
	"The sales of four markets and the shares of three products in each: each column as wide as the share of its market, its segments the shares of the products (a Marimekko chart, after Plotly's)."

	<baseExample>
	| bars |
	bars := MRBarPlot categories: #( 'North' 'South' 'East' 'West' ).
	bars
		addSeries: 'Phones' heightValues: #( 50 80 30 20 );
		addSeries: 'Laptops' heightValues: #( 40 20 50 10 );
		addSeries: 'Tablets' heightValues: #( 10 20 40 10 ).
	^ bars
		  beStacked;
		  normalized;
		  proportionalWidths;
		  showValues;
		  yourself
]

{ #category : 'base examples' }
MRBarPlot class >> baseNormalizedPenguinMasses [
	"The penguins of each species below and above their average body mass, as shares of the species: a 100% stacked bar chart."

	<baseExample>
	^ self basePenguinMasses
		  beStacked;
		  normalized;
		  yourself
]

{ #category : 'base examples' }
MRBarPlot class >> basePenguinAttributes [
	"Three measures of three penguin species, in millimeters."

	<baseExample>
	| bars |
	bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Bill Depth' heightValues: #( 18.35 18.43 14.98 );
		addSeries: 'Bill Length' heightValues: #( 38.79 48.83 47.50 );
		addSeries: 'Flipper Length' heightValues: #( 189.95 195.82 217.19 ).
	^ bars
]

{ #category : 'base examples' }
MRBarPlot class >> basePenguinMasses [
	"The penguins of each species below and above their average body mass."

	<baseExample>
	| bars |
	bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Below' heightValues: #( 70 31 58 );
		addSeries: 'Above' heightValues: #( 82 37 66 ).
	^ bars
]

{ #category : 'base examples' }
MRBarPlot class >> baseSeabornTitanicClasses [
	"The Titanic passengers whose age is known, counted per class: seaborn's countplot(titanic, x='class')."

	<baseExample>
	^ self countsOf: MRViolinPlotSeabornExamples titanicRows second
]

{ #category : 'base examples' }
MRBarPlot class >> baseSeabornTitanicCounts [
	"The Titanic passengers whose age is known, counted per class, of those who died and those who survived: seaborn's countplot(titanic, x='class', hue='alive')."

	<baseExample>
	| rows |
	rows := MRViolinPlotSeabornExamples titanicRows.
	^ self countsOf: rows second hue: rows third
]

{ #category : 'base examples' }
MRBarPlot class >> baseSeabornTitanicMosaic [
	"The Titanic passengers whose age is known: each class as wide as its share of them, split into those who died and who survived (a mosaic plot)."

	<baseExample>
	| rows |
	rows := MRViolinPlotSeabornExamples titanicRows.
	^ self mosaicOf: rows second hue: rows third
]

{ #category : 'instance creation' }
MRBarPlot class >> categories: aCollection [
	"Answer a bar plot of one group per element of aCollection, placed at 0, 1, 2... and named by it on the position axis. Add its series with addSeries:heightValues:."

	^ self new
		  initializeCategories: aCollection;
		  yourself
]

{ #category : 'private - table' }
MRBarPlot class >> checkTable: aCollectionOfRows [
	"Raise an error unless aCollectionOfRows is a table that table: accepts."

	| width |
	((self isRow: aCollectionOfRows) and: [ aCollectionOfRows allSatisfy: [ :each | self isRow: each ] ]) ifFalse: [
		self error: 'A table is an array of rows, each an array' ].
	aCollectionOfRows size < 2 ifTrue: [ self error: 'A table needs a header row and at least one data row' ].
	width := aCollectionOfRows first size.
	width < 2 ifTrue: [ self error: 'A table needs a column of values after its categories' ].
	aCollectionOfRows withIndexDo: [ :row :rowIndex |
		row size = width ifFalse: [
			self error: ('Row {1} has {2} cells, the header has {3}' format: {
				 rowIndex.
				 row size.
				 width }) ].
		rowIndex > 1 ifTrue: [
			2 to: width do: [ :column |
				(row at: column) isNumber ifFalse: [
					self error: ('Row {1}, column {2} is not a number' format: {
						 rowIndex.
						 column }) ] ] ] ]
]

{ #category : 'instance creation' }
MRBarPlot class >> countsOf: someLabels [
	"Answer a bar plot counting someLabels: one bar per distinct label, in the order of their first occurrence, as high as the number of times it occurs (seaborn's countplot)."

	^ self countsOf: someLabels hue: (Array new: someLabels size withAll: '')
]

{ #category : 'instance creation' }
MRBarPlot class >> countsOf: someLabels hue: otherLabels [
	"Answer a bar plot counting the pairs of someLabels and otherLabels, one per row: one group per distinct label of someLabels, one series per distinct label of otherLabels, each in the order of their first occurrence (seaborn's countplot with hue)."

	| categories hues bars |
	someLabels size = otherLabels size ifFalse: [ self error: 'The labels and the hue labels must be as many' ].
	categories := someLabels asOrderedCollection removeDuplicates asArray.
	hues := otherLabels asOrderedCollection removeDuplicates asArray.
	bars := self categories: categories.
	hues do: [ :hue |
		bars addSeries: hue heightValues: (categories collect: [ :category |
			 (1 to: someLabels size) count: [ :index | (someLabels at: index) = category and: [ (otherLabels at: index) = hue ] ] ]) ].
	^ bars
]

{ #category : 'examples' }
MRBarPlot class >> exampleBarColors [
	"Reproduce the gallery 'Bar color demo': one color and one legend label per bar."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceBarColors.
	chart
		title: 'Fruit supply by kind and color';
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'bar Colors'
]

{ #category : 'examples' }
MRBarPlot class >> exampleGrouped [
	"Reproduce the gallery 'Grouped bar chart with labels', without the bar labels: three groups of three bars."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instancePenguinAttributes.
	chart
		title: 'Penguin attributes by species';
		yLimits: #( 0 250 );
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'barchart'
]

{ #category : 'examples' }
MRBarPlot class >> exampleHorizontal [
	"Reproduce the gallery 'Horizontal bar chart', without the error bars."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceHorizontalBars.
	chart title: 'How fast do you want to go today?'.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'barh'
]

{ #category : 'examples' }
MRBarPlot class >> exampleInteraction [
	"Interaction handlers on bars: hover a bar to highlight it, click it to see its category and height."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instanceInteractiveBars.
	chart title: 'Click a bar'.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'Bar interaction'
]

{ #category : 'examples' }
MRBarPlot class >> examplePlotType [
	"Reproduce the plot type bar(x, height), with the ticks the chart chooses under the bars."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instancePlotType.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'bar(x, height)'
]

{ #category : 'examples' }
MRBarPlot class >> exampleStacked [
	"Reproduce the gallery 'Stacked bar chart': the bars of the second series on the ones of the first."

	<example>
	| figure chart |
	figure := MRFigure new.
	chart := MRChart new.
	chart addPlotter: self instancePenguinMasses.
	chart
		title: 'Number of penguins with above average body mass';
		legend.
	figure chartAtRow: 1 column: 1 put: chart.
	^ figure show: 'bar_stacked'
]

{ #category : 'instances' }
MRBarPlot class >> instanceBarColors [
	"Gallery: Bar color demo (bar_colors): categories, one color and one legend label per bar; the underscore hides the second red label from the legend."

	<sampleInstance>
	| bars |
	bars := self barXValues: #( 'apple' 'blueberry' 'cherry' 'orange' ) heightValues: #( 40 100 30 55 ).
	bars series first
		labels: #( 'red' 'blue' '_red' 'orange' );
		colors: (#( 1 2 1 5 ) collect: [ :each | MRQualitativePalette set1 colorAt: each ]).
	^ bars
]

{ #category : 'instances' }
MRBarPlot class >> instanceHorizontalBars [
	"Gallery: Horizontal bar chart (barh), without the error bars: the names label the ticks of the y axis, from top to bottom."

	<sampleInstance>
	| random people |
	random := Random seed: 19680801.
	people := #( 'Tom' 'Dick' 'Harry' 'Slim' 'Jim' ).
	^ (self barhYValues: #( 4 3 2 1 0 ) widthValues: (people collect: [ :each | 3 + (10 * random next) ]))
		  tickLabel: people;
		  yourself
]

{ #category : 'instances' }
MRBarPlot class >> instanceInteractiveBars [
	"Answer three bars of fruits to add to a chart: hovering a bar highlights it, clicking it shows its category and height in the title of the chart."

	<sampleInstance>
	^ self instanceThreeBars
		  whenPatch: BlMouseEnterEvent do: [ :event :bar | bar background: (bar plotter chart palette colorAt: 2) ];
		  whenPatch: BlMouseLeaveEvent do: [ :event :bar | bar background: (bar plotter chart palette colorAt: 1) ];
		  whenPatch: BlClickEvent do: [ :event :bar |
			  bar plotter chart title: ('{1}: {2}' format: {
					   (bar plotter xValues at: bar bin).
					   bar amount }) ];
		  yourself
]

{ #category : 'instances' }
MRBarPlot class >> instancePenguinAttributes [
	"Gallery: Grouped bar chart with labels (barchart), without the bar labels: three measures of three penguin species, side by side."

	<sampleInstance>
	| bars |
	bars := self categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Bill Depth' heightValues: #( 18.35 18.43 14.98 );
		addSeries: 'Bill Length' heightValues: #( 38.79 48.83 47.50 );
		addSeries: 'Flipper Length' heightValues: #( 189.95 195.82 217.19 ).
	^ bars
]

{ #category : 'instances' }
MRBarPlot class >> instancePenguinMasses [
	"Gallery: Stacked bar chart (bar_stacked): the penguins of each species below and above their average body mass, one on the other, in columns half a unit wide as in the gallery."

	<sampleInstance>
	| bars |
	bars := self categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
	bars
		addSeries: 'Below' heightValues: #( 70 31 58 );
		addSeries: 'Above' heightValues: #( 82 37 66 );
		barWidth: 0.5;
		beStacked.
	^ bars
]

{ #category : 'instances' }
MRBarPlot class >> instancePlotType [
	"Plot types: bar(x, height), eight bars one unit wide outlined in white."

	<sampleInstance>
	| bars |
	bars := self barXValues: ((0 to: 7) collect: [ :each | each + 0.5 ]) heightValues: #( 4.8 5.5 3.5 4.6 6.5 6.6 2.6 3.0 ).
	bars width: 1.
	bars series first
		edgeColor: ((MRSequentialPalette greys: 9) colorAt: 1);
		lineWidth: 0.7.
	^ bars
]

{ #category : 'instances' }
MRBarPlot class >> instanceThreeBars [
	"Answer three bars of fruits."

	<sampleInstance>
	^ self barXValues: #( 'apple' 'blueberry' 'cherry' ) heightValues: #( 40 100 30 )
]

{ #category : 'private - table' }
MRBarPlot class >> isRow: anObject [

	^ anObject isCollection and: [ anObject isString not ]
]

{ #category : 'instance creation' }
MRBarPlot class >> mosaicOf: someLabels hue: otherLabels [
	"Answer a mosaic plot of the pairs of someLabels and otherLabels, one per row: one column per distinct label of someLabels, as wide as its share of the rows, split by the shares of the labels of otherLabels in it (countsOf:hue: stacked, normalized, with proportional widths)."

	^ (self countsOf: someLabels hue: otherLabels)
		  beStacked;
		  normalized;
		  proportionalWidths;
		  yourself
]

{ #category : 'description' }
MRBarPlot class >> parametersOn: aBuilder [

	(aBuilder choice: #arrangement)
		option: #grouped send: #beGrouped;
		option: #stacked send: #beStacked;
		default: #grouped;
		baseExample: self class >> #basePenguinMasses;
		help: 'Put the series side by side in each group, or on top of each other.'.
	(aBuilder choice: #heights)
		option: #absolute send: #absolute;
		option: #normalized send: #normalized;
		default: #absolute;
		baseExample: self class >> #baseNormalizedPenguinMasses;
		help: 'Draw the bars as high as their values, or as shares of their group (100% stacked).'.
	(aBuilder choice: #groupWidths)
		option: #equal send: #equalWidths;
		option: #proportional send: #proportionalWidths;
		default: #equal;
		baseExample: self class >> #baseMarimekkoMarkets;
		help: 'Give every group the same width, or a width proportional to its total (Marimekko, mosaic).'.
	(aBuilder choice: #orientation)
		option: #vertical send: #beVertical;
		option: #horizontal send: #beHorizontal;
		default: #vertical;
		help: 'Stand the bars up, or lay them along the x axis with the groups on the y axis.'.
	(aBuilder number: #width:)
		default: 0.8;
		minimum: 0;
		step: 0.1;
		showing: #( 0.4 0.8 1 ).
	(aBuilder number: #barGap:)
		default: 0;
		minimum: 0;
		maximum: 0.9;
		step: 0.1;
		showing: #( 0 0.1 0.3 );
		baseExample: self class >> #basePenguinAttributes.
	(aBuilder boolean: #valuesShown)
		label: 'Values';
		option: true send: #showValues;
		option: false send: #hideValues;
		default: false;
		help: 'Write the value of each bar after its end, or in its middle when stacked.'.
	(aBuilder choice: #align:)
		choices: #( #center #edge );
		default: #center.
	(aBuilder boolean: #log:) default: false.
	super parametersOn: aBuilder
]

{ #category : 'description' }
MRBarPlot class >> partsSelector [
	"Answer the message answering my described parts, each with its own parameters."

	^ #series
]

{ #category : 'instance creation' }
MRBarPlot class >> positions: aCollectionOfNumbers [
	"Answer a bar plot of one group at each number of aCollectionOfNumbers on the position axis. Add its series with addSeries:heightValues:."

	^ self new
		  initializePositions: aCollectionOfNumbers;
		  yourself
]

{ #category : 'testing' }
MRBarPlot class >> readsTables [
	"Answer true: I can be created from a table of the user's data (see table:), so the chart editor offers me."

	^ true
]

{ #category : 'instance creation' }
MRBarPlot class >> table: aCollectionOfRows [
	"Answer a bar plot of a table: a header row naming the columns, then one row per category, holding the category then one value per column. Each column after the first is a series named by its header."

	| rows bars |
	self checkTable: aCollectionOfRows.
	rows := aCollectionOfRows allButFirst.
	bars := self categories: (rows collect: [ :each | each first ]).
	2 to: aCollectionOfRows first size do: [ :column |
	bars addSeries: (aCollectionOfRows first at: column) heightValues: (rows collect: [ :each | each at: column ]) ].
	^ bars
]

{ #category : 'configuring' }
MRBarPlot >> absolute [
	"Draw the bars as high as their values, the default."

	isNormalized := false.
	self refresh
]

{ #category : 'accessing - data' }
MRBarPlot >> addSeries: aString heightValues: aCollectionOfNumbers [
	"Add a series named aString, with one height per category or position, and answer it (an `MRBarSeries`), to style it. Each series takes one bar of each group."

	| newSeries |
	aCollectionOfNumbers size = self barCount ifFalse: [
		^ self error: ('{1} heights for {2} bars' format: {
				   aCollectionOfNumbers size.
				   self barCount }) ].
	newSeries := MRBarSeries plot: self label: aString heights: aCollectionOfNumbers.
	series add: newSeries.
	self refresh.
	^ newSeries
]

{ #category : 'accessing - options' }
MRBarPlot >> align [

	^ align
]

{ #category : 'accessing - options' }
MRBarPlot >> align: aSymbol [
	"Set how the groups stand on their positions: #center (the default) or #edge (their left edge, or bottom edge when horizontal, at their positions)."

	(#( #center #edge ) includes: aSymbol) ifFalse: [ ^ self error: 'Unknown align: ' , aSymbol printString ].
	align := aSymbol.
	self refresh
]

{ #category : 'accessing' }
MRBarPlot >> annotations [
	"Answer the label of each of my bars when my values are shown."

	valuesShown ifFalse: [ ^ #(  ) ].
	^ self patches collect: [ :each | self newLabelOn: each ]
]

{ #category : 'private - computing' }
MRBarPlot >> barCount [
	"Answer the number of bars of each series: one per category or position."

	^ xValues size
]

{ #category : 'private - computing' }
MRBarPlot >> barEnds [
	"Answer the bottom -> end of each of my bars on my value axis."

	^ series flatCollect: [ :each |
		  (1 to: positions size) collect: [ :index |
			  (self bottomAt: index) -> ((self bottomAt: index) + (self heightOf: each at: index)) ] ]
]

{ #category : 'accessing - options' }
MRBarPlot >> barGap: aNumber [
	"Leave this fraction of the slot of each bar empty, half on each side, so that the bars of a group do not touch (0 by default). The groups keep their width: see width: for the space between them."

	(aNumber >= 0 and: [ aNumber < 1 ]) ifFalse: [ ^ self error: 'The bar gap is a fraction of a slot, from 0 to less than 1' ].
	barGap := aNumber.
	self refresh
]

{ #category : 'private - patches' }
MRBarPlot >> barStartOf: aSeriesIndex at: anIndex [
	"Answer where the bar of the series at aSeriesIndex starts in the group at anIndex: in its slot, after half the bar gap."

	| slot |
	slot := self slotAt: anIndex.
	^ (self groupStartAt: anIndex) + (slot * (aSeriesIndex - 1)) + (slot * barGap / 2)
]

{ #category : 'accessing - options' }
MRBarPlot >> barWidth: aNumberOrCollection [
	"Set the width of each bar along the position axis, one for all or one per group: grouped, a group is as wide as its bars side by side; stacked, it is the width of the column. It stays the same when series are added. width: sets the width of the groups instead; the last one sent wins."

	width := aNumberOrCollection.
	widthIsPerBar := true.
	self refresh
]

{ #category : 'private - computing' }
MRBarPlot >> baseOfSeries: aSeriesIndex at: anIndex [
	"Answer where the bar of the series at aSeriesIndex starts on the value axis: my bottom, plus, when stacked, the heights of the previous series of the same sign, so that positive values go up from the bottom and negative ones down."

	| height below |
	stacked ifFalse: [ ^ self bottomAt: anIndex ].
	height := self heightOf: (series at: aSeriesIndex) at: anIndex.
	below := (series first: aSeriesIndex - 1)
		         collect: [ :each | self heightOf: each at: anIndex ]
		         thenSelect: [ :each | each negative = height negative ].
	^ below inject: (self bottomAt: anIndex) into: [ :sum :each | sum + each ]
]

{ #category : 'options' }
MRBarPlot >> beGrouped [
	"Put the bars of a group side by side, sharing its width (the default)."

	stacked := false.
	self refresh
]

{ #category : 'options' }
MRBarPlot >> beHorizontal [
	"Place my groups along the y axis and let my bars grow to the right."

	isHorizontal := true.
	self refresh
]

{ #category : 'options' }
MRBarPlot >> beStacked [
	"Put the bars of each series on the ones of the previous series of the same sign: positive values go up from the bottom, negative ones down (Plotly's relative bar mode). A column is as wide as a bar of a group: see barWidth:."

	stacked := true.
	self refresh
]

{ #category : 'options' }
MRBarPlot >> beVertical [
	"Place my groups along the x axis and let my bars grow upwards (the default)."

	isHorizontal := false.
	self refresh
]

{ #category : 'accessing - options' }
MRBarPlot >> bottom [

	^ bottom
]

{ #category : 'accessing - options' }
MRBarPlot >> bottom: aNumberOrCollection [
	"Set where the bars of my first series start on the value axis (0 by default), one for all or one per group; stacked series start on the top of the previous ones."

	bottom := aNumberOrCollection.
	self refresh
]

{ #category : 'private - patches' }
MRBarPlot >> bottomAt: anIndex [

	^ self setting: bottom at: anIndex
]

{ #category : 'accessing - results' }
MRBarPlot >> categories [
	"Answer the distinct categories of x in order of appearance, the first at position 0, or nil when x holds numbers."

	^ categories
]

{ #category : 'private - computing' }
MRBarPlot >> categoriesOf: aCollection [
	"Answer the distinct strings of aCollection in order of appearance, or nil when it holds numbers."

	(aCollection allSatisfy: [ :each | each isNumber ]) ifTrue: [ ^ nil ].
	(aCollection allSatisfy: [ :each | each isString ]) ifFalse: [ ^ self error: 'x mixes numbers and categories' ].
	^ (aCollection asOrderedCollection
		   removeDuplicates;
		   yourself) asArray
]

{ #category : 'private - values' }
MRBarPlot >> colorContrastingWith: aColor [
	"Answer white on a dark bar, black on a light one."

	^ aColor luminance < 0.5
		  ifTrue: [ Color white ]
		  ifFalse: [ Color black ]
]

{ #category : 'axes' }
MRBarPlot >> colorCount [
	"Answer one color of the palette per series."

	^ series size max: 1
]

{ #category : 'private - patches' }
MRBarPlot >> columnStartAt: anIndex [
	"Answer where the stacked column at anIndex starts: half its thickness before its position, or at its position with align: #edge."

	align = #center ifFalse: [ ^ positions at: anIndex ].
	^ (positions at: anIndex) - ((self thicknessAt: anIndex) / 2)
]

{ #category : 'private - computing' }
MRBarPlot >> compute [
	"Place each category or position: categories take the positions 0, 1, 2... in their order; with proportional widths, the groups lie side by side from 0 to 1, each centered on its middle."

	| start grand |
	positions := categories ifNil: [ xValues ] ifNotNil: [ xValues collect: [ :each | (categories indexOf: each) - 1 ] ].
	hasProportionalWidths ifFalse: [ ^ self ].
	grand := (1 to: positions size) inject: 0 into: [ :sum :each | sum + (self totalAt: each) ].
	groupFractions := (1 to: positions size) collect: [ :each |
		                  grand isZero
			                  ifTrue: [ 1 / positions size ]
			                  ifFalse: [ (self totalAt: each) / grand ] ].
	start := 0.
	positions := groupFractions collect: [ :each |
		             | middle |
		             middle := start + (each / 2).
		             start := start + each.
		             middle ]
]

{ #category : 'private - computing' }
MRBarPlot >> countOf: aCollectionOrValue and: aCollectionOrNumber [
	"Answer the number of bars of xValues:heightValues:: the size of the collections, 1 when both are single values."

	((self isMany: aCollectionOrValue) and: [ (self isMany: aCollectionOrNumber) and: [ aCollectionOrValue size ~= aCollectionOrNumber size ] ]) ifTrue: [
		^ self error: ('x and height have different sizes: {1} and {2}' format: {
				   aCollectionOrValue size.
				   aCollectionOrNumber size }) ].
	(self isMany: aCollectionOrValue) ifTrue: [ ^ aCollectionOrValue size ].
	(self isMany: aCollectionOrNumber) ifTrue: [ ^ aCollectionOrNumber size ].
	^ 1
]

{ #category : 'description' }
MRBarPlot >> describedParts [
	"Answer my series, each with parameters of its own."

	^ series
]

{ #category : 'configuring' }
MRBarPlot >> equalWidths [
	"Give every group the same width, the default."

	hasProportionalWidths := false.
	self refresh
]

{ #category : 'testing' }
MRBarPlot >> fillsPlotArea [
	"Answer true when my stacked bars are normalized: they reach the top of the plot area."

	^ isNormalized and: [ self isStacked ]
]

{ #category : 'private - patches' }
MRBarPlot >> groupStartAt: anIndex [
	"Answer where the group at anIndex starts on the position axis: half its width before its position, or at its position with align: #edge."

	align = #center ifFalse: [ ^ positions at: anIndex ].
	^ (positions at: anIndex) - ((self groupWidthAt: anIndex) / 2)
]

{ #category : 'private - patches' }
MRBarPlot >> groupWidthAt: anIndex [
	"Answer the width of the group at anIndex: one slot per series."

	^ (self slotAt: anIndex) * series size
]

{ #category : 'testing' }
MRBarPlot >> hasProportionalWidths [

	^ hasProportionalWidths
]

{ #category : 'accessing' }
MRBarPlot >> heightOf: aSeries at: anIndex [
	"Answer the height of the bar of aSeries at anIndex: its value, or its share of its group when I am normalized."

	| total |
	isNormalized ifFalse: [ ^ aSeries heightAt: anIndex ].
	total := self totalAt: anIndex.
	total isZero ifTrue: [ ^ 0 ].
	^ (aSeries heightAt: anIndex) / total
]

{ #category : 'options' }
MRBarPlot >> hideValues [
	"Stop writing the value of each bar next to it (see showValues)."

	valuesShown := false.
	self refresh
]

{ #category : 'initialization' }
MRBarPlot >> initialize [

	super initialize.
	xValues := #(  ).
	series := OrderedCollection new.
	width := 0.8.
	widthIsPerBar := false.
	barGap := 0.
	bottom := 0.
	align := #center.
	isHorizontal := false.
	stacked := false.
	log := false.
	valuesShown := false.
	valueFormat := [ :value | self textOfValue: value ].
	positions := #(  ).
	isNormalized := false.
	hasProportionalWidths := false.
	groupFractions := #(  )
]

{ #category : 'initialization' }
MRBarPlot >> initializeCategories: aCollection [

	xValues := aCollection asArray.
	categories := xValues
]

{ #category : 'initialization' }
MRBarPlot >> initializePositions: aCollectionOfNumbers [

	xValues := aCollectionOfNumbers asArray.
	categories := nil
]

{ #category : 'accessing - options' }
MRBarPlot >> isHorizontal [
	"Answer whether my bars grow along the x axis (see beHorizontal)."

	^ isHorizontal
]

{ #category : 'testing' }
MRBarPlot >> isNormalized [

	^ isNormalized
]

{ #category : 'private - style' }
MRBarPlot >> isShownLabel: aStringOrNil [
	"Answer whether aStringOrNil gives a legend entry: labels starting with an underscore are hidden."

	^ aStringOrNil isNotNil and: [ aStringOrNil asString isNotEmpty and: [ aStringOrNil asString first ~= $_ ] ]
]

{ #category : 'accessing - options' }
MRBarPlot >> isStacked [

	^ stacked
]

{ #category : 'accessing - style' }
MRBarPlot >> label: aString [
	"My series have the labels: see `MRBarSeries>>label:`."

	self shouldNotImplement
]

{ #category : 'axes' }
MRBarPlot >> legendEntries [
	"Answer one entry per series with a label, or one per bar for a series with labels; labels starting with an underscore are hidden."

	positions ifEmpty: [ ^ #(  ) ].
	^ (series withIndexCollect: [ :each :seriesIndex | self legendEntriesOf: each number: seriesIndex ]) flatCollect: [ :each | each ] as: Array
]

{ #category : 'private - legend' }
MRBarPlot >> legendEntriesOf: aSeries number: aSeriesIndex [

	aSeries labels ifNil: [
		^ (self isShownLabel: aSeries label)
			  ifTrue: [ { (aSeries label asString -> (self newSwatchOf: aSeriesIndex at: 1)) } ]
			  ifFalse: [ #(  ) ] ].
	^ (1 to: positions size)
		  select: [ :index | self isShownLabel: (aSeries labelAt: index) ]
		  thenCollect: [ :index | (aSeries labelAt: index) asString -> (self newSwatchOf: aSeriesIndex at: index) ]
]

{ #category : 'accessing - options' }
MRBarPlot >> log [

	^ log
]

{ #category : 'accessing - options' }
MRBarPlot >> log: aBoolean [
	"When true, the value axis of my chart uses a log scale."

	log := aBoolean.
	self refresh
]

{ #category : 'axes' }
MRBarPlot >> logAxes [
	"With log true, my value axis is on a log scale."

	^ log
		  ifTrue: [ { self valueAxis } ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'axes' }
MRBarPlot >> managedTicksOn: anAxis [
	"Answer a tick under each group on my position axis, labeled by my tick labels, my categories or the position."

	(anAxis ~= self positionAxis or: [ positions isEmpty ]) ifTrue: [ ^ nil ].
	tickLabel ifNotNil: [ ^ positions withIndexCollect: [ :each :index | each -> (self setting: tickLabel at: index) asString ] ].
	categories ifNotNil: [ ^ categories withIndexCollect: [ :each :index | (positions at: index) -> each asString ] ].
	^ positions with: (MRTickLocator labelsFor: positions) asArray collect: [ :each :text | each -> text asString ]
]

{ #category : 'private - computing' }
MRBarPlot >> newBarOf: aSeries number: aSeriesIndex at: anIndex [
	"Answer the bar of aSeries at anIndex, from its start on the position axis to start + thickness and from its base to base + height. A bar of height 0 is hidden: it has no area, and its outline would draw a line on the axis or on the bar below."

	| thickness start base height bar |
	thickness := self thicknessAt: anIndex.
	start := stacked
		         ifTrue: [ self columnStartAt: anIndex ]
		         ifFalse: [ self barStartOf: aSeriesIndex at: anIndex ].
	base := self baseOfSeries: aSeriesIndex at: anIndex.
	height := self heightOf: aSeries at: anIndex.
	bar := MRRectanglePatch new
		       plotter: self;
		       dataset: aSeriesIndex;
		       bin: anIndex;
		       amount: (aSeries heightAt: anIndex);
		       dataBounds: (Rectangle encompassing: {
			        (self oriented: start @ base).
			        (self oriented: start + thickness @ (base + height)) });
		       yourself.
	self paint: bar series: aSeriesIndex at: anIndex.
	height isZero ifTrue: [ bar visibility: BlVisibility hidden ].
	patchHandlers do: [ :each | self addHandler: each to: bar ].
	^ bar
]

{ #category : 'private - values' }
MRBarPlot >> newLabelOn: aBar [
	"Answer the label of aBar: its text, or its value; inside it in a color contrasting with it when stacked, else after its end in dark gray."

	| aSeries height text color |
	aSeries := series at: aBar dataset.
	height := aSeries heightAt: aBar bin.
	text := aSeries textAt: aBar bin ifNone: [ valueFormat value: height ].
	color := stacked
		         ifTrue: [ self colorContrastingWith: aBar background paint color ]
		         ifFalse: [ Color veryDarkGray ].
	^ MRBarLabel
		  patch: aBar
		  text: (text asRopedText foreground: color)
		  placement: (stacked
			   ifTrue: [ #inside ]
			   ifFalse: [ #outside ])
		  side: (self sideOfHeight: height)
]

{ #category : 'private - computing' }
MRBarPlot >> newPatches [
	"Answer the bars of my first series, then the ones of the next series."

	^ (series withIndexCollect: [ :each :seriesIndex |
		   (1 to: positions size) collect: [ :index | self newBarOf: each number: seriesIndex at: index ] ]) flatCollect: [ :each | each ] as: Array
]

{ #category : 'private - legend' }
MRBarPlot >> newSwatchOf: aSeriesIndex at: anIndex [

	| swatch |
	swatch := BlElement new
		          extent: 20 @ 10;
		          yourself.
	self paint: swatch series: aSeriesIndex at: anIndex.
	^ swatch
]

{ #category : 'configuring' }
MRBarPlot >> normalized [
	"Draw the bars of each group as fractions of its total, so that each stacked column reaches 1: a 100% stacked bar chart. The values written on the bars stay the ones given."

	isNormalized := true.
	self refresh
]

{ #category : 'private - patches' }
MRBarPlot >> oriented: aPoint [
	"Answer aPoint, given as (position @ value), in data coordinates: swapped for horizontal bars."

	^ isHorizontal
		  ifTrue: [ aPoint y @ aPoint x ]
		  ifFalse: [ aPoint ]
]

{ #category : 'private - style' }
MRBarPlot >> paint: anElement series: aSeriesIndex at: anIndex [
	"Give anElement the fill, outline and opacity of the bar at anIndex of my series at aSeriesIndex."

	| aSeries |
	aSeries := series at: aSeriesIndex.
	anElement background: (aSeries colorOf: (aSeries colorAt: anIndex default: (self paletteColorOf: aSeriesIndex))).
	aSeries edgeColor ifNotNil: [ :edge |
		anElement border: (BlBorder paint: (aSeries colorOf: edge) width: aSeries lineWidth * self class pixelsPerPoint) ]
]

{ #category : 'private - style' }
MRBarPlot >> paletteColorOf: aSeriesIndex [
	"Answer the color my chart gives to my series at aSeriesIndex."

	^ defaultColors at: aSeriesIndex - 1 \\ defaultColors size + 1
]

{ #category : 'axes' }
MRBarPlot >> positionAxis [
	"Answer the axis (#x or #y) along which my bars are placed."

	^ isHorizontal
		  ifTrue: [ #y ]
		  ifFalse: [ #x ]
]

{ #category : 'accessing - results' }
MRBarPlot >> positions [
	"Answer the position of each group on the position axis: the categories replaced by their positions."

	^ positions
]

{ #category : 'configuring' }
MRBarPlot >> proportionalWidths [
	"Make each group as wide as its share of the total of all my values, the groups side by side from 0 to 1: with beStacked and normalized, a Marimekko chart, or a mosaic plot of counts."

	hasProportionalWidths := true.
	self refresh
]

{ #category : 'axes' }
MRBarPlot >> requiredValuesOn: anAxis [
	"Answer, when my values are written after the ends of my bars, room for them beyond the highest and lowest ends."

	(valuesShown and: [ stacked not and: [ log not and: [ anAxis = self valueAxis ] ] ]) ifFalse: [ ^ #(  ) ].
	^ self roomForLabelsAround: self barEnds
]

{ #category : 'private - values' }
MRBarPlot >> roomAbove: someEnds by: aDistance [
	"Answer aDistance above the highest end of the bars going up, if any."

	^ (someEnds select: [ :each | each value >= each key ] thenCollect: [ :each | each value ])
		  ifEmpty: [ #(  ) ]
		  ifNotEmpty: [ :ends | { (ends max + aDistance) } ]
]

{ #category : 'private - values' }
MRBarPlot >> roomBelow: someEnds by: aDistance [
	"Answer aDistance below the lowest end of the bars going down, if any."

	^ (someEnds reject: [ :each | each value >= each key ] thenCollect: [ :each | each value ])
		  ifEmpty: [ #(  ) ]
		  ifNotEmpty: [ :ends | { (ends min - aDistance) } ]
]

{ #category : 'private - values' }
MRBarPlot >> roomForLabelsAround: someEnds [
	"Answer values a tenth of the range of someEnds (bottom -> end) beyond the highest end of the bars going up and the lowest of the bars going down."

	| room |
	someEnds ifEmpty: [ ^ #(  ) ].
	room := (someEnds flatCollect: [ :each |
		         {
			         each key.
			         each value } ]) in: [ :values | values max - values min / 10 ].
	^ (self roomAbove: someEnds by: room) , (self roomBelow: someEnds by: room)
]

{ #category : 'accessing - data' }
MRBarPlot >> series [
	"Answer my series, in the order they were added."

	^ series
]

{ #category : 'options' }
MRBarPlot >> showValues [
	"Write the value of each bar on it: after its end when grouped, in its middle when stacked (hidden when it does not fit there)."

	valuesShown := true.
	self refresh
]

{ #category : 'private - values' }
MRBarPlot >> sideOfHeight: aNumber [
	"Answer the end of a bar of height aNumber: up or right when positive, down or left when negative."

	isHorizontal ifFalse: [
		^ aNumber negative
			  ifTrue: [ #down ]
			  ifFalse: [ #up ] ].
	^ aNumber negative
		  ifTrue: [ #left ]
		  ifFalse: [ #right ]
]

{ #category : 'private - computing' }
MRBarPlot >> slotAt: anIndex [
	"Answer the part of the group at anIndex given to each series: the bar width, or the group width shared by my series; with proportional widths, the share of the group, whole when stacked."

	| setting |
	hasProportionalWidths ifTrue: [
		^ stacked
			  ifTrue: [ groupFractions at: anIndex ]
			  ifFalse: [ (groupFractions at: anIndex) / series size ] ].
	setting := self setting: width at: anIndex.
	^ widthIsPerBar
		  ifTrue: [ setting ]
		  ifFalse: [ setting / series size ]
]

{ #category : 'axes' }
MRBarPlot >> stickyValuesOn: anAxis [
	"Answer the bottoms of my bars on my value axis: autoscaling adds no margin beyond them."

	anAxis = self valueAxis ifFalse: [ ^ #(  ) ].
	^ ((1 to: positions size) collect: [ :index | self bottomAt: index ] as: Set) asArray
]

{ #category : 'accessing' }
MRBarPlot >> table [
	"Answer my data as table: reads it: a header row ('Category' then the label of each series), then one row per group, its category or position then the height of each series."

	| groups |
	groups := categories ifNil: [ positions ].
	^ { ({ 'Category' } , (series collect: [ :each | each label ] as: Array)) }
	  ,
	  (groups withIndexCollect: [ :group :index | { group } , (series collect: [ :each | each heightAt: index ] as: Array) ]) asArray
]

{ #category : 'private - values' }
MRBarPlot >> textOfValue: aNumber [
	"Answer aNumber as written on its bar: without a fraction when it has none, else with at most two decimals."

	| text |
	aNumber fractionPart isZero ifTrue: [ ^ aNumber asInteger printString ].
	text := aNumber printShowingDecimalPlaces: 2.
	text := text copyFrom: 1 to: (text findLast: [ :each | each ~= $0 ]).
	^ text last = $.
		  ifTrue: [ text allButLast ]
		  ifFalse: [ text ]
]

{ #category : 'private - patches' }
MRBarPlot >> thicknessAt: anIndex [
	"Answer the thickness of the bars of the group at anIndex: their slot less the bar gap, so that a stacked column is as wide as a bar of a group."

	^ (self slotAt: anIndex) * (1 - barGap)
]

{ #category : 'accessing - options' }
MRBarPlot >> tickLabel [

	^ tickLabel
]

{ #category : 'accessing - options' }
MRBarPlot >> tickLabel: aStringOrCollection [
	"Label the ticks at the positions of the bars, one label for all or one per bar."

	tickLabel := aStringOrCollection.
	self refresh
]

{ #category : 'accessing' }
MRBarPlot >> totalAt: anIndex [
	"Answer the sum of the sizes of the values of the group at anIndex."

	^ series inject: 0 into: [ :sum :each | sum + (each heightAt: anIndex) abs ]
]

{ #category : 'axes' }
MRBarPlot >> valueAxis [
	"Answer the axis (#x or #y) along which my bars grow."

	^ isHorizontal
		  ifTrue: [ #x ]
		  ifFalse: [ #y ]
]

{ #category : 'options' }
MRBarPlot >> valueFormat: aBlock [
	"Use aBlock to turn the value of a bar into the text shown by showValues. By default, integers and numbers without fraction show no decimals, the others at most two."

	valueFormat := aBlock.
	self refresh
]

{ #category : 'accessing - options' }
MRBarPlot >> width [

	^ width
]

{ #category : 'accessing - options' }
MRBarPlot >> width: aNumberOrCollection [
	"Set the width of each group along the position axis (0.8 by default), shared by the bars of its series, one for all or one per group. A negative width with align: #edge puts the groups before their positions. See barWidth: to give the width of one bar instead."

	width := aNumberOrCollection.
	widthIsPerBar := false.
	self refresh
]

{ #category : 'accessing - data' }
MRBarPlot >> xValues [
	"Answer my categories or positions, one per group."

	^ xValues
]

{ #category : 'accessing - data' }
MRBarPlot >> xValues: aCollectionOrValue heightValues: aCollectionOrNumber [
	"Set my only series at once, as matplotlib bar(x, height): strings in aCollectionOrValue are categories, numbers are positions; a single value is given to every bar. Use categories: or positions: and addSeries:heightValues: for several series, or for numbers meant as categories."

	| count values heightValues |
	series size > 1 ifTrue: [ ^ self error: 'xValues:heightValues: sets a single series, I have ' , series size printString ].
	count := self countOf: aCollectionOrValue and: aCollectionOrNumber.
	values := (1 to: count) collect: [ :index | self setting: aCollectionOrValue at: index ].
	heightValues := (1 to: count) collect: [ :index | self setting: aCollectionOrNumber at: index ].
	categories := self categoriesOf: values.
	xValues := values.
	series
		ifEmpty: [ series add: (MRBarSeries plot: self label: nil heights: heightValues) ]
		ifNotEmpty: [ series first heights: heightValues ].
	self refresh
]
