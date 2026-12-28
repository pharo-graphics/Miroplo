"
I find the contours of a grid of values: the closed rings bounding the region where z is above a level (`ringsAt:`), by marching squares. `MRContourPlot` asks me for the rings of each of its levels.

## Examples

```
MRContourPlot exampleVariations
```

## Design Rationale

- Each cell of the grid joins the edges its contour crosses by a segment, according to which of its corners are above the level; the point on an edge is interpolated linearly. A saddle (two opposite corners above) is decided by the mean of the corners. The segments are then walked into rings through the edges they share.
- The grid is surrounded by virtual points lower than any level, so that every ring is closed: a region reaching the side of the grid is closed along it, its points on the side. Closed rings can be filled; `MRContourPatch` leaves the side out when drawing lines.
- A level answers all its rings, holes included: filled by the even-odd rule, they paint exactly the region above the level.

## Usage

1. `MRContourPlot>>newPatches` creates me on its grid with `xValues:yValues:zValues:` and asks `ringsAt:` for each level.
2. I keep only the grid: one finder serves any number of levels.
"
Class {
	#name : 'MRContourFinder',
	#superclass : 'Object',
	#instVars : [
		'xValues',
		'yValues',
		'zValues'
	],
	#category : 'Miroplo-Contour',
	#package : 'Miroplo',
	#tag : 'Contour'
}

