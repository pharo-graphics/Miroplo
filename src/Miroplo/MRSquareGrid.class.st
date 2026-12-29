"
I am a grid of rectangular bins covering a region: `columns` bins across and `rows` bins up, numbered column by column. With me, an `MRHexbinPlot` is a 2D histogram (seaborn's histplot with x and y).

## Examples

```
MRSquareGrid instanceFourByTwo
```

## Design Rationale

- I answer the messages of `MRHexagonGrid` (`indexOf:`, `centerAt:`, `cornersAt:`, `size`, `region`, `columns`, `rows`), so that `MRHexbinPlot` bins, counts, reduces and colors in the same way whatever the shape of its bins (`squareBins`, `hexagonalBins`): a 2D histogram is not a plot of its own.
- My region is the one of the plot, in its scaled coordinates (logarithmic axes included); the points on its right and top sides fall in the last bins, as in a histogram whose last bin is closed.

## Usage

1. `MRHexbinPlot>>newGrid` creates me when its bins are square, each time it bins again (`MRSquareGrid class>>region:columns:rows:`).
2. The plot asks me the bin of each point (`indexOf:`, 0 out of my region) and the corners of each bin to draw it.
3. I am immutable once created.
"
Class {
	#name : 'MRSquareGrid',
	#superclass : 'Object',
	#instVars : [
		'region',
		'columns',
		'rows'
	],
	#category : 'Miroplo-Hexbin',
	#package : 'Miroplo',
	#tag : 'Hexbin'
}

{ #category : 'instances' }
MRSquareGrid class >> instanceFourByTwo [

	<sampleInstance>
	^ self region: (0 @ 0 corner: 4 @ 2) columns: 4 rows: 2
]

{ #category : 'instance creation' }
MRSquareGrid class >> region: aRectangle columns: anInteger rows: anotherInteger [
	"Answer a grid of anInteger bins across and anotherInteger bins up covering aRectangle."

	^ self new
		  setRegion: aRectangle columns: anInteger rows: anotherInteger;
		  yourself
]

{ #category : 'accessing' }
MRSquareGrid >> cellExtent [
	"Answer the size of a bin."

	^ region width / columns @ (region height / rows)
]

{ #category : 'accessing' }
MRSquareGrid >> centerAt: anIndex [
	"Answer the center of the bin at anIndex."

	^ region origin + ((self positionAt: anIndex) + (1 / 2) * self cellExtent)
]

{ #category : 'accessing' }
MRSquareGrid >> columns [

	^ columns
]

{ #category : 'accessing' }
MRSquareGrid >> cornersAt: anIndex [
	"Answer the four corners of the bin at anIndex."

	| origin extent |
	origin := region origin + ((self positionAt: anIndex) * self cellExtent).
	extent := self cellExtent.
	^ {
		  origin.
		  (origin + (extent x @ 0)).
		  (origin + extent).
		  (origin + (0 @ extent y)) }
]

{ #category : 'accessing' }
MRSquareGrid >> indexOf: aPoint [
	"Answer the index of the bin aPoint falls in, or 0 when it is out of my region; points on the right and top sides fall in the last bins."

	| position column row |
	((aPoint x between: region left and: region right) and: [ aPoint y between: region top and: region bottom ]) ifFalse: [ ^ 0 ].
	position := aPoint - region origin / self cellExtent.
	column := position x floor min: columns - 1.
	row := position y floor min: rows - 1.
	^ column * rows + row + 1
]

{ #category : 'accessing' }
MRSquareGrid >> positionAt: anIndex [
	"Answer the column and the row of the bin at anIndex, counted from 0."

	^ anIndex - 1 // rows @ (anIndex - 1 \\ rows)
]

{ #category : 'accessing' }
MRSquareGrid >> region [

	^ region
]

{ #category : 'accessing' }
MRSquareGrid >> rows [

	^ rows
]

{ #category : 'initialization' }
MRSquareGrid >> setRegion: aRectangle columns: anInteger rows: anotherInteger [

	region := aRectangle.
	columns := anInteger.
	rows := anotherInteger
]

{ #category : 'accessing' }
MRSquareGrid >> size [
	"Answer the number of bins."

	^ columns * rows
]
