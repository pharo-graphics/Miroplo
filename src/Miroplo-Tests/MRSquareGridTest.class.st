"
I test `MRSquareGrid`, the bins of a 2D histogram, on a 4 by 2 grid of unit cells.
"
Class {
	#name : 'MRSquareGridTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRSquareGridTest >> grid [

	^ MRSquareGrid instanceFourByTwo
]

{ #category : 'tests' }
MRSquareGridTest >> testCentersAndCorners [

	self assert: (self grid centerAt: 3) equals: 1.5 @ 0.5.
	self assert: (self grid cornersAt: 3) equals: {
		(1 @ 0).
		(2 @ 0).
		(2 @ 1).
		(1 @ 1) }
]

{ #category : 'tests' }
MRSquareGridTest >> testIndexOfCountsColumnByColumn [

	self assert: (self grid indexOf: 0.5 @ 0.5) equals: 1.
	self assert: (self grid indexOf: 0.5 @ 1.5) equals: 2.
	self assert: (self grid indexOf: 1.5 @ 0.5) equals: 3
]

{ #category : 'tests' }
MRSquareGridTest >> testPointsOnTheFarSidesFallInTheLastBins [

	self assert: (self grid indexOf: 4 @ 2) equals: 8
]

{ #category : 'tests' }
MRSquareGridTest >> testPointsOutOfTheRegionHaveNoBin [

	self assert: (self grid indexOf: 5 @ 1) equals: 0
]

{ #category : 'tests' }
MRSquareGridTest >> testSize [

	self assert: self grid size equals: 8
]
