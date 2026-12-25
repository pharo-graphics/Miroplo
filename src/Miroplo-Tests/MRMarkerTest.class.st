"
I test `MRMarker`: the shapes of the marker symbols, tuples, paths and texts in the unit cell, and their drawing.
"
Class {
	#name : 'MRMarkerTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRMarkerTest >> assert: aPoint isCloseTo: anotherPoint [

	self assert: (aPoint x closeTo: anotherPoint x precision: 1e-6).
	self assert: (aPoint y closeTo: anotherPoint y precision: 1e-6)
]

{ #category : 'tests' }
MRMarkerTest >> testAsteriskTupleIsNotFilled [

	self deny: (MRMarker tuple: #( 5 2 0 )) isFilled
]

{ #category : 'tests' }
MRMarkerTest >> testCircleFitsTheUnitCell [

	self assert: MRMarker circle bounds equals: (-0.5 @ -0.5 corner: 0.5 @ 0.5)
]

{ #category : 'tests' }
MRMarkerTest >> testCircleIsDrawnAsACircle [

	self assert: MRMarker circle isCircle
]

{ #category : 'tests' }
MRMarkerTest >> testDiamondIsASquareTurnedByFortyFiveDegrees [

	self assert: (MRMarker diamond vertices collect: [ :each | each r ]) max closeTo: 0.5 sqrt precision: 1e-6
]

{ #category : 'tests' }
MRMarkerTest >> testFilledPlusIsFilled [

	self assert: MRMarker filledPlus isFilled
]

{ #category : 'tests' }
MRMarkerTest >> testNamedMarkerIsComputedOnce [

	self assert: MRMarker circle identicalTo: MRMarker circle
]

{ #category : 'tests' }
MRMarkerTest >> testNamedMarkerStoresItselfAsTheMessageAnsweringIt [

	self assert: MRMarker triangleUp storeString equals: 'MRMarker triangleUp'
]

{ #category : 'tests' }
MRMarkerTest >> testPathMarkerFitsTheUnitCell [

	| bounds |
	bounds := MRMarker clubSuit bounds.
	self assert: bounds left >= -0.5.
	self assert: bounds right <= 0.5.
	self assert: bounds top >= -0.5.
	self assert: bounds bottom <= 0.5
]

{ #category : 'tests' }
MRMarkerTest >> testPathMarkerIsDrawnWithAnSvgPathInPixels [
	"The center of the club is filled; the form keeps the default extent of a BlSvgPath, so the center is computed from the marker."

	| marker element form |
	marker := MRMarker clubSuit.
	element := BlElement new
		           geometry: (marker geometryWithSide: 40);
		           extent: (marker extentWithSide: 40);
		           background: Color black;
		           yourself.
	form := element asForm.
	self assert: (marker geometryWithSide: 40) class equals: BlSvgPath.
	self assert: (form colorAt: (marker extentWithSide: 40) // 2) equals: Color black
]

{ #category : 'tests' }
MRMarkerTest >> testPlusIsNotFilled [

	self deny: MRMarker plus isFilled
]

{ #category : 'tests' }
MRMarkerTest >> testPointIsAHalfCircle [

	self assert: MRMarker point bounds equals: (-0.25 @ -0.25 corner: 0.25 @ 0.25)
]

{ #category : 'tests' }
MRMarkerTest >> testPolygonTupleHasOneVertexPerSideStartingAtTheTop [

	| vertices |
	vertices := (MRMarker tuple: #( 5 0 0 )) vertices.
	self assert: vertices size equals: 5.
	self assert: vertices first isCloseTo: 0 @ 0.5
]

{ #category : 'tests' }
MRMarkerTest >> testPolygonTupleIsRotatedByItsAngleInDegrees [

	self assert: (MRMarker tuple: #( 4 0 90 )) vertices first isCloseTo: -0.5 @ 0
]

{ #category : 'tests' }
MRMarkerTest >> testSquareFitsTheUnitCell [

	self assert: MRMarker square bounds equals: (-0.5 @ -0.5 corner: 0.5 @ 0.5)
]

{ #category : 'tests' }
MRMarkerTest >> testStarSymbolInnerVerticesMakeARegularPentagram [

	self assert: (MRMarker star vertices second r closeTo: 0.381966 / 2 precision: 1e-6)
]

{ #category : 'tests' }
MRMarkerTest >> testStarTupleAlternatesOuterAndInnerVertices [

	| vertices |
	vertices := (MRMarker tuple: #( 5 1 0 )) vertices.
	self assert: vertices size equals: 10.
	self assert: (vertices first r closeTo: 0.5 precision: 1e-6).
	self assert: (vertices second r closeTo: 0.25 precision: 1e-6)
]

{ #category : 'tests' }
MRMarkerTest >> testStoreStringOfEveryNamedMarkerAnswersTheSameMarker [

	MRMarker markerNames do: [ :each |
		| marker |
		marker := MRMarker perform: each.
		self assert: (self class compiler evaluate: marker storeString) identicalTo: marker ]
]

{ #category : 'tests' }
MRMarkerTest >> testTexCardSuitsAreDrawnAsPaths [

	{
		MRMarker clubSuit.
		MRMarker spadeSuit.
		MRMarker heartSuit.
		MRMarker diamondSuit } do: [ :each |
			self deny: each isText.
			self assert: each isFilled ]
]

{ #category : 'tests' }
MRMarkerTest >> testTextMarkerShowsTheTextBetweenDollars [

	| marker |
	marker := MRMarker text: 'f'.
	self assert: marker isText.
	self assert: marker text equals: 'f'
]

{ #category : 'tests' }
MRMarkerTest >> testTriangleRightHasItsTipAtTheRight [

	self assert: MRMarker triangleRight vertices first isCloseTo: 0.5 @ 0
]

{ #category : 'tests' }
MRMarkerTest >> testTriangleUpHasItsTipAtTheTop [

	| vertices |
	vertices := MRMarker triangleUp vertices.
	self assert: vertices size equals: 3.
	self assert: vertices first isCloseTo: 0 @ 0.5
]

{ #category : 'tests - errors' }
MRMarkerTest >> testUnknownMarkerRaisesError [

	self should: [ MRMarker on: 'unknown' ] raise: Error
]

{ #category : 'tests' }
MRMarkerTest >> testVerticesAreScaledIntoTheUnitCell [

	| marker |
	marker := MRMarker vertices: {
		          (-2 @ -2).
		          (2 @ -2).
		          (2 @ 2) }.
	self assert: marker bounds equals: (-0.5 @ -0.5 corner: 0.5 @ 0.5)
]
