"
I test the marching squares of `MRContourFinder` on small grids: a peak, a pit in a plateau (a hole), two peaks, saddles, and regions reaching the side of the grid.
"
Class {
	#name : 'MRContourFinderTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRContourFinderTest >> finderOf: aBlock [
	"Answer a finder on the 5 by 5 grid of aBlock, from the column and the row to z."

	^ MRContourFinder new
		  xValues: (1 to: 5)
		  yValues: (1 to: 5)
		  zValues: ((1 to: 5) collect: [ :j | (1 to: 5) collect: [ :i | aBlock value: i value: j ] ]);
		  yourself
]

{ #category : 'tests' }
MRContourFinderTest >> testInterpolatesOnTheEdges [

	| rings |
	rings := (self finderOf: [ :i :j | i * 10 ]) ringsAt: 25.
	self assert: (rings first select: [ :each | each y = 3 ]) first x closeTo: 2.5
]

{ #category : 'tests' }
MRContourFinderTest >> testNoRingAboveTheMaximum [

	self assertEmpty: ((self finderOf: [ :i :j | i + j ]) ringsAt: 100)
]

{ #category : 'tests' }
MRContourFinderTest >> testPeakGivesOneRingAroundIt [

	| rings |
	rings := (self finderOf: [ :i :j | 4 - ((i - 3) abs max: (j - 3) abs) ]) ringsAt: 3.5.
	self assert: rings size equals: 1.
	self assert: (rings first collect: [ :each | each ]) asSet equals: {
		(2.5 @ 3).
		(3 @ 2.5).
		(3.5 @ 3).
		(3 @ 3.5) } asSet
]

{ #category : 'tests' }
MRContourFinderTest >> testPitInAPlateauGivesTheSideAndAHole [

	| rings |
	rings := (self finderOf: [ :i :j |
		          (i = 3 and: [ j = 3 ])
			          ifTrue: [ 0 ]
			          ifFalse: [ 1 ] ]) ringsAt: 0.5.
	self assert: (rings collect: [ :each | each size ]) asSortedCollection asArray equals: #( 4 20 )
]

{ #category : 'tests' }
MRContourFinderTest >> testRegionReachingTheSideIsClosedAlongIt [

	| rings |
	rings := (self finderOf: [ :i :j | i ]) ringsAt: 3.5.
	self assert: rings size equals: 1.
	self assert: (rings first allSatisfy: [ :each | each x >= 3.5 ]).
	self assert: (rings first anySatisfy: [ :each | each x = 5 ])
]

{ #category : 'tests' }
MRContourFinderTest >> testSaddleFollowsTheMeanOfTheCorners [
	"Two diagonal corners high: with a high center, the two highs join in one region."

	| finder |
	finder := MRContourFinder new
		          xValues: #( 1 2 ) yValues: #( 1 2 ) zValues: #( #( 10 0 ) #( 0 10 ) );
		          yourself.
	self assert: (finder ringsAt: 4) size equals: 1.
	self assert: (finder ringsAt: 6) size equals: 2
]

{ #category : 'tests' }
MRContourFinderTest >> testTwoPeaksGiveTwoRings [

	| rings |
	rings := (self finderOf: [ :i :j |
		          ((i = 2 or: [ i = 4 ]) and: [ j = 3 ])
			          ifTrue: [ 1 ]
			          ifFalse: [ 0 ] ]) ringsAt: 0.5.
	self assert: rings size equals: 2
]
