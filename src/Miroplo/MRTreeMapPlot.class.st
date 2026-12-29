"
I am a tree map: a tree of objects shown as nested boxes (`MRTreeMapPatch`), the area of each object without children being its value, and the area of the others the sum of the objects in them. The boxes are labeled (`MRTreeMapLabel`) and colored by branch, by a block (`colorsBy:`) or by a number through a color map (`colorValuesBy:`).

## Examples

```
MRTreeMapChart exampleAmounts.
MRTreeMapChart exampleClassesOfPackage.
MRTreeMapChart exampleColorBar
```

## Design Rationale

- I am a plotter drawing in a `MRTreeMapChart`, as the other plotters draw in their charts, instead of being an element of my own: so I have a title, a legend, a background and a color bar as every chart, and the Studio describes me.
- My tree is given by blocks (`roots:children:values:`), as in Roassal and in Plotly's `labels`/`parents`/`values`: any objects (packages, classes, files) can be shown without being converted. Symbols can be given as blocks.
- The boxes are laid out by `MRSquarifier`, level by level, in pixels and not in data coordinates: the room of a box depends on the padding (`padding:`, Plotly's tiling pad) and on the labels of the boxes around it, which have a size in pixels. So my patches ask me for their rectangle when they are measured (`MRTreeMapPatch>>pixelBoundsWith:`), and I lay the whole tree out once per extent of the plot area (`placeIn:`). Their data bounds are kept as fractions of the plot area.
- A label is shown only when it fits in its box; a branch keeps its label at its top left, above its inner boxes, which take the room of a hidden label.
- The leaves take the color of their branch (the colors of the palette of my chart, or `colors:`), and the boxes holding others a lighter one, or a grey when the colors are not the ones of the branches. `paletteColors` comes back to the colors of the branches.
- An object whose value is 0 has no box; a negative value is an error.

## Usage

1. `MRTreeMapPlot class>>roots:children:values:`, `values:` or `values:labels:` creates me; `MRTreeMapChart>>addPlotter:` shows me, or `liveElement` puts me in a new tree map chart.
2. Each setting refreshes my patches and their labels.
3. `whenPatch:do:` adds an interaction handler to my boxes, kept across refreshes; the handler receives the event and the box, whose `object` and `amount` tell what it shows.
"
Class {
	#name : 'MRTreeMapPlot',
	#superclass : 'MRPlotter',
	#instVars : [
		'roots',
		'childrenBlock',
		'valueBlock',
		'labelBlock',
		'colorBlock',
		'colorValueBlock',
		'colors',
		'colorScale',
		'edgeColor',
		'lineWidth',
		'padding',
		'showsLabels',
		'rootPatches',
		'boxes',
		'placedExtent'
	],
	#category : 'Miroplo-TreeMap',
	#package : 'Miroplo',
	#tag : 'TreeMap'
}

