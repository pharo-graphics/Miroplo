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
		'location',
		'fontFamily',
		'fontSize'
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

{ #category : 'accessing' }
MRLegend >> font: aFamilyName size: aNumber [
	"Write the labels of my entries, set afterwards, in the font family named aFamilyName and aNumber points."

	fontFamily := aFamilyName.
	fontSize := aNumber
]

{ #category : 'initialization' }
MRLegend >> initialize [

	super initialize.
	location := MRLegendLocation named: #upperRight.
	fontFamily := MRChart defaultFontFamily.
	fontSize := 11.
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
	"Answer where I am shown, an MRLegendLocation."

	^ location
]

{ #category : 'accessing' }
MRLegend >> location: aLegendLocation [

	location := aLegendLocation
]

{ #category : 'layout' }
MRLegend >> originIn: aPlotArea margin: aNumber [
	"Answer my top left corner in aPlotArea, whose patches are laid out, aNumber away from the sides my location places me against. I must be measured."

	^ location originOf: self in: aPlotArea margin: aNumber
]

{ #category : 'private' }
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
				   text: (aString asRopedText
					    fontName: fontFamily;
					    fontSize: fontSize;
					    yourself);
				   yourself) };
		  yourself
]
