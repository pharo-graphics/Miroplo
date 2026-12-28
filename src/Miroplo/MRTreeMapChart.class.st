"
I am the chart of a tree map: a chart showing no ticks, no grid and no frame, whose plot area the boxes of an `MRTreeMapPlot` fill entirely.

## Examples

```
MRTreeMapChart exampleAmounts.
MRTreeMapChart exampleClassesOfPackage.
MRTreeMapChart exampleColorBar.
MRTreeMapChart exampleInteraction
```

## Design Rationale

- A tree map is drawn by a plotter, `MRTreeMapPlot`, as every chart draws its data with plotters (see `MRChart`). So the title, the legend of the branches, the background, the color bar of `colorValuesBy:` and the export are the ones of all charts, and the Studio shows me at the chart level.
- A tree map has no axes: its areas are read from its boxes. My limits are 0 to 1 on both axes, without margins (`autoScale:`), so that the data coordinates of the boxes are fractions of my plot area.
- My frame is hidden by default: the edges of the boxes already outline the map.

## Usage

1. `MRTreeMapChart class>>with:title:` creates me, or `MRFigure>>rows:columns:chartClass:`, or `MRTreeMapPlot>>liveElement` when a tree map is shown alone.
2. `addPlotter:` adds the tree map; `legend` shows its branches, `addColorBarFor:` the numbers of its colors.
3. `show:` opens me in a window.
"
Class {
	#name : 'MRTreeMapChart',
	#superclass : 'MRChart',
	#category : 'Miroplo-TreeMap',
	#package : 'Miroplo',
	#tag : 'TreeMap'
}

{ #category : 'examples' }
MRTreeMapChart class >> exampleAmounts [
	"Show seven labeled amounts, each one by the area of a box."

	<example>
	^ (self with: MRTreeMapPlot instanceAmounts title: 'Projects') show: 'Tree map'
]

{ #category : 'examples' }
MRTreeMapChart class >> exampleClassesOfPackage [
	"Show the classes of a package by number of lines of code, in the boxes and the colors of their tags."

	<example>
	^ (self with: MRTreeMapPlot instanceClassesOfPackage title: 'Classes by tag') show: 'Classes by tag'
]

{ #category : 'examples' }
MRTreeMapChart class >> exampleColorBar [
	"Show the classes of a package: their areas are their lines of code, their colors their numbers of methods, told by a color bar."

	<example>
	^ MRTreeMapPlot baseMethodsByColor show: 'Lines of code and methods'
]

{ #category : 'examples' }
MRTreeMapChart class >> exampleInteraction [
	"Interaction handlers on the boxes: hover a class to outline it, click it to write its number of lines of code in the title."

	<example>
	| greys plot chart |
	greys := MRSequentialPalette greys: 9.
	plot := MRTreeMapPlot instanceClassesOfPackage.
	chart := self with: plot title: 'Click a class'.
	plot
		whenPatch: BlMouseEnterEvent do: [ :event :box | box border: (BlBorder paint: (greys colorAt: 9) width: 2) ];
		whenPatch: BlMouseLeaveEvent
		do: [ :event :box | box border: (BlBorder paint: plot edgeColor width: plot lineWidth * MRPlotter pixelsPerPoint) ];
		whenPatch: BlClickEvent do: [ :event :box |
			chart title: ('{1}: {2} lines of code' format: {
				 box label text asString.
				 box amount }) ].
	^ chart show: 'Tree map interaction'
]

{ #category : 'description' }
MRTreeMapChart class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for tree map charts. Not those of charts: a tree map has no x and y axes."

	(aBuilder string: #title:)
		default: '';
		showing: #( 'Projects' );
		help: 'Write a title above the tree map.'.
	(aBuilder boolean: #legend)
		option: true send: #legend;
		default: false;
		help: 'Show a legend with the label of each branch.'.
	(aBuilder choice: #frame)
		option: #hidden send: #hideFrame;
		option: #shown send: #showFrame;
		default: #hidden;
		help: 'Draw a frame around the tree map, or not.'.
	(aBuilder color: #backgroundColor:)
		default: Color white;
		showing: { (Color r: 0.92 g: 0.92 b: 0.95) };
		help: 'Fill the room left by the padding with this color.'
]

{ #category : 'instance creation' }
MRTreeMapChart class >> with: aTreeMapPlot title: aString [
	"Answer a tree map chart showing aTreeMapPlot under aString."

	^ self new
		  addPlotter: aTreeMapPlot;
		  title: aString;
		  yourself
]

{ #category : 'private - building' }
MRTreeMapChart >> autoScale: anAxis [
	"Answer 0 to 1, without margins: the boxes of my plotter fill my plot area."

	^ #( 0 1 )
]

{ #category : 'initialization' }
MRTreeMapChart >> initializeSettings [

	super initializeSettings.
	showGrid := false.
	showsFrame := false.
	xTicksVisible := false.
	yTicksVisible := false
]
