"
I check `MRFillBetween`, as `MRFillBetween class>>x:y1:y2:` and `MRFillBetween class>>y:x1:x2:` create it: the vertices of the polygons (including the regions selected by where, the interpolated crossings and the three step styles), the broadcasting of single values, horizontal fills, colors and outlines, the legend entry, the colors of the palette, and the sample instances.

## Implementation Notes

- My fixture fills between y1 = 1, 3, 2, 4 and 0 at x = 0, 1, 2, 3. Fractions keep the expected vertices exact.
- The fill is not in a figure: the polygons are checked in data coordinates and styles, not in pixels.
"
Class {
	#name : 'MRFillBetweenTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRFillBetweenTest >> crossing [
	"The curves of the gallery 'Selectively filling horizontal regions': y1 = 0.8, 0.8, 0.2, 0.2 and y2 = 0, 0, 1, 1 cross between x = 1 and 2."

	^ MRFillBetween new
		  x: #( 0 1 2 3 ) y1: {
			  (4 / 5).
			  (4 / 5).
			  (1 / 5).
			  (1 / 5) }
		  y2: #( 0 0 1 1 );
		  where: #( true true false false );
		  yourself
]

{ #category : 'tests' }
MRFillBetweenTest >> fill [
	"The area between y1 = 1, 3, 2, 4 and 0, at x = 0, 1, 2, 3."

	^ MRFillBetween new
		  x: #( 0 1 2 3 ) y1: #( 1 3 2 4 ) y2: 0;
		  yourself
]

{ #category : 'tests' }
MRFillBetweenTest >> steps: aSymbol [

	^ (MRFillBetween new
		   x: #( 0 1 2 ) y1: #( 1 2 3 ) y2: 0;
		   step: aSymbol;
		   yourself) patches first dataVertices
]

{ #category : 'tests' }
MRFillBetweenTest >> testAlphaMakesTheFillTransparent [

	self assert: ((self fill
		  alpha: 0.3;
		  yourself) patches first background paint color alpha closeTo: 0.3 precision: 0.01)
]

{ #category : 'tests' }
MRFillBetweenTest >> testColorSetsTheFillAndTheOutline [

	| polygon |
	polygon := (self fill color: (MRPalette default colorAt: 4);
		            yourself) patches first.
	self assert: polygon background paint color equals: (MRPalette default colorAt: 4).
	self assert: polygon border paint color equals: (MRPalette default colorAt: 4)
]

{ #category : 'tests' }
MRFillBetweenTest >> testEdgeColorAndLineWidthOutlineTheFill [

	| polygon |
	polygon := (self fill edgeColor: Color black;
		            lineWidth: 2;
		            yourself) patches first.
	self assert: polygon border paint color equals: Color black.
	self assert: (polygon border width closeTo: 2 * MRPlotter pixelsPerPoint)
]

{ #category : 'tests' }
MRFillBetweenTest >> testFaceColorSetsOnlyTheFill [

	| polygon |
	polygon := (self fill faceColor: (MRPalette default colorAt: 4);
		            yourself) patches first.
	self assert: polygon background paint color equals: (MRPalette default colorAt: 4).
	self assert: polygon border width equals: 0
]

{ #category : 'tests' }
MRFillBetweenTest >> testFillHasNoOutlineByDefault [

	self assert: self fill patches first border width equals: 0
]

{ #category : 'tests' }
MRFillBetweenTest >> testFillIsBelowTheGrid [

	self deny: self fill isAboveGrid
]

{ #category : 'tests' }
MRFillBetweenTest >> testFillTakesTheNextColorOfTheCycle [

	| chart |
	chart := MRChart new.
	chart addPlotter: (MRLine x: #( 0 1 ) y: #( 0 1 )).
	self assert: (chart addPlotter: (MRFillBetween x: #( 0 1 ) y1: #( 1 2 ))) patches first background paint color equals: (MRPalette default colorAt: 2)
]

{ #category : 'tests' }
MRFillBetweenTest >> testHandlersAreKeptWhenTheFillIsRebuilt [

	| fill clicked |
	fill := self fill.
	clicked := nil.
	fill whenPatch: BlClickEvent do: [ :event :polygon | clicked := polygon ].
	fill color: (MRPalette default colorAt: 4).
	BlEvent fireEvent: BlClickEvent new target: fill patches first.
	self assert: clicked identicalTo: fill patches first
]

{ #category : 'tests - instances' }
MRFillBetweenTest >> testHorizontalInstancesAreHorizontal [

	self
		assert: ({
			 MRFillBetween instanceHorizontalFromZero.
			 MRFillBetween instanceHorizontalToOne.
			 MRFillBetween instanceHorizontalBetweenTwoCurves } collect: [ :each | each orientation ] as: Set)
		equals: (Set with: #horizontal)
]

{ #category : 'tests' }
MRFillBetweenTest >> testHorizontalSwapsTheCoordinates [

	self
		assert: (MRFillBetween new
			 x: #( 0 1 ) y1: #( 2 3 ) y2: 0;
			 orientation: #horizontal;
			 yourself) patches first dataVertices
		equals: {
			(0 @ 0).
			(2 @ 0).
			(3 @ 1).
			(0 @ 1).
			(0 @ 1).
			(0 @ 0) }
]

{ #category : 'tests - instances' }
MRFillBetweenTest >> testHumpInstancesHaveOnePolygonPerHump [

	self assert: MRFillBetween instancePositiveHumps patches size equals: 2
]

{ #category : 'tests' }
MRFillBetweenTest >> testInterpolateEndsTheRegionWhereTheCurvesCross [

	self
		assert: (self crossing
			 interpolate: true;
			 yourself) patches first dataVertices
		equals: {
			(0 @ (4 / 5)).
			(0 @ (4 / 5)).
			(1 @ (4 / 5)).
			(3 / 2 @ (1 / 2)).
			(1 @ 0).
			(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testInterpolateStartsTheRegionWhereTheCurvesCross [

	self
		assert: (self crossing
			 where: #( false false true true );
			 interpolate: true;
			 yourself) patches first dataVertices
		equals: {
			(3 / 2 @ (1 / 2)).
			(2 @ (1 / 5)).
			(3 @ (1 / 5)).
			(3 @ (1 / 5)).
			(3 @ 1).
			(2 @ 1) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testLabelGivesALegendEntry [

	self
		assert: ((self fill
			  label: 'area';
			  yourself) legendEntries collect: [ :each | each key ] as: Array)
		equals: #( 'area' )
]

{ #category : 'tests' }
MRFillBetweenTest >> testLineWidthZeroRemovesTheOutline [

	self
		assert: (self fill color: (MRPalette default colorAt: 4);
			 lineWidth: 0;
			 yourself) patches first border width
		equals: 0
]

{ #category : 'tests' }
MRFillBetweenTest >> testNoLabelGivesNoLegendEntry [

	self assert: self fill legendEntries isEmpty
]

{ #category : 'tests' }
MRFillBetweenTest >> testOneRegionByDefault [

	self assert: self fill patches size equals: 1
]

{ #category : 'tests' }
MRFillBetweenTest >> testPolygonGoesAlongY1AndBackAlongY2 [

	self assert: self fill patches first dataVertices equals: {
		(0 @ 0).
		(0 @ 1).
		(1 @ 3).
		(2 @ 2).
		(3 @ 4).
		(3 @ 0).
		(3 @ 0).
		(2 @ 0).
		(1 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testPolygonsAreClosed [

	self assert: self fill patches first isClosed
]

{ #category : 'tests - instances' }
MRFillBetweenTest >> testSelectiveInstancesFillOneRegionEach [

	self assert: MRFillBetween instanceWhereFirstIsHigher patches size equals: 1.
	self assert: MRFillBetween instanceWhereFirstIsLower patches size equals: 1
]

{ #category : 'tests' }
MRFillBetweenTest >> testStepMidChangesHalfwayBetweenTheXs [

	self assert: (self steps: #mid) equals: {
		(0 @ 0).
		(0 @ 1).
		(1 / 2 @ 1).
		(1 / 2 @ 2).
		(3 / 2 @ 2).
		(3 / 2 @ 3).
		(2 @ 3).
		(2 @ 0).
		(2 @ 0).
		(3 / 2 @ 0).
		(3 / 2 @ 0).
		(1 / 2 @ 0).
		(1 / 2 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testStepPostHoldsEachValueAfterItsX [

	self assert: (self steps: #post) equals: {
		(0 @ 0).
		(0 @ 1).
		(1 @ 1).
		(1 @ 2).
		(2 @ 2).
		(2 @ 3).
		(2 @ 0).
		(2 @ 0).
		(2 @ 0).
		(1 @ 0).
		(1 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testStepPreHoldsEachValueBeforeItsX [

	self assert: (self steps: #pre) equals: {
		(0 @ 0).
		(0 @ 1).
		(0 @ 2).
		(1 @ 2).
		(1 @ 3).
		(2 @ 3).
		(2 @ 0).
		(2 @ 0).
		(1 @ 0).
		(1 @ 0).
		(0 @ 0).
		(0 @ 0) }
]

{ #category : 'tests - errors' }
MRFillBetweenTest >> testUnknownOrientationRaisesError [

	self should: [ self fill orientation: #diagonal ] raise: Error
]

{ #category : 'tests - errors' }
MRFillBetweenTest >> testUnknownStepRaisesError [

	self should: [ self fill step: #middle ] raise: Error
]

{ #category : 'tests' }
MRFillBetweenTest >> testWhereFalseEverywhereFillsNothing [

	self assert: (self fill
		 where: #( false false false false );
		 yourself) patches isEmpty
]

{ #category : 'tests - errors' }
MRFillBetweenTest >> testWhereOfAnotherSizeRaisesError [

	self should: [ self fill where: #( true false ) ] raise: Error
]

{ #category : 'tests' }
MRFillBetweenTest >> testWhereSplitsTheFillIntoRegions [

	| patches |
	patches := (self fill
		            where: #( true true false true );
		            yourself) patches.
	self assert: patches size equals: 2.
	self assert: patches second dataVertices equals: {
		(3 @ 0).
		(3 @ 4).
		(3 @ 0).
		(3 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testWithoutInterpolationARegionEndsOnItsLastSelectedX [

	self assert: self crossing patches first dataVertices equals: {
		(0 @ 0).
		(0 @ (4 / 5)).
		(1 @ (4 / 5)).
		(1 @ 0).
		(1 @ 0).
		(0 @ 0) }
]

{ #category : 'tests' }
MRFillBetweenTest >> testXY1FillsDownToZero [

	| chart fill |
	chart := MRChart new.
	fill := chart addPlotter: (MRFillBetween x: #( 0 1 ) y1: #( 2 3 )).
	self assert: (chart plotters includes: fill).
	self assert: fill patches first dataVertices first equals: 0 @ 0
]

{ #category : 'tests - errors' }
MRFillBetweenTest >> testY1OfAnotherSizeRaisesError [

	self should: [ MRFillBetween new x: #( 0 1 2 ) y1: #( 1 2 ) y2: 0 ] raise: Error
]

{ #category : 'tests' }
MRFillBetweenTest >> testY2CanBeACurve [

	self
		assert: (MRFillBetween new
			 x: #( 0 1 ) y1: #( 2 3 ) y2: #( 1 -1 );
			 yourself) patches first dataVertices
		equals: {
			(0 @ 1).
			(0 @ 2).
			(1 @ 3).
			(1 @ -1).
			(1 @ -1).
			(0 @ 1) }
]

{ #category : 'tests - instances' }
MRFillBetweenTest >> testYX1FillsHorizontallyFromZero [

	| fill |
	fill := MRFillBetween y: #( 0 1 ) x1: #( 2 3 ).
	self assert: fill orientation equals: #horizontal.
	self assert: (fill patches first dataVertices includes: 0 @ 0)
]

{ #category : 'tests' }
MRFillBetweenTest >> testYX1X2FillsHorizontally [

	| fill |
	fill := MRChart new addPlotter: (MRFillBetween y: #( 0 1 ) x1: 0 x2: #( 2 3 )).
	self assert: fill orientation equals: #horizontal.
	self assert: fill patches first dataVertices second equals: 0 @ 0.
	self assert: fill patches first dataVertices fourth equals: 3 @ 1
]
