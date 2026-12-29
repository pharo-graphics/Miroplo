"
I put the legend at a fixed place of the plot area: a corner, the middle of a side or the center, named as matplotlib's legend locations in camel case (`placedNames`). I hold the fraction of the free room the place stands at, `1 @ 0` for the upper right corner.

## Examples

```
MRChart exampleLegendLocations
```

## Design Rationale

- One fraction gives every place with one formula (`originOfExtent:in:margin:`), which `MRBestLegendLocation` reuses to try them all.
- The order of `fractions` is the order in which matplotlib's best location tries the places: on a tie, the first wins.
"
Class {
	#name : 'MRPlacedLegendLocation',
	#superclass : 'MRLegendLocation',
	#instVars : [
		'name',
		'fraction'
	],
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instance creation' }
MRPlacedLegendLocation class >> all [
	"Answer every placed location, in the order matplotlib's best location tries them."

	^ self placedNames collect: [ :each | self named: each ]
]

{ #category : 'accessing' }
MRPlacedLegendLocation class >> fractions [
	"Answer the fraction of each named location, in the order matplotlib's best location tries them."

	^ {
		  (#upperRight -> (1 @ 0)).
		  (#upperLeft -> (0 @ 0)).
		  (#lowerLeft -> (0 @ 1)).
		  (#lowerRight -> (1 @ 1)).
		  (#centerRight -> (1 @ (1 / 2))).
		  (#centerLeft -> (0 @ (1 / 2))).
		  (#lowerCenter -> (1 / 2 @ 1)).
		  (#upperCenter -> (1 / 2 @ 0)).
		  (#center -> (1 / 2 @ (1 / 2))) }
]

{ #category : 'instance creation' }
MRPlacedLegendLocation class >> named: aSymbol [

	^ self new
		  setName: aSymbol fraction: (self fractions
			   detect: [ :each | each key = aSymbol ]
			   ifFound: [ :each | each value ]
			   ifNone: [ ^ self error: 'A legend location is one of ' , (' ' join: MRLegendLocation names) ]);
		  yourself
]

{ #category : 'accessing' }
MRPlacedLegendLocation class >> placedNames [

	^ self fractions collect: [ :each | each key ]
]

{ #category : 'comparing' }
MRPlacedLegendLocation >> = anObject [

	^ self class = anObject class and: [ name = anObject name ]
]

{ #category : 'accessing' }
MRPlacedLegendLocation >> fraction [
	"Answer where I place the legend in the room the plot area leaves around it: 0 @ 0 against the upper left corner, 1 @ 1 against the lower right one, 1 @ (1 / 2) in the middle of the right side."

	^ fraction
]

{ #category : 'comparing' }
MRPlacedLegendLocation >> hash [

	^ name hash
]

{ #category : 'accessing' }
MRPlacedLegendLocation >> name [

	^ name
]

{ #category : 'placing' }
MRPlacedLegendLocation >> originOf: aLegend in: aPlotArea margin: aNumber [

	^ self originOfExtent: aLegend measuredExtent in: aPlotArea measuredExtent margin: aNumber
]

{ #category : 'placing' }
MRPlacedLegendLocation >> originOfExtent: aLegendExtent in: aPlotAreaExtent margin: aNumber [
	"Answer the top left corner of a legend of aLegendExtent placed at my fraction of aPlotAreaExtent, aNumber away from its sides."

	^ aNumber asPoint + (aPlotAreaExtent - aLegendExtent - (2 * aNumber) * fraction)
]

{ #category : 'initialization' }
MRPlacedLegendLocation >> setName: aSymbol fraction: aPoint [

	name := aSymbol.
	fraction := aPoint
]
