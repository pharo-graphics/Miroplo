"
I test `MRPointLabel`: where it is placed around its point for each text position. The labels of `MRLinePlot` and `MRScatterPlot` are tested with them.
"
Class {
	#name : 'MRPointLabelTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'helpers' }
MRPointLabelTest >> labelAt: aPosition [

	^ MRPointLabel text: '1952' at: 3 @ 4 position: aPosition
]

{ #category : 'tests' }
MRPointLabelTest >> testBottomRightIsBelowRightOfThePoint [

	| label |
	label := self labelAt: #bottomRight.
	self assert: (label boundsAround: 100 @ 50 extent: 20 @ 8) equals: (100 + label spacing @ (50 + label spacing) extent: 20 @ 8)
]

{ #category : 'tests' }
MRPointLabelTest >> testDistanceIsThreePointsByDefault [

	self assert: (self labelAt: #topCenter) spacing equals: 3 * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRPointLabelTest >> testDistanceMovesTheLabelAwayFromItsPoint [

	| label |
	label := self labelAt: #middleRight.
	label distance: 8.
	self assert: (label boundsAround: 100 @ 50 extent: 20 @ 8) origin equals: 100 + (8 * MRPlotter pixelsPerPoint) @ 46
]

{ #category : 'tests' }
MRPointLabelTest >> testIsMeasuredFromItsText [

	| label |
	label := self labelAt: #topCenter.
	label measure: BlExtentMeasurementSpec unspecified.
	self assert: label measuredExtent x > 0
]

{ #category : 'tests' }
MRPointLabelTest >> testKeepsItsDataPointAndText [

	| label |
	label := self labelAt: #topCenter.
	self assert: label dataPoint equals: 3 @ 4.
	self assert: label text asString equals: '1952'
]

{ #category : 'tests' }
MRPointLabelTest >> testMiddleCenterIsCenteredOnThePoint [

	self assert: ((self labelAt: #middleCenter) boundsAround: 100 @ 50 extent: 20 @ 8) equals: (90 @ 46 extent: 20 @ 8)
]

{ #category : 'tests' }
MRPointLabelTest >> testMiddleLeftIsCenteredLeftOfThePoint [

	| label |
	label := self labelAt: #middleLeft.
	self assert: (label boundsAround: 100 @ 50 extent: 20 @ 8) equals: (80 - label spacing @ 46 extent: 20 @ 8)
]

{ #category : 'tests' }
MRPointLabelTest >> testTopCenterIsCenteredAboveThePoint [

	| label |
	label := self labelAt: #topCenter.
	self assert: (label boundsAround: 100 @ 50 extent: 20 @ 8) equals: (90 @ (42 - label spacing) extent: 20 @ 8)
]

{ #category : 'tests - errors' }
MRPointLabelTest >> testUnknownPositionRaisesError [

	self should: [ self labelAt: #above ] raise: Error withExceptionDo: [ :error |
		self
			assert: error messageText
			equals:
			'Unknown text position #above: use one of #topLeft #topCenter #topRight #middleLeft #middleCenter #middleRight #bottomLeft #bottomCenter #bottomRight' ]
]
