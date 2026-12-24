"
I am the legend of a `MRChart`: one row per labeled dataset, a swatch drawn like its patches followed by its label (`MRChart>>legend`).

## Examples

```
MRLegend instanceTwoEntries
```

## Usage

1. `MRChart>>newLegend` creates me with `entries:` once `MRChart>>legend` was sent, from the `legendEntries` of its plotters.
2. The chart gives me its `legendLocation`, the corner of the plot area I am shown in, and `MRPlotArea>>legend:` shows me; `MRPlotAreaLayout` places me with `originIn:margin:`.
3. The chart replaces me at each rebuild.
"
Class {
	#name : 'MRLegend',
	#superclass : 'BlElement',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'location'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRLegend class >> entries: aCollectionOfAssociations [

	^ self new
		  entries: aCollectionOfAssociations;
		  yourself
]

{ #category : 'instances' }
MRLegend class >> instanceTwoEntries [

	<sampleInstance>
	^ self entries: (#( 'first' 'second' ) withIndexCollect: [ :each :index |
		   each -> (BlElement new
			    background: (MRPalette default colorAt: index);
			    extent: 20 @ 10;
			    yourself) ])
]

{ #category : 'accessing' }
MRLegend >> entries: aCollectionOfAssociations [
	"Show one row per association: its value, a swatch element, followed by its key, the label."

	self removeChildren.
	aCollectionOfAssociations do: [ :each | self addChild: (self rowFor: each key swatch: each value) ]
]

{ #category : 'initialization' }
MRLegend >> initialize [

	super initialize.
	location := #upperRight.
	self
		layout: (BlLinearLayout vertical cellSpacing: 3);
		padding: (BlInsets all: 5);
		background: (Color white alpha: 0.8);
		border: (BlBorder paint: (Color gray: 0.8) width: 1);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 3);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ]
]

{ #category : 'accessing' }
MRLegend >> labels [

	^ self children collect: [ :each | each children second text asString ]
]

{ #category : 'accessing' }
MRLegend >> location [
	"Answer the corner of the plot area I am shown in: #upperRight, #upperLeft, #lowerLeft or #lowerRight."

	^ location
]

{ #category : 'accessing' }
MRLegend >> location: aSymbol [

	location := aSymbol
]

{ #category : 'layout' }
MRLegend >> originIn: anExtent margin: aNumber [
	"Answer my top left corner in a plot area of anExtent, aNumber away from the sides of my corner. I must be measured."

	| left top |
	left := (#( #upperLeft #lowerLeft ) includes: location)
		        ifTrue: [ aNumber ]
		        ifFalse: [ anExtent x - self measuredExtent x - aNumber ].
	top := (#( #upperLeft #upperRight ) includes: location)
		       ifTrue: [ aNumber ]
		       ifFalse: [ anExtent y - self measuredExtent y - aNumber ].
	^ left @ top
]

{ #category : 'accessing' }
MRLegend >> rowFor: aString swatch: anElement [

	^ BlElement new
		  layout: (BlLinearLayout horizontal cellSpacing: 6) alignCenterLeft;
		  constraintsDo: [ :c |
			  c horizontal fitContent.
			  c vertical fitContent ];
		  addChildren: {
			  anElement.
			  (BlTextElement new
				   labelMeasurement;
				   text: (aString asRopedText fontSize: 11);
				   yourself) };
		  yourself
]