{ #category : 'base examples' }
MRTreeMapPlot class >> baseAmounts [
	"Seven labeled amounts, each one shown by the area of a box."

	<baseExample>
	^ MRTreeMapChart with: self instanceAmounts title: 'Projects'
]

{ #category : 'base examples' }
MRTreeMapPlot class >> baseClassesOfPackage [
	"The classes of a package by lines of code, in the boxes and the colors of their tags."

	<baseExample>
	^ MRTreeMapChart with: self instanceClassesOfPackage title: 'Classes by tag'
]

{ #category : 'base examples' }
MRTreeMapPlot class >> baseMethodsByColor [
	"The classes of a package: their areas are their lines of code, their colors their numbers of methods, told by a color bar."

	<baseExample>
	| plot chart |
	plot := self instanceMethodsByColor.
	chart := MRTreeMapChart with: plot title: 'Lines of code and methods'.
	(chart addColorBarFor: plot) label: 'methods'.
	^ chart
]

{ #category : 'base examples' }
MRTreeMapPlot class >> baseQuickStart [
	"Seven amounts as boxes whose areas are the amounts: values:labels: takes them flat, without a tree."

	<baseExample>
	^ MRTreeMapPlot values: #( 6 6 4 3 2 2 1 ) labels: #( 'Bloc' 'Toplo' 'Spec' 'Roassal' 'Iceberg' 'Calypso' 'Ombu' )
]

{ #category : 'private - demo' }
MRTreeMapPlot class >> demoChildrenOf: aPackageOrTagOrClass [

	aPackageOrTagOrClass isBehavior ifTrue: [ ^ #(  ) ].
	^ aPackageOrTagOrClass = self package
		  ifTrue: [ aPackageOrTagOrClass tags ]
		  ifFalse: [ aPackageOrTagOrClass classes ]
]

{ #category : 'instances' }
MRTreeMapPlot class >> instanceAmounts [
	"Answer a tree map of seven labeled amounts."

	<sampleInstance>
	^ self values: #( 6 6 4 3 2 2 1 ) labels: #( 'Bloc' 'Toplo' 'Spec' 'Roassal' 'Iceberg' 'Calypso' 'Ombu' )
]

{ #category : 'instances' }
MRTreeMapPlot class >> instanceClassesOfPackage [
	"Answer a tree map of the classes of a package, in the colors of their tags."

	<sampleInstance>
	^ self ownPackage
]

{ #category : 'instances' }
MRTreeMapPlot class >> instanceMethodsByColor [
	"Answer a tree map of the classes of a package: their areas are their lines of code, their colors their numbers of methods."

	<sampleInstance>
	^ self ownPackage
		  colorValuesBy: [ :class | class methods size ];
		  yourself
]

{ #category : 'instance creation' }
MRTreeMapPlot class >> ownPackage [
	"Answer a tree map of my package: its tags, then their classes by number of lines of code."

	^ (self roots: { self package } children: [ :each | self demoChildrenOf: each ] values: [ :class | class linesOfCode ])
		  labelsBy: [ :each | each name ];
		  yourself
]

{ #category : 'description' }
MRTreeMapPlot class >> parametersOn: aBuilder [
	"Declare the settings the Studio offers for tree maps."

	(aBuilder choice: #labels)
		option: #shown send: #showLabels;
		option: #hidden send: #hideLabels;
		default: #shown;
		help: 'Write the label of each box that has room for it, or none.'.
	(aBuilder number: #padding:)
		default: 3;
		minimum: 0;
		maximum: 20;
		step: 1;
		showing: #( 8 );
		help: 'Set the space in pixels between a box and the boxes in it.'.
	(aBuilder color: #edgeColor:)
		default: Color white;
		showing: { Color black };
		help: 'Outline the boxes in this color.'.
	(aBuilder number: #lineWidth:)
		default: 0.5;
		minimum: 0;
		maximum: 10;
		step: 0.5;
		showing: #( 2 );
		help: 'Set the width of the outline of the boxes, in points.'.
	super parametersOn: aBuilder
]

{ #category : 'instance creation' }
MRTreeMapPlot class >> roots: aCollection children: aBlock values: anotherBlock [
	"Answer a tree map of the objects aCollection and those in them: aBlock answers the objects in an object, and anotherBlock the value of an object without any, its area. Symbols can be given as blocks."

	^ self new
		  setRoots: aCollection children: aBlock values: anotherBlock;
		  yourself
]

{ #category : 'instance creation' }
MRTreeMapPlot class >> values: aCollectionOfNumbers [
	"Answer a tree map with one box per number."

	^ self roots: aCollectionOfNumbers children: [ :each | #(  ) ] values: [ :each | each ]
]

{ #category : 'instance creation' }
MRTreeMapPlot class >> values: aCollectionOfNumbers labels: aCollectionOfStrings [
	"Answer a tree map with one box per number, labeled by the string at the same index."

	aCollectionOfNumbers size = aCollectionOfStrings size ifFalse: [ ^ self error: 'One label per value is needed' ].
	^ (self
		   roots: (aCollectionOfStrings asArray with: aCollectionOfNumbers asArray collect: [ :string :amount | string -> amount ])
		   children: [ :each | #(  ) ]
		   values: [ :each | each value ])
		  labelsBy: [ :each | each key ];
		  yourself
]

{ #category : 'accessing' }
MRTreeMapPlot >> annotations [
	"Answer the labels of my patches, when shown."

	showsLabels ifFalse: [ ^ #(  ) ].
	^ boxes collect: [ :each | each label ]
]

{ #category : 'options' }
MRTreeMapPlot >> automaticLimits [
	"Map the smallest and the largest numbers of colorValuesBy: to the ends of the color map, the default."

	colorScale automaticLimits.
	self refresh
]

{ #category : 'accessing' }
MRTreeMapPlot >> boxes [
	"Answer all my patches, each one followed by the patches in it."

	^ boxes
]

{ #category : 'accessing' }
MRTreeMapPlot >> branchPatches [
	"Answer the patches of the branches of my tree, which take the colors of the palette: my root patches, or the patches in a single one."

	^ (rootPatches size = 1 and: [ rootPatches first isLeaf not ])
		  ifTrue: [ rootPatches first innerPatches ]
		  ifFalse: [ rootPatches ]
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colorAt: anIndex [
	"Answer the color of the branch at anIndex: one of mine in turn, else the one my chart gave me, else the one of its palette."

	colors ifNotNil: [ ^ colors at: anIndex - 1 \\ colors size + 1 ].
	^ (defaultColors isNotNil and: [ anIndex between: 1 and: defaultColors size ])
		  ifTrue: [ defaultColors at: anIndex ]
		  ifFalse: [ self paletteColorAt: (anIndex max: 1) ]
]

{ #category : 'axes' }
MRTreeMapPlot >> colorCount [
	"Answer one color of the palette per branch."

	^ self branchPatches size max: 1
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colorMap: aPaletteOrBlock [
	"Set what maps the numbers of colorValuesBy: to colors: a `MRInterpolatedPalette` (viridis by default), or a block from a fraction between 0 and 1 to a color."

	colorScale colorMap: aPaletteOrBlock.
	self refresh
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colorOfLeaf: aPatch [
	"Answer the color of aPatch, which holds no other patch: the one of colorsBy:, else the one of the number of colorValuesBy:, else the one of its branch."

	colorBlock ifNotNil: [ ^ colorBlock value: aPatch object ].
	colorValueBlock ifNotNil: [ ^ colorScale colorFor: (colorValueBlock value: aPatch object) ].
	^ self colorAt: aPatch branch
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colorOfPatch: aPatch [
	"Answer the color of aPatch: for a leaf, the one of colorsBy:, of colorValuesBy: or of its branch; for the box of other boxes, a lighter one, or a grey when the colors are not the ones of the branches."

	aPatch isLeaf ifTrue: [ ^ self colorOfLeaf: aPatch ].
	^ (aPatch branch isZero or: [ self hasBranchColors not ])
		  ifTrue: [ (MRSequentialPalette greys: 9) colorAt: (aPatch depth + 2 min: 5) ]
		  ifFalse: [ (self colorAt: aPatch branch) mixed: 0.4 with: Color white ]
]

{ #category : 'accessing' }
MRTreeMapPlot >> colorScale [
	"Answer what maps the numbers of colorValuesBy: to colors."

	^ colorScale
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colorValuesBy: aBlock [
	"Color each object that holds no other object by the number aBlock answers for it, through my color map, as MRScatterPlot>>colorValues:. A color bar can then tell the numbers (MRChart>>addColorBarFor:)."

	colorValueBlock := aBlock.
	colorBlock := nil.
	self refresh
]

{ #category : 'accessing' }
MRTreeMapPlot >> colors [

	^ colors
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colors: aCollectionOfColors [
	"Set the colors of my branches, used in turn when there are fewer colors than branches."

	colors := aCollectionOfColors.
	self refresh
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> colorsBy: aBlock [
	"Color each object that holds no other object with the color aBlock answers for it."

	colorBlock := aBlock.
	colorValueBlock := nil.
	self refresh
]

{ #category : 'private - computing' }
MRTreeMapPlot >> compute [
	"Build a patch per object of my tree that has an amount, number the branches, and fit my color scale to the numbers of colorValuesBy:."

	rootPatches := self newPatchesOn: roots depth: 0.
	self numberBranches.
	boxes := rootPatches flatCollect: [ :each | each withInnerPatches ].
	placedExtent := nil.
	colorValueBlock ifNotNil: [ colorScale fitTo: (self leaves collect: [ :each | colorValueBlock value: each object ]) ]
]

{ #category : 'accessing - style' }
MRTreeMapPlot >> edgeColor [

	^ edgeColor
]

{ #category : 'accessing - style' }
MRTreeMapPlot >> edgeColor: aColor [
	"Outline the boxes in aColor (white by default)."

	edgeColor := aColor.
	self refresh
]

{ #category : 'testing' }
MRTreeMapPlot >> hasBranchColors [
	"Answer whether my leaves take the colors of their branches."

	^ colorBlock isNil and: [ colorValueBlock isNil ]
]

{ #category : 'options' }
MRTreeMapPlot >> hideLabels [
	"Write no label in the boxes."

	showsLabels := false.
	self refresh
]

{ #category : 'initialization' }
MRTreeMapPlot >> initialize [

	super initialize.
	roots := #(  ).
	childrenBlock := [ :each | #(  ) ].
	valueBlock := [ :each | each ].
	labelBlock := [ :each | each asString ].
	colorScale := MRColorScale new.
	edgeColor := Color white.
	lineWidth := 0.5.
	padding := 3.
	showsLabels := true.
	rootPatches := #(  ).
	boxes := #(  )
]

{ #category : 'layout' }
MRTreeMapPlot >> innerRectangleOf: aPatch [
	"Answer the rectangle of the patches in aPatch, below its label when it is shown. It is empty when the padding takes all the room."

	| box top width height |
	box := aPatch placement.
	top := aPatch label isShown
		       ifTrue: [ aPatch label measuredExtent y max: padding ]
		       ifFalse: [ padding ].
	width := box width - (padding * 2).
	height := box height - top - padding.
	^ (width > 0 and: [ height > 0 ])
		  ifTrue: [ box origin + (padding @ top) extent: width @ height ]
		  ifFalse: [ box center extent: 0 @ 0 ]
]

{ #category : 'accessing' }
MRTreeMapPlot >> labelsBy: aBlock [
	"Set the block answering the label of an object (its asString by default). A symbol can be given as block."

	labelBlock := aBlock.
	self refresh
]

{ #category : 'accessing' }
MRTreeMapPlot >> leaves [
	"Answer my patches that hold no other patch."

	^ boxes select: [ :each | each isLeaf ]
]

{ #category : 'axes' }
MRTreeMapPlot >> legendEntries [
	"Answer an entry per branch when the leaves take its color: its label and a swatch of its color."

	self hasBranchColors ifFalse: [ ^ #(  ) ].
	^ self branchPatches
		  collect: [ :each |
			  (labelBlock value: each object) asString -> (BlElement new
				   extent: 20 @ 10;
				   background: (self colorOf: (self colorAt: each branch));
				   yourself) ]
		  as: Array
]

{ #category : 'accessing - style' }
MRTreeMapPlot >> lineWidth [

	^ lineWidth
]

{ #category : 'accessing - style' }
MRTreeMapPlot >> lineWidth: aNumber [
	"Set the width of the outline of the boxes in points (0.5 by default)."

	lineWidth := aNumber.
	self refresh
]

{ #category : 'inspector extensions' }
MRTreeMapPlot >> liveElement [
	"Answer the figure showing me. When I have no chart yet, I am added to a tree map chart of a new figure."

	| figure |
	chart ifNotNil: [ ^ chart liveElement ].
	figure := MRFigure rows: 1 columns: 1 chartClass: MRTreeMapChart.
	figure charts first addPlotter: self.
	^ figure
]

{ #category : 'private' }
MRTreeMapPlot >> newPatchOn: anObject depth: anInteger [

	| held inner |
	held := childrenBlock value: anObject.
	inner := self newPatchesOn: held depth: anInteger + 1.
	^ MRTreeMapPatch new
		  plotter: self;
		  object: anObject;
		  depth: anInteger;
		  innerPatches: inner;
		  amount: (held ifEmpty: [ self valueOf: anObject ] ifNotEmpty: [ inner inject: 0 into: [ :sum :each | sum + each amount ] ]);
		  yourself
]

{ #category : 'private - computing' }
MRTreeMapPlot >> newPatches [
	"Answer all my patches, each one followed by the patches in it, styled and labeled."

	boxes do: [ :each | self style: each ].
	^ boxes
]

{ #category : 'private' }
MRTreeMapPlot >> newPatchesOn: aCollection depth: anInteger [
	"Answer a patch per object of aCollection, but for those whose amount is 0."

	^ (aCollection asArray collect: [ :each | self newPatchOn: each depth: anInteger ]) select: [ :each | each amount > 0 ]
]

{ #category : 'private' }
MRTreeMapPlot >> numberBranches [
	"Number the branches of the tree: my root patches, or the patches in a single one."

	self branchPatches withIndexDo: [ :each :index | each branch: index ]
]

{ #category : 'accessing - style' }
MRTreeMapPlot >> padding [

	^ padding
]

{ #category : 'accessing - style' }
MRTreeMapPlot >> padding: aNumber [
	"Set the space in pixels between a box and the boxes in it (3 by default), as Plotly's tiling pad."

	padding := aNumber.
	self refresh
]

{ #category : 'options' }
MRTreeMapPlot >> paletteColors [
	"Color the objects by their branches, in the colors of the palette of my chart, the default."

	colors := nil.
	colorBlock := nil.
	colorValueBlock := nil.
	self refresh
]

{ #category : 'layout' }
MRTreeMapPlot >> place: aCollectionOfPatches in: aRectangle of: anExtent [
	"Share aRectangle between aCollectionOfPatches, then each patch between those in it, below its label."

	| rectangles |
	rectangles := aRectangle hasPositiveExtent
		              ifTrue: [ MRSquarifier rectanglesFor: (aCollectionOfPatches collect: [ :each | each amount ]) in: aRectangle ]
		              ifFalse: [ aCollectionOfPatches collect: [ :each | aRectangle ] ].
	aCollectionOfPatches with: rectangles do: [ :each :rectangle |
		each placeIn: rectangle in: anExtent.
		each label beShown: (showsLabels and: [ rectangle hasPositiveExtent and: [ each label fitsIn: rectangle padding: padding ] ]).
		self place: each innerPatches in: (self innerRectangleOf: each) of: anExtent ]
]

{ #category : 'layout' }
MRTreeMapPlot >> placeIn: anExtent [
	"Share a plot area of anExtent between my patches, once per extent: the room of each patch depends on the padding and the labels of the patches around it."

	placedExtent = anExtent ifTrue: [ ^ self ].
	placedExtent := anExtent.
	self place: rootPatches in: (0 @ 0 extent: anExtent) of: anExtent
]

{ #category : 'private' }
MRTreeMapPlot >> readableColorOn: aColor [
	"Answer black or white, the one with the highest contrast on aColor: both have the same contrast on a luminance of 0.179 (WCAG 2)."

	^ (aColor isTransparent or: [ aColor relativeLuminance > 0.179 ])
		  ifTrue: [ Color black ]
		  ifFalse: [ Color white ]
]

{ #category : 'axes' }
MRTreeMapPlot >> requiredValuesOn: anAxis [
	"Answer 0 and 1: my patches fill the plot area, whose data coordinates go from 0 to 1 on both axes."

	^ #( 0 1 )
]

{ #category : 'accessing' }
MRTreeMapPlot >> rootPatches [
	"Answer the patches of my roots."

	^ rootPatches
]

{ #category : 'accessing' }
MRTreeMapPlot >> roots [
	"Answer the objects at the top of my tree."

	^ roots
]

{ #category : 'private' }
MRTreeMapPlot >> setRoots: aCollection children: aBlock values: anotherBlock [

	roots := aCollection asArray.
	childrenBlock := aBlock.
	valueBlock := anotherBlock.
	self refresh
]

{ #category : 'options' }
MRTreeMapPlot >> showLabels [
	"Write the label of each box that has room for it, the default."

	showsLabels := true.
	self refresh
]

{ #category : 'testing' }
MRTreeMapPlot >> showsLabels [

	^ showsLabels
]

{ #category : 'axes' }
MRTreeMapPlot >> showsNumbersByColors [
	"Answer whether colorValuesBy: gives my colors: I can then have a color bar."

	^ colorValueBlock isNotNil
]

{ #category : 'private' }
MRTreeMapPlot >> style: aPatch [

	| color |
	color := self colorOf: (self colorOfPatch: aPatch).
	aPatch
		background: color;
		border: (BlBorder paint: edgeColor width: lineWidth * self class pixelsPerPoint);
		label: (MRTreeMapLabel new
			 patch: aPatch;
			 text: ((labelBlock value: aPatch object) asString asRopedText
				  fontSize: 11;
				  foreground: (self readableColorOn: color));
			 yourself).
	patchHandlers do: [ :each | self addHandler: each to: aPatch ]
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> vMax: aNumber [
	"Set the number mapped to the end of the color map."

	colorScale vMax: aNumber.
	self refresh
]

{ #category : 'accessing - colors' }
MRTreeMapPlot >> vMin: aNumber [
	"Set the number mapped to the start of the color map."

	colorScale vMin: aNumber.
	self refresh
]

{ #category : 'private' }
MRTreeMapPlot >> valueOf: anObject [

	| value |
	value := valueBlock value: anObject.
	value < 0 ifTrue: [ ^ self error: ('The value of {1} cannot be negative' format: { anObject }) ].
	^ value
]
