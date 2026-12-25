"
I am the shape of a marker drawn at the points of a plot: a circle, a polygon, lines (unfilled markers such as `MRMarker plus`), a path or a text. The named markers are answered by unary messages of my class side (`MRMarker circle`, `MRMarker triangleUp`, `MRMarker clubSuit`, ...); `tuple:`, `vertices:` and `text:` build the other ones.

## Examples

```
MRMarker exampleAllMarkers
```

## Design Rationale

- Markers are given as objects, not as matplotlib symbol strings such as 'o' or '^': nothing has to be parsed, and the messages are found by completion and by senders.
- The named markers are computed once, in the shared variable `Markers`, and shared: `MRMarker circle == MRMarker circle`. This is safe because I am immutable.
- A named marker stores itself as the message answering it (`storeOn:`), so the code written by the studio reads `marker: MRMarker circle`.
- My vertices are in the unit cell of markers: y goes up, a circle has a diameter of 1. A `MRMarkerPatch` scales them to its size and flips y with `pixelVerticesWithSide:`, so one marker serves all sizes.
- The card suits are drawn as paths (`BlSvgPath`) because the fonts of the image do not have their glyphs.

## Usage

1. Users give me to `MRLine>>marker:` and `MRScatterPlot>>marker:`; `MRScatterPlot>>initialize` uses `MRMarker circle`. `MRErrorBar>>capOn:` and `MRKiviatRow` use named markers too.
2. `on:` still reads the symbol strings of the format strings of `MRLine>>format:`, `MRStemPlot` and `MRBoxPlot`.
3. Each `MRMarkerPatch` asks me `geometryWithSide:`, `extentWithSide:` and `offsetWithSide:` to take my shape at its size.

- I am immutable: the named markers are shared by every plot.

## Implementation Notes

- `markerBuilders` lists how to build each named marker; `markers` evaluates them the first time a named marker is asked. Reset `Markers` to nil after changing `markerBuilders`.

## Invariants and Assumptions

- An unknown symbol string or tuple style raises an error.
"
Class {
	#name : 'MRMarker',
	#superclass : 'Object',
	#traits : 'TMRLiveInspection',
	#classTraits : 'TMRLiveInspection classTrait',
	#instVars : [
		'kind',
		'vertices',
		'text',
		'commands'
	],
	#classVars : [
		'Markers'
	],
	#category : 'Miroplo-Scatter',
	#package : 'Miroplo',
	#tag : 'Scatter'
}

