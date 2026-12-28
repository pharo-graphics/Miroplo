"
I am the contour of one level of a `MRContourPlot`: all its rings in one path, filled by the even-odd rule, or drawn as lines.

## Examples

```
MRContourPlot exampleVariations
```

## Design Rationale

- One patch per level rather than per ring: the holes of a region (rings inside rings) stay empty only when all its rings are filled together by the even-odd rule. My geometry is a `BlSvgPath` built in pixels from the transform of the plot area (`pixelBoundsWith:`); `pathString` answers it.
- As an outline (`beOutline`), I leave out the segments along the side of the grid (`gridBounds:`), which only close regions, and start each ring after one so that a line is not cut in two.

## Usage

1. `MRContourPlot>>newContourAt:rings:` and `newBase` create me.
2. The plot area measures and draws me.
"
Class {
	#name : 'MRContourPatch',
	#superclass : 'MRPatch',
	#instVars : [
		'rings',
		'level',
		'gridBounds',
		'isOutline',
		'pathString'
	],
	#category : 'Miroplo-Contour',
	#package : 'Miroplo',
	#tag : 'Contour'
}

{ #category : 'configuring' }
MRContourPatch >> beOutline [
	"Draw my rings as lines, leaving out their segments along the side of the grid, which only close regions."

	isOutline := true
]

{ #category : 'accessing' }
MRContourPatch >> dataBounds [

	^ Rectangle encompassing: (rings flatCollect: [ :each | each ])
]

{ #category : 'accessing' }
MRContourPatch >> gridBounds: aRectangle [
	"Set the bounds of the grid in data coordinates: the rings of a region reaching its side are closed along it."

	gridBounds := aRectangle
]

{ #category : 'initialization' }
MRContourPatch >> initialize [

	super initialize.
	rings := #(  ).
	level := 0.
	gridBounds := 0 @ 0 corner: 0 @ 0.
	isOutline := false.
	pathString := ''
]

{ #category : 'testing' }
MRContourPatch >> isOnGridSide: aPoint [
	"Answer whether aPoint lies on the side of the grid."

	^ aPoint x = gridBounds left or: [
		  aPoint x = gridBounds right or: [ aPoint y = gridBounds top or: [ aPoint y = gridBounds bottom ] ] ]
]

{ #category : 'testing' }
MRContourPatch >> isOutline [

	^ isOutline
]

{ #category : 'private' }
MRContourPatch >> isSideSegmentAt: anIndex of: aRing [
	"Answer whether the segment from the point anIndex of aRing to the next one runs along the side of the grid."

	^ (self isOnGridSide: (aRing at: anIndex)) and: [ self isOnGridSide: (aRing at: anIndex \\ aRing size + 1) ]
]

{ #category : 'accessing' }
MRContourPatch >> level [
	"Answer the value of z my rings bound."

	^ level
]

{ #category : 'accessing' }
MRContourPatch >> level: aNumber [

	level := aNumber
]

{ #category : 'accessing' }
MRContourPatch >> pathString [
	"Answer the SVG path of my geometry, in pixels relative to my bounds, as last measured."

	^ pathString
]

{ #category : 'private' }
MRContourPatch >> pathStringOf: somePixelRings from: anOrigin [
	"Answer the SVG path of somePixelRings, relative to anOrigin: one closed subpath per ring."

	^ String streamContents: [ :stream |
		somePixelRings do: [ :ring |
			ring withIndexDo: [ :each :index |
				| point |
				point := each - anOrigin.
				stream
					nextPutAll: (index = 1 ifTrue: [ 'M' ] ifFalse: [ 'L' ]);
					nextPutAll: (point x printShowingDecimalPlaces: 2);
					space;
					nextPutAll: (point y printShowingDecimalPlaces: 2);
					space ].
			stream nextPutAll: 'Z ' ] ]
]

{ #category : 'private' }
MRContourPatch >> pathStringWith: aTransform from: anOrigin [
	"Answer the SVG path of my rings in pixels relative to anOrigin: closed subpaths, or, as an outline, the runs of segments that are not along the side of the grid."

	^ String streamContents: [ :stream |
		rings do: [ :ring |
			| pixels |
			pixels := ring collect: [ :each | (aTransform pointFor: each) - anOrigin ].
			isOutline
				ifTrue: [ self putOutlineOf: ring pixels: pixels on: stream ]
				ifFalse: [
					pixels withIndexDo: [ :each :index | self put: each command: (index = 1 ifTrue: [ 'M' ] ifFalse: [ 'L' ]) on: stream ].
					stream nextPutAll: 'Z ' ] ] ]
]

{ #category : 'layout' }
MRContourPatch >> pixelBoundsWith: aTransform [
	"Answer the bounds of my rings in the plot area, and make my geometry one path of all of them, filled by the even-odd rule so that the rings of holes stay empty."

	| box |
	box := Rectangle encompassing: (rings flatCollect: [ :ring | ring collect: [ :each | aTransform pointFor: each ] ]).
	pathString := self pathStringWith: aTransform from: box origin.
	self geometry: (BlSvgPath new
		pathString: pathString;
		useEvenOddFillRule;
		yourself).
	^ box
]

{ #category : 'private' }
MRContourPatch >> put: aPoint command: aString on: aStream [

	aStream
		nextPutAll: aString;
		nextPutAll: (aPoint x printShowingDecimalPlaces: 2);
		space;
		nextPutAll: (aPoint y printShowingDecimalPlaces: 2);
		space
]

{ #category : 'private' }
MRContourPatch >> putOutlineOf: aRing pixels: somePixels on: aStream [
	"Put on aStream the runs of segments of aRing that are not along the side of the grid, starting after such a segment so that no run is cut in two; a ring away from the side is closed."

	| start drawing |
	start := (1 to: aRing size) detect: [ :index | self isSideSegmentAt: index of: aRing ] ifNone: [ 0 ].
	start = 0 ifTrue: [
		somePixels withIndexDo: [ :each :index | self put: each command: (index = 1 ifTrue: [ 'M' ] ifFalse: [ 'L' ]) on: aStream ].
		^ aStream nextPutAll: 'Z ' ].
	drawing := false.
	0 to: aRing size - 1 do: [ :offset |
		| index |
		index := start + offset \\ aRing size + 1.
		(self isSideSegmentAt: index of: aRing)
			ifTrue: [ drawing := false ]
			ifFalse: [
				drawing ifFalse: [ self put: (somePixels at: index) command: 'M' on: aStream ].
				self put: (somePixels at: index \\ aRing size + 1) command: 'L' on: aStream.
				drawing := true ] ]
]

{ #category : 'accessing' }
MRContourPatch >> rings [
	"Answer my closed rings, arrays of points in data coordinates."

	^ rings
]

{ #category : 'accessing' }
MRContourPatch >> rings: someRings [

	rings := someRings
]