{ #category : 'private' }
MRContourFinder >> horizontalEdgeAt: i at: j [
	"Answer the key of the edge from (i, j) to (i + 1, j)."

	^ ((i * (yValues size + 2)) + j) * 2
]

{ #category : 'private' }
MRContourFinder >> link: anEdge with: anotherEdge in: someLinks [
	"Record in someLinks that a segment joins the two edges."

	(someLinks at: anEdge ifAbsentPut: [ OrderedCollection new ]) add: anotherEdge.
	(someLinks at: anotherEdge ifAbsentPut: [ OrderedCollection new ]) add: anEdge
]

{ #category : 'private' }
MRContourFinder >> linkCellAt: i at: j level: aLevel in: someLinks [
	"Add to someLinks the segments of the contour at aLevel crossing the cell of corners (i, j) and (i + 1, j + 1), by marching squares: each segment joins two edges of the cell, its corners above aLevel on one side. A saddle is decided by the mean of the corners."

	| corners case edges center |
	corners := { self zAt: i at: j. self zAt: i + 1 at: j. self zAt: i + 1 at: j + 1. self zAt: i at: j + 1 }.
	case := (1 to: 4) inject: 0 into: [ :sum :k | (corners at: k) >= aLevel ifTrue: [ sum + (1 bitShift: k - 1) ] ifFalse: [ sum ] ].
	(#( 0 15 ) includes: case) ifTrue: [ ^ self ].
	edges := {
		self horizontalEdgeAt: i at: j.
		self verticalEdgeAt: i + 1 at: j.
		self horizontalEdgeAt: i at: j + 1.
		self verticalEdgeAt: i at: j }.
	center := (corners inject: 0 into: [ :sum :each | sum + each ]) / 4.
	(self segmentsOfCase: case centerAbove: center >= aLevel) do: [ :each |
		self link: (edges at: each first + 1) with: (edges at: each last + 1) in: someLinks ]
]

{ #category : 'private' }
MRContourFinder >> pointOfEdge: aKey level: aLevel [
	"Answer the point of the edge aKey where z is aLevel, by linear interpolation; on the real end of an edge leaving the grid."

	| index i j i2 j2 z1 z2 p1 p2 |
	index := aKey // 2.
	i := index // (yValues size + 2).
	j := index \\ (yValues size + 2).
	aKey even
		ifTrue: [ i2 := i + 1. j2 := j ]
		ifFalse: [ i2 := i. j2 := j + 1 ].
	z1 := self zAt: i at: j.
	z2 := self zAt: i2 at: j2.
	p1 := (self xAt: i) @ (self yAt: j).
	p2 := (self xAt: i2) @ (self yAt: j2).
	z1 isInfinite ifTrue: [ ^ p2 ].
	z2 isInfinite ifTrue: [ ^ p1 ].
	^ p1 + ((p2 - p1) * ((aLevel - z1) / (z2 - z1)))
]

{ #category : 'private' }
MRContourFinder >> ringFrom: aStart through: someLinks visited: aSet level: aLevel [
	"Answer the ring of points walked from the edge aStart along someLinks until back to an edge of aSet, adding its edges to aSet."

	| ring previous current |
	ring := OrderedCollection new.
	previous := nil.
	current := aStart.
	[ current isNotNil ] whileTrue: [
		| next |
		aSet add: current.
		ring add: (self pointOfEdge: current level: aLevel).
		next := (someLinks at: current) detect: [ :each | each ~= previous and: [ (aSet includes: each) not ] ] ifNone: [ nil ].
		previous := current.
		current := next ].
	^ ring asArray
]

{ #category : 'computing' }
MRContourFinder >> ringsAt: aLevel [
	"Answer the closed rings, as arrays of points (x @ y), bounding the region where z >= aLevel. The grid is surrounded by points lower than any level, so every ring is closed: a region reaching the side of the grid is closed along it. Holes are rings too: filled with the even-odd rule, the rings of a level paint exactly its region."

	| links |
	links := Dictionary new.
	0 to: xValues size do: [ :i |
		0 to: yValues size do: [ :j | self linkCellAt: i at: j level: aLevel in: links ] ].
	^ self ringsThrough: links level: aLevel
]

{ #category : 'private' }
MRContourFinder >> ringsThrough: someLinks level: aLevel [
	"Answer the rings walked along someLinks, each edge joined to two others."

	| visited rings |
	visited := Set new.
	rings := OrderedCollection new.
	someLinks keysDo: [ :start |
		(visited includes: start) ifFalse: [
			| ring |
			ring := self ringFrom: start through: someLinks visited: visited level: aLevel.
			ring size > 2 ifTrue: [ rings add: ring ] ] ].
	^ rings asArray
]

{ #category : 'private' }
MRContourFinder >> segmentsOfCase: aCase centerAbove: aBoolean [
	"Answer the segments of the marching squares case aCase, as pairs of edges: 0 bottom, 1 right, 2 top, 3 left; the corners bottom left, bottom right, top right, top left being the bits 1, 2, 4 and 8."

	aCase = 5 ifTrue: [ ^ aBoolean ifTrue: [ #( #( 0 1 ) #( 2 3 ) ) ] ifFalse: [ #( #( 3 0 ) #( 1 2 ) ) ] ].
	aCase = 10 ifTrue: [ ^ aBoolean ifTrue: [ #( #( 3 0 ) #( 1 2 ) ) ] ifFalse: [ #( #( 0 1 ) #( 2 3 ) ) ] ].
	^ #( #( #( 3 0 ) ) #( #( 0 1 ) ) #( #( 3 1 ) ) #( #( 1 2 ) ) #(  ) #( #( 0 2 ) ) #( #( 3 2 ) ) #( #( 2 3 ) ) #( #( 0 2 ) ) #(  ) #( #( 1 2 ) ) #( #( 1 3 ) ) #( #( 0 1 ) ) #( #( 3 0 ) ) ) at: aCase
]

{ #category : 'private' }
MRContourFinder >> verticalEdgeAt: i at: j [
	"Answer the key of the edge from (i, j) to (i, j + 1)."

	^ (((i * (yValues size + 2)) + j) * 2) + 1
]

{ #category : 'private' }
MRContourFinder >> xAt: i [
	"Answer x at the column i, extrapolated by one step outside the grid."

	i < 1 ifTrue: [ ^ xValues first - ((xValues at: 2) - xValues first) ].
	i > xValues size ifTrue: [ ^ xValues last + (xValues last - (xValues at: xValues size - 1)) ].
	^ xValues at: i
]

{ #category : 'accessing' }
MRContourFinder >> xValues: someXs yValues: someYs zValues: someRows [
	"Set the grid: the values z at (x, y), one row of z per y value, one z per x value in each row."

	xValues := someXs asArray.
	yValues := someYs asArray.
	zValues := someRows collect: [ :each | each asArray ] as: Array
]

{ #category : 'private' }
MRContourFinder >> yAt: j [
	"Answer y at the row j, extrapolated by one step outside the grid."

	j < 1 ifTrue: [ ^ yValues first - ((yValues at: 2) - yValues first) ].
	j > yValues size ifTrue: [ ^ yValues last + (yValues last - (yValues at: yValues size - 1)) ].
	^ yValues at: j
]

{ #category : 'private' }
MRContourFinder >> zAt: i at: j [
	"Answer z at the point (i, j) of the grid, lower than any level outside it."

	((i between: 1 and: xValues size) and: [ j between: 1 and: yValues size ])
		ifFalse: [ ^ Float infinity negated ].
	^ (zValues at: j) at: i
]