{ #category : 'private - shapes' }
MRMarker class >> asterisk: aNumberOfBranches angle: aDegreeAngle [
	"A path going from the center to each vertex of a regular polygon and back."

	^ (self regular: aNumberOfBranches angle: aDegreeAngle) flatCollect: [ :each |
		  {
			  (0 @ 0).
			  each } ]
]

{ #category : 'named markers' }
MRMarker class >> circle [
	"Answer the circle marker."

	^ self markerNamed: #circle
]

{ #category : 'private - shapes' }
MRMarker class >> circleAt: aCenter radius: aRadius [
	"Answer the path commands of a circle drawn counterclockwise with four cubic curves."

	| k |
	k := 0.5523 * aRadius.
	^ {
		  {
			  #M.
			  (aCenter + (aRadius @ 0)) }.
		  {
			  #C.
			  (aCenter + (aRadius @ k)).
			  (aCenter + (k @ aRadius)).
			  (aCenter + (0 @ aRadius)) }.
		  {
			  #C.
			  (aCenter + (k negated @ aRadius)).
			  (aCenter + (aRadius negated @ k)).
			  (aCenter + (aRadius negated @ 0)) }.
		  {
			  #C.
			  (aCenter + (aRadius negated @ k negated)).
			  (aCenter + (k negated @ aRadius negated)).
			  (aCenter + (0 @ aRadius negated)) }.
		  {
			  #C.
			  (aCenter + (k @ aRadius negated)).
			  (aCenter + (aRadius @ k negated)).
			  (aCenter + (aRadius @ 0)) }.
		  { #Z } }
]

{ #category : 'named markers' }
MRMarker class >> clubSuit [
	"Answer the club card suit marker, drawn as a path."

	^ self markerNamed: #clubSuit
]

{ #category : 'instance creation' }
MRMarker class >> commands: aCollectionOfCommands [
	"A marker drawn with path commands in the unit cell, y going up: {#M. aPoint}, {#L. aPoint}, {#C. control1. control2. aPoint} and {#Z}."

	^ self new
		  setKind: #path vertices: (aCollectionOfCommands flatCollect: [ :each | each allButFirst ]) text: nil;
		  setCommands: aCollectionOfCommands;
		  yourself
]

{ #category : 'named markers' }
MRMarker class >> cross [
	"Answer the cross marker drawn with two lines, not filled."

	^ self markerNamed: #cross
]

{ #category : 'named markers' }
MRMarker class >> diamond [
	"Answer the diamond marker: a square turned by 45 degrees."

	^ self markerNamed: #diamond
]

{ #category : 'named markers' }
MRMarker class >> diamondSuit [
	"Answer the diamond card suit marker."

	^ self markerNamed: #diamondSuit
]

{ #category : 'examples' }
MRMarker class >> exampleAllMarkers [
	"Show every marker symbol, tuple and TeX shape known, one per column."

	<example>
	^ MRFigure instanceAllMarkers show: 'Markers'
]

{ #category : 'named markers' }
MRMarker class >> filledCross [
	"Answer the cross marker drawn as a filled shape."

	^ self markerNamed: #filledCross
]

{ #category : 'named markers' }
MRMarker class >> filledPlus [
	"Answer the plus marker drawn as a filled shape."

	^ self markerNamed: #filledPlus
]

{ #category : 'named markers' }
MRMarker class >> flatHexagon [
	"Answer the hexagon marker with a side at the top."

	^ self markerNamed: #flatHexagon
]

{ #category : 'private - shapes' }
MRMarker class >> heartCommandsFlipped: aBoolean [
	"Answer the path commands of a heart, upside down when aBoolean is true (the leaf of a spade)."

	| commands |
	commands := {
		            {
			            #M.
			            (0 @ -0.45) }.
		            {
			            #C.
			            (-0.3 @ -0.2).
			            (-0.5 @ 0.05).
			            (-0.37 @ 0.3) }.
		            {
			            #C.
			            (-0.25 @ 0.5).
			            (0 @ 0.45).
			            (0 @ 0.25) }.
		            {
			            #C.
			            (0 @ 0.45).
			            (0.25 @ 0.5).
			            (0.37 @ 0.3) }.
		            {
			            #C.
			            (0.5 @ 0.05).
			            (0.3 @ -0.2).
			            (0 @ -0.45) }.
		            { #Z } }.
	aBoolean ifFalse: [ ^ commands ].
	^ commands collect: [ :each | { each first } , (each allButFirst collect: [ :point | point x @ (point y negated * 0.8 + 0.1) ]) ]
]

{ #category : 'named markers' }
MRMarker class >> heartSuit [
	"Answer the heart card suit marker, drawn as a path."

	^ self markerNamed: #heartSuit
]

{ #category : 'named markers' }
MRMarker class >> hexagon [
	"Answer the hexagon marker with a vertex at the top."

	^ self markerNamed: #hexagon
]

{ #category : 'named markers' }
MRMarker class >> horizontalLine [
	"Answer the horizontal line marker, not filled."

	^ self markerNamed: #horizontalLine
]

{ #category : 'instances' }
MRMarker class >> instanceStar [
	"Answer the star marker."

	<sampleInstance>
	^ self star
]

{ #category : 'instance creation' }
MRMarker class >> kind: aSymbol vertices: aCollectionOfPoints [

	^ self new
		  setKind: aSymbol vertices: aCollectionOfPoints asArray text: nil;
		  yourself
]

{ #category : 'private - markers' }
MRMarker class >> markerBuilders [
	"Answer how to build each named marker, by the name of the message answering it, with y going up and the unit cell from -0.5 to 0.5."

	| triangle square plus cross |
	triangle := {
		            (0 @ 0.5).
		            (-0.5 @ -0.5).
		            (0.5 @ -0.5) }.
	square := {
		          (-0.5 @ -0.5).
		          (0.5 @ -0.5).
		          (0.5 @ 0.5).
		          (-0.5 @ 0.5) }.
	plus := #( #( -1 -3 ) #( 1 -3 ) #( 1 -1 ) #( 3 -1 ) #( 3 1 ) #( 1 1 ) #( 1 3 ) #( -1 3 ) #( -1 1 ) #( -3 1 ) #( -3 -1 )
	           #( -1 -1 ) ) collect: [ :each | each first / 6 @ (each second / 6) ].
	cross := #( #( -1 -2 ) #( 0 -1 ) #( 1 -2 ) #( 2 -1 ) #( 1 0 ) #( 2 1 ) #( 1 2 ) #( 0 1 ) #( -1 2 ) #( -2 1 ) #( -1 0 ) #( -2 -1 ) )
		         collect: [ :each | each first / 4 @ (each second / 4) ].
	^ OrderedDictionary new
		  at: #circle put: [
			  self kind: #circle vertices: {
				  (-0.5 @ -0.5).
				  (0.5 @ 0.5) } ];
		  at: #point put: [
			  self kind: #circle vertices: {
				  (-0.25 @ -0.25).
				  (0.25 @ 0.25) } ];
		  at: #square put: [ self kind: #polygon vertices: square ];
		  at: #triangleUp put: [ self kind: #polygon vertices: triangle ];
		  at: #triangleDown put: [ self kind: #polygon vertices: (self rotated: triangle by: 180) ];
		  at: #triangleLeft put: [ self kind: #polygon vertices: (self rotated: triangle by: 90) ];
		  at: #triangleRight put: [ self kind: #polygon vertices: (self rotated: triangle by: -90) ];
		  at: #diamond put: [ self kind: #polygon vertices: (self rotated: square by: 45) ];
		  at: #thinDiamond put: [ self kind: #polygon vertices: ((self rotated: square by: 45) collect: [ :each | each x * 0.6 @ each y ]) ];
		  at: #pentagon put: [ self kind: #polygon vertices: (self regular: 5 angle: 0) ];
		  at: #hexagon put: [ self kind: #polygon vertices: (self regular: 6 angle: 0) ];
		  at: #flatHexagon put: [ self kind: #polygon vertices: (self regular: 6 angle: 30) ];
		  at: #octagon put: [ self kind: #polygon vertices: (self regular: 8 angle: 22.5) ];
		  at: #star put: [ self kind: #polygon vertices: (self star: 5 inner: 0.381966 angle: 0) ];
		  at: #filledPlus put: [ self kind: #polygon vertices: plus ];
		  at: #filledCross put: [ self kind: #polygon vertices: cross ];
		  at: #plus put: [
			  self kind: #lines vertices: {
				  (-0.5 @ 0).
				  (0.5 @ 0).
				  (0 @ 0).
				  (0 @ 0.5).
				  (0 @ -0.5) } ];
		  at: #cross put: [
			  self kind: #lines vertices: {
				  (-0.5 @ -0.5).
				  (0.5 @ 0.5).
				  (0 @ 0).
				  (-0.5 @ 0.5).
				  (0.5 @ -0.5) } ];
		  at: #verticalLine put: [
			  self kind: #lines vertices: {
				  (0 @ -0.5).
				  (0 @ 0.5) } ];
		  at: #horizontalLine put: [
			  self kind: #lines vertices: {
				  (-0.5 @ 0).
				  (0.5 @ 0) } ];
		  at: #clubSuit put: [
			  self commands:
				  (self circleAt: 0 @ 0.22 radius: 0.2) , (self circleAt: -0.22 @ -0.08 radius: 0.2)
				  , (self circleAt: 0.22 @ -0.08 radius: 0.2) , self stem ];
		  at: #spadeSuit put: [ self commands: (self heartCommandsFlipped: true) , self stem ];
		  at: #heartSuit put: [ self commands: (self heartCommandsFlipped: false) ];
		  at: #diamondSuit put: [
			  self kind: #polygon vertices: {
				  (0 @ 0.5).
				  (-0.35 @ 0).
				  (0 @ -0.5).
				  (0.35 @ 0) } ];
		  yourself
]

{ #category : 'private - markers' }
MRMarker class >> markerNamed: aSymbol [
	"Answer the shared marker answered by the message aSymbol."

	^ self markers at: aSymbol
]

{ #category : 'named markers' }
MRMarker class >> markerNames [
	"Answer the names of the messages answering the shared markers, such as #circle."

	^ self markers keys
]

{ #category : 'private - markers' }
MRMarker class >> markers [
	"Answer the named markers by the name of the message answering them, computed once and shared: a marker is immutable."

	^ Markers ifNil: [ Markers := self markerBuilders collect: [ :each | each value ] ]
]

{ #category : 'named markers' }
MRMarker class >> octagon [
	"Answer the octagon marker."

	^ self markerNamed: #octagon
]

{ #category : 'instance creation' }
MRMarker class >> on: aSpecification [
	"Answer the marker of a matplotlib marker specification, as the format strings still give it: a symbol string such as 'o' or '^', a text between dollars such as '$f$', a tuple (see tuple:) or the vertices of a path."

	aSpecification isString ifTrue: [
		self symbolNames at: aSpecification asString ifPresent: [ :selector | ^ self markerNamed: selector ].
		(aSpecification size > 2 and: [ aSpecification first = $$ and: [ aSpecification last = $$ ] ]) ifTrue: [
			^ self text: (aSpecification copyFrom: 2 to: aSpecification size - 1) ].
		^ self error: 'Unknown marker: ' , aSpecification printString ].
	(aSpecification allSatisfy: [ :each | each isNumber ]) ifTrue: [ ^ self tuple: aSpecification ].
	^ self vertices: (aSpecification collect: [ :each |
		   each isPoint
			   ifTrue: [ each ]
			   ifFalse: [ each first @ each second ] ])
]

{ #category : 'named markers' }
MRMarker class >> pentagon [
	"Answer the pentagon marker."

	^ self markerNamed: #pentagon
]

{ #category : 'named markers' }
MRMarker class >> plus [
	"Answer the plus marker drawn with two lines, not filled."

	^ self markerNamed: #plus
]

{ #category : 'named markers' }
MRMarker class >> point [
	"Answer the point marker: a circle half the size of the circle marker."

	^ self markerNamed: #point
]

{ #category : 'private - shapes' }
MRMarker class >> polar: aRadius angle: aDegreeAngle [

	| radians |
	radians := aDegreeAngle degreesToRadians.
	^ aRadius * radians cos @ (aRadius * radians sin)
]

{ #category : 'private - shapes' }
MRMarker class >> regular: aNumberOfSides angle: aDegreeAngle [
	"The vertices of a regular polygon of radius 0.5, the first one at the top before rotation."

	^ (0 to: aNumberOfSides - 1) collect: [ :index | self polar: 0.5 angle: 360 * index / aNumberOfSides + 90 + aDegreeAngle ]
]

{ #category : 'private - shapes' }
MRMarker class >> rotated: aCollectionOfPoints by: aDegreeAngle [

	| radians |
	radians := aDegreeAngle degreesToRadians.
	^ aCollectionOfPoints collect: [ :each |
		  each x * radians cos - (each y * radians sin) @ (each x * radians sin + (each y * radians cos)) ]
]

{ #category : 'named markers' }
MRMarker class >> spadeSuit [
	"Answer the spade card suit marker, drawn as a path."

	^ self markerNamed: #spadeSuit
]

{ #category : 'named markers' }
MRMarker class >> square [
	"Answer the square marker."

	^ self markerNamed: #square
]

{ #category : 'named markers' }
MRMarker class >> star [
	"Answer the five-pointed star marker."

	^ self markerNamed: #star
]

{ #category : 'private - shapes' }
MRMarker class >> star: aNumberOfPoints inner: anInnerRatio angle: aDegreeAngle [
	"The vertices of a star of radius 0.5 whose inner vertices are at anInnerRatio of it."

	^ (0 to: 2 * aNumberOfPoints - 1) collect: [ :index |
		  self
			  polar: (index even
				   ifTrue: [ 0.5 ]
				   ifFalse: [ 0.5 * anInnerRatio ])
			  angle: 180 * index / aNumberOfPoints + 90 + aDegreeAngle ]
]

{ #category : 'private - shapes' }
MRMarker class >> stem [
	"Answer the path commands of the stem of a club or a spade, drawn counterclockwise; it starts high enough to fill the gap between the leaves."

	^ {
		  {
			  #M.
			  (0 @ 0.2) }.
		  {
			  #L.
			  (-0.15 @ -0.5) }.
		  {
			  #L.
			  (0.15 @ -0.5) }.
		  { #Z } }
]

{ #category : 'private - markers' }
MRMarker class >> symbolNames [
	"Answer the name of the marker of each matplotlib marker symbol, still read by the format strings."

	^ Dictionary new
		  at: 'o' put: #circle;
		  at: '.' put: #point;
		  at: 's' put: #square;
		  at: '^' put: #triangleUp;
		  at: 'v' put: #triangleDown;
		  at: '<' put: #triangleLeft;
		  at: '>' put: #triangleRight;
		  at: 'D' put: #diamond;
		  at: 'd' put: #thinDiamond;
		  at: 'p' put: #pentagon;
		  at: 'h' put: #hexagon;
		  at: 'H' put: #flatHexagon;
		  at: '8' put: #octagon;
		  at: '*' put: #star;
		  at: 'P' put: #filledPlus;
		  at: 'X' put: #filledCross;
		  at: '+' put: #plus;
		  at: 'x' put: #cross;
		  at: '|' put: #verticalLine;
		  at: '_' put: #horizontalLine;
		  at: '$\clubsuit$' put: #clubSuit;
		  at: '$\spadesuit$' put: #spadeSuit;
		  at: '$\heartsuit$' put: #heartSuit;
		  at: '$\diamondsuit$' put: #diamondSuit;
		  yourself
]

{ #category : 'instance creation' }
MRMarker class >> text: aString [
	"Answer a marker showing aString with the default font."

	^ self new
		  setKind: #text vertices: {
			  (-0.5 @ -0.5).
			  (0.5 @ 0.5) }
		  text: aString;
		  yourself
]

{ #category : 'named markers' }
MRMarker class >> thinDiamond [
	"Answer the diamond marker narrowed to 60 percent of its width."

	^ self markerNamed: #thinDiamond
]

{ #category : 'named markers' }
MRMarker class >> triangleDown [
	"Answer the triangle marker pointing down."

	^ self markerNamed: #triangleDown
]

{ #category : 'named markers' }
MRMarker class >> triangleLeft [
	"Answer the triangle marker pointing left."

	^ self markerNamed: #triangleLeft
]

{ #category : 'named markers' }
MRMarker class >> triangleRight [
	"Answer the triangle marker pointing right."

	^ self markerNamed: #triangleRight
]

{ #category : 'named markers' }
MRMarker class >> triangleUp [
	"Answer the triangle marker pointing up."

	^ self markerNamed: #triangleUp
]

{ #category : 'instance creation' }
MRMarker class >> tuple: anArray [
	"(numsides, style, angle): a regular polygon (style 0), star (1) or asterisk (2) of numsides vertices, rotated by angle degrees."

	| sides angle |
	sides := anArray first.
	angle := anArray size > 2
		         ifTrue: [ anArray third ]
		         ifFalse: [ 0 ].
	anArray second = 0 ifTrue: [ ^ self kind: #polygon vertices: (self regular: sides angle: angle) ].
	anArray second = 1 ifTrue: [ ^ self kind: #polygon vertices: (self star: sides inner: 0.5 angle: angle) ].
	anArray second = 2 ifTrue: [ ^ self kind: #lines vertices: (self asterisk: sides angle: angle) ].
	^ self error: 'Unknown marker style: ' , anArray second printString
]

{ #category : 'named markers' }
MRMarker class >> verticalLine [
	"Answer the vertical line marker, not filled."

	^ self markerNamed: #verticalLine
]

{ #category : 'instance creation' }
MRMarker class >> vertices: aCollectionOfPoints [
	"A custom path, scaled so that its farthest coordinate is at 0.5 from the center."

	| rescale |
	rescale := (aCollectionOfPoints collect: [ :each | each x abs max: each y abs ]) max.
	^ self kind: #polygon vertices: (aCollectionOfPoints collect: [ :each | each * (0.5 / rescale) ])
]

{ #category : 'accessing' }
MRMarker >> bounds [
	"Answer the rectangle around my vertices in the unit cell, y going up."

	^ Rectangle encompassing: vertices
]

{ #category : 'accessing' }
MRMarker >> commands [
	"Answer the path commands of a path marker, in the unit cell, y going up."

	^ commands
]

{ #category : 'geometry' }
MRMarker >> extentWithSide: aSide [
	"Answer my extent in pixels when the unit cell measures aSide pixels."

	^ self bounds extent * aSide
]

{ #category : 'geometry' }
MRMarker >> geometryWithSide: aSide [
	"Answer a Bloc geometry drawing me in a box of my extent when the unit cell measures aSide pixels."

	self isCircle ifTrue: [ ^ BlCircleGeometry new ].
	self isText ifTrue: [ ^ BlRectangleGeometry new ].
	kind = #path ifTrue: [ ^ BlSvgPath new pathString: (self pathStringWithSide: aSide) ].
	self isFilled ifTrue: [ ^ BlPolygonGeometry vertices: (self pixelVerticesWithSide: aSide) ].
	^ BlPolylineGeometry vertices: (self pixelVerticesWithSide: aSide)
]

{ #category : 'testing' }
MRMarker >> isCircle [

	^ kind = #circle
]

{ #category : 'testing' }
MRMarker >> isFilled [
	"Answer whether my shape is filled with the face color; the lines of an unfilled marker are drawn with it."

	^ kind ~= #lines
]

{ #category : 'testing' }
MRMarker >> isText [

	^ kind = #text
]

{ #category : 'accessing' }
MRMarker >> kind [

	^ kind
]

{ #category : 'inspector extensions' }
MRMarker >> liveElement [
	"Answer a black marker patch drawing me, 40 points wide."

	| patch |
	patch := MRMarkerPatch new
		         marker: self;
		         area: 40 squared;
		         yourself.
	patch
		updateShape;
		extent: (self extentWithSide: patch side);
		background: (self isFilled
			 ifTrue: [ Color black ]
			 ifFalse: [ Color transparent ]);
		border: (BlBorder paint: Color black width: 2).
	self isText ifTrue: [ patch paintText: Color black ].
	^ patch
]

{ #category : 'geometry' }
MRMarker >> offsetWithSide: aSide [
	"Answer the position, from the center of the marker, of the top left corner of my box in pixels."

	^ self bounds left * aSide @ (self bounds bottom negated * aSide)
]

{ #category : 'geometry' }
MRMarker >> pathStringWithSide: aSide [
	"Answer my path commands as SVG path data in pixels."

	^ String streamContents: [ :stream |
		  commands do: [ :each |
			  stream nextPutAll: each first.
			  each allButFirst
				  do: [ :point |
					  | pixel |
					  pixel := self pixelPoint: point withSide: aSide.
					  stream
						  print: pixel x;
						  nextPut: $,;
						  print: pixel y ]
				  separatedBy: [ stream space ].
			  stream space ] ]
]

{ #category : 'geometry' }
MRMarker >> pixelPoint: aPoint withSide: aSide [
	"Answer aPoint of the unit cell in pixels, relative to the top left corner of my box, y going down."

	| box |
	box := self bounds.
	^ aPoint x - box left * aSide @ (box bottom - aPoint y * aSide)
]

{ #category : 'geometry' }
MRMarker >> pixelVerticesWithSide: aSide [
	"Answer my vertices in pixels relative to the top left corner of my box, y going down."

	^ vertices collect: [ :each | self pixelPoint: each withSide: aSide ]
]

{ #category : 'printing' }
MRMarker >> printOn: aStream [

	(self class markers includes: self) ifFalse: [ ^ super printOn: aStream ].
	self storeOn: aStream
]

{ #category : 'accessing' }
MRMarker >> setCommands: aCollectionOfCommands [

	commands := aCollectionOfCommands
]

{ #category : 'accessing' }
MRMarker >> setKind: aSymbol vertices: aCollectionOfPoints text: aString [

	kind := aSymbol.
	vertices := aCollectionOfPoints.
	text := aString
]

{ #category : 'storing' }
MRMarker >> storeOn: aStream [
	"Write the message answering me when I am a named marker, such as MRMarker circle."

	| selector |
	selector := self class markers keyAtValue: self ifAbsent: [ ^ super storeOn: aStream ].
	aStream
		nextPutAll: self class name;
		space;
		nextPutAll: selector
]

{ #category : 'accessing' }
MRMarker >> text [

	^ text
]

{ #category : 'accessing' }
MRMarker >> vertices [
	"Answer my vertices in the unit cell, y going up (the two corners of my box for a circle or a text)."

	^ vertices
]
