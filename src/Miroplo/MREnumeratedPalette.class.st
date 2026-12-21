"
I am a palette holding a list of colors. `colorAt:` takes an index counted from 1 and starts again at my first color after the last one, so I never run out of colors.

## Examples

```
MREnumeratedPalette instanceThreeGreys
```

## Design Rationale

- My subclasses group the ready-made schemes by use: `MRQualitativePalette`, `MRSequentialPalette` and `MRDivergingPalette`. Their factories hold the data as red, green and blue triplets between 0 and 255 and build `Color` instances from it (`name:triplets:`).
- `name:colors:` makes a palette of any colors, without a subclass.
"
Class {
	#name : 'MREnumeratedPalette',
	#superclass : 'MRPalette',
	#instVars : [
		'colors'
	],
	#category : 'Miroplo-Color',
	#package : 'Miroplo',
	#tag : 'Color'
}

{ #category : 'instances' }
MREnumeratedPalette class >> instanceThreeGreys [

	<sampleInstance>
	^ self name: 'three greys' colors: {
		  (Color gray: 0.2).
		  (Color gray: 0.5).
		  (Color gray: 0.8) }
]

{ #category : 'instance creation' }
MREnumeratedPalette class >> name: aString colors: someColors [

	^ self new
		  name: aString;
		  colors: someColors;
		  yourself
]

{ #category : 'instance creation' }
MREnumeratedPalette class >> name: aString size: anInteger in: someTripletLists [
	"Answer the palette named aString of the one of someTripletLists that has anInteger colors."

	^ self name: aString triplets: (someTripletLists detect: [ :each | each size = anInteger ] ifNone: [
		   self error: ('The scheme {1} has no palette of {2} colors' format: {
			    aString.
			    anInteger }) ])
]

{ #category : 'instance creation' }
MREnumeratedPalette class >> name: aString triplets: someTriplets [
	"Answer the palette named aString of the colors given as red, green and blue triplets between 0 and 255."

	^ self name: aString colors: (someTriplets collect: [ :each | self colorFromTriplet: each ])
]

{ #category : 'accessing' }
MREnumeratedPalette class >> schemes [
	"Answer the selectors of my ready-made schemes."

	^ #(  )
]

{ #category : 'comparing' }
MREnumeratedPalette >> = anObject [

	^ super = anObject and: [ colors = anObject colors ]
]

{ #category : 'accessing' }
MREnumeratedPalette >> colorAt: anIndex [
	"Answer my color at anIndex, counted from 1. Past my last color, I start again from the first one."

	^ colors at: anIndex - 1 \\ colors size + 1
]

{ #category : 'accessing' }
MREnumeratedPalette >> colors [

	^ colors
]

{ #category : 'initialization' }
MREnumeratedPalette >> colors: someColors [

	colors := someColors asArray
]

{ #category : 'comparing' }
MREnumeratedPalette >> hash [

	^ super hash bitXor: colors hash
]

{ #category : 'accessing' }
MREnumeratedPalette >> sampleColors [

	^ colors
]

{ #category : 'accessing' }
MREnumeratedPalette >> size [

	^ colors size
]
