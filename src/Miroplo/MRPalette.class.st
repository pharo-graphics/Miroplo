"
I am a named source of colors. The charts and pies take their colors from palettes instead of naming colors one by one, so changing the palette of a `MRChart` (`palette:`) changes the colors of all its artists together. `colorAt:` answers one of my colors.

## Examples

```
MRPalette examplePalettes
```

## Design Rationale

- A palette answers `Color` instances and nothing else: there are no color names to resolve.
- My two subclasses read the argument of `colorAt:` differently. A `MREnumeratedPalette` holds a list of colors and takes an index, for things that are counted (the artists of a chart, the wedges of a pie). A `MRInterpolatedPalette` takes a fraction between 0 and 1, for values on a continuous scale.

## Usage

1. The factory methods of my subclasses create palettes, for example `MRQualitativePalette class>>tab10` or `MRSequentialPalette class>>blues:`. `MRPalette class>>default` answers the one used when none is given.
2. `MRFigure` and `MRChart` hold an enumerated palette (`palette`, `palette:`), the default one at first. A figure gives its palette to all its charts.
3. `MRChart>>addArtist:` takes the next colors of the palette for the artist it adds (`nextColors:`). `MRChart>>palette:` gives colors again to the artists already added. Artists with fixed colors of the palette ask `MRArtist>>paletteColorAt:`.
4. `MRPie>>palette:` gives the colors of an enumerated palette to the wedges. `MRScatterPlot>>colorMap:` and `MRHexbin>>colorMap:` take an interpolated palette.

- Once created a palette does not change, so several charts can share it.
- Two palettes of the same class, with the same name and the same colors, are equal.
"
Class {
	#name : 'MRPalette',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'Miroplo-Color',
	#package : 'Miroplo',
	#tag : 'Color'
}

{ #category : 'accessing' }
MRPalette class >> colorFromTriplet: aTriplet [
	"Answer the color of aTriplet, its red, green and blue between 0 and 255."

	^ Color
		  r: aTriplet first
		  g: aTriplet second
		  b: aTriplet third
		  range: 255
]

{ #category : 'accessing' }
MRPalette class >> default [
	"Answer the palette of the charts, and of the artists and pies that are not given any."

	^ MRQualitativePalette tab10
]

{ #category : 'private - demo' }
MRPalette class >> demoOpen: aCollectionOfPalettes title: aString [
	"Open a space showing each palette on a row, large enough for the palette with the most sample colors."

	| space swatchCount |
	swatchCount := (aCollectionOfPalettes collect: [ :each | each sampleColors size ]) max.
	space := BlSpace new.
	space
		title: aString;
		extent: (swatchCount * 12 + 186 max: 480) @ (aCollectionOfPalettes size * 18 + 20).
	space root
		layout: (BlLinearLayout vertical cellSpacing: 3);
		padding: (BlInsets all: 8);
		addChildren: (aCollectionOfPalettes collect: [ :each | self demoRowOf: each ]).
	space show.
	^ space
]

{ #category : 'private - demo' }
MRPalette class >> demoRowOf: aPalette [
	"Answer a row with the name of aPalette and a swatch per sample color."

	| label swatches |
	label := BlTextElement new
		         text: (aPalette name asRopedText fontSize: 11);
		         width: 170;
		         yourself.
	swatches := aPalette sampleColors collect: [ :each |
		            BlElement new
			            background: each;
			            extent: 12 @ 14;
			            yourself ].
	^ BlElement new
		  layout: BlLinearLayout horizontal;
		  constraintsDo: [ :c |
			  c horizontal fitContent.
			  c vertical fitContent ];
		  addChild: label;
		  addChildren: swatches;
		  yourself
]

{ #category : 'examples' }
MRPalette class >> examplePalettes [
	"Show a palette of each kind: qualitative, sequential, diverging and interpolated."

	<example>
	^ self
		  demoOpen: {
			  MRQualitativePalette instanceTab10.
			  MRSequentialPalette instanceBlues.
			  MRDivergingPalette instanceRdbu.
			  MRInterpolatedPalette instanceViridis }
		  title: 'Palettes'
]

{ #category : 'comparing' }
MRPalette >> = anObject [
	"Two palettes of the same kind are equal when they have the same name and the same colors: my subclasses compare the colors."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ name = anObject name ]
]

{ #category : 'accessing' }
MRPalette >> colorAt: aNumber [
	"Answer my color at aNumber: an index counted from 1 in an enumerated palette, a fraction between 0 and 1 in an interpolated one."

	^ self subclassResponsibility
]

{ #category : 'comparing' }
MRPalette >> hash [

	^ self class hash bitXor: name hash
]

{ #category : 'accessing' }
MRPalette >> name [

	^ name
]

{ #category : 'initialization' }
MRPalette >> name: aString [

	name := aString
]

{ #category : 'printing' }
MRPalette >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		print: name;
		nextPut: $)
]

{ #category : 'accessing' }
MRPalette >> sampleColors [
	"Answer colors that show what I look like."

	^ self subclassResponsibility
]
