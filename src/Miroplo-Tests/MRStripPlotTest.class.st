"
I test `MRStripPlot`: the place of each marker (position, jitter, dodging, orientation), the ticks, the colors and the legend.
"
Class {
	#name : 'MRStripPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - swarm' }
MRStripPlotTest >> drawnSwarmOf: someNumbers [

	| plot chart |
	plot := (MRStripPlot values: someNumbers)
		        markerSize: 6;
		        swarmed;
		        yourself.
	chart := MRChart new.
	chart extent: 400 @ 300.
	chart addPlotter: plot.
	chart asForm.
	^ plot
]

{ #category : 'helpers' }
MRStripPlotTest >> pointsOf: aStripPlot [

	^ aStripPlot patches collect: [ :each | each dataPoint ]
]

{ #category : 'tests - interaction' }
MRStripPlotTest >> testAmountOfAMarkerIsItsValue [

	self assert: ((MRStripPlot values: #( 4 5 )) patches collect: [ :each | each amount ] as: Array) equals: #( 4 5 )
]

{ #category : 'tests - colors' }
MRStripPlotTest >> testChartGivesTheNextColorOfItsPalette [

	| chart plots |
	chart := MRChart new.
	plots := MRStripPlot groups: #( #( #( 1 ) ) #( #( 2 ) ) ) labels: #( 'a' ).
	plots do: [ :each | chart addPlotter: each ].
	self assert: (plots collect: [ :each | each color ]) equals: {
		(chart palette colorAt: 1).
		(chart palette colorAt: 2) }
]

{ #category : 'tests - colors' }
MRStripPlotTest >> testColorFillsTheMarkers [

	| plot |
	plot := (MRStripPlot values: #( 1 2 ))
		        color: Color red;
		        yourself.
	plot patches do: [ :each | self assert: each background paint color equals: Color red ]
]

{ #category : 'tests - places' }
MRStripPlotTest >> testDodgedStripsAreSideBySide [

	| plots |
	plots := MRStripPlot groups: #( #( #( 1 ) ) #( #( 2 ) ) ) labels: #( 'a' ).
	plots do: [ :each | each noJitter ].
	self assert: (plots collect: [ :each | (self pointsOf: each) first x ]) equals: #( 0.8 1.2 )
]

{ #category : 'tests - places' }
MRStripPlotTest >> testDodgingNarrowsTheJitter [

	| plot |
	plot := (MRStripPlot values: #( 1 2 3 4 5 6 7 8 ))
		        jitter: 0.2;
		        dodgedAt: 1 among: 2;
		        yourself.
	plot patches do: [ :each | self assert: (each dataPoint x - 0.8) abs <= 0.1 ]
]

{ #category : 'tests - ticks' }
MRStripPlotTest >> testHalfAUnitAroundThePositions [

	self assert: ((MRStripPlot values: #( #( 1 ) #( 2 ) #( 3 ) )) requiredValuesOn: #x) equals: #( 0.5 3.5 )
]

{ #category : 'tests - places' }
MRStripPlotTest >> testHorizontalSwapsTheAxes [

	| plot |
	plot := (MRStripPlot values: #( #( 5 ) #( 6 ) ))
		        noJitter;
		        beHorizontal;
		        yourself.
	self assert: (self pointsOf: plot) asArray equals: {
		(5 @ 1).
		(6 @ 2) }.
	self assert: plot positionAxis equals: #y
]

{ #category : 'tests - places' }
MRStripPlotTest >> testJitterSpreadsThePoints [

	| xs |
	xs := (self pointsOf: (MRStripPlot values: #( 1 1 1 1 1 1 ))) collect: [ :each | each x ].
	self assert: xs asSet size equals: 6
]

{ #category : 'tests - places' }
MRStripPlotTest >> testJitterStaysWithinItsWidth [

	| plot |
	plot := (MRStripPlot values: #( #( 1 2 3 4 5 6 ) #( 7 8 9 ) ))
		        jitter: 0.2;
		        yourself.
	plot patches do: [ :each | self assert: (each dataPoint x - each dataset) abs <= 0.2 ]
]

{ #category : 'tests - swarm' }
MRStripPlotTest >> testJitteredComesBackFromSwarmed [

	| plot |
	plot := (MRStripPlot values: #( 1 2 ))
		        swarmed;
		        jittered;
		        yourself.
	self deny: plot isSwarmed.
	plot patches do: [ :each | self deny: (each isKindOf: MRSwarmMarkerPatch) ]
]

{ #category : 'tests - colors' }
MRStripPlotTest >> testLegendEntryOfALabeledPlot [

	| plot |
	plot := MRStripPlot values: #( 1 2 ).
	self assertEmpty: plot legendEntries.
	plot label: 'yes'.
	self assert: plot legendEntries first key equals: 'yes'
]

{ #category : 'tests - colors' }
MRStripPlotTest >> testLineWidthOutlinesTheMarkers [

	| plot |
	plot := (MRStripPlot values: #( 1 2 ))
		        edgeColor: Color black;
		        lineWidth: 1;
		        yourself.
	self assert: plot patches first border width equals: MRPlotter pixelsPerPoint.
	self assert: plot patches first border paint color equals: Color black
]

{ #category : 'tests - places' }
MRStripPlotTest >> testNoJitterPutsThePointsOnTheirPosition [

	| plot |
	plot := (MRStripPlot values: #( #( 1 2 ) #( 3 4 ) ))
		        noJitter;
		        yourself.
	self assert: ((self pointsOf: plot) collect: [ :each | each x ] as: Array) equals: #( 1 1 2 2 )
]

{ #category : 'tests - places' }
MRStripPlotTest >> testOneMarkerPerNumber [

	self assert: (MRStripPlot values: #( #( 1 2 3 ) #( 4 5 ) )) patches size equals: 5
]

{ #category : 'tests - places' }
MRStripPlotTest >> testOtherSeedGivesOtherPoints [

	| first second |
	first := self pointsOf: ((MRStripPlot values: #( 1 2 3 4 ))
		          seed: 7;
		          yourself).
	second := self pointsOf: ((MRStripPlot values: #( 1 2 3 4 ))
		           seed: 8;
		           yourself).
	self deny: first equals: second
]

{ #category : 'tests - ticks' }
MRStripPlotTest >> testPositionLabelsAreTheTicks [

	| plot |
	plot := (MRStripPlot values: #( #( 1 ) #( 2 ) ))
		        positionLabels: #( 'a' 'b' );
		        yourself.
	self assert: (plot managedTicksOn: #x) equals: {
		(1 -> 'a').
		(2 -> 'b') }.
	self assert: (plot managedTicksOn: #y) isNil
]

{ #category : 'tests - places' }
MRStripPlotTest >> testPositionsMoveTheStrips [

	| plot |
	plot := (MRStripPlot values: #( #( 1 ) #( 2 ) ))
		        noJitter;
		        positions: #( 10 20 );
		        yourself.
	self assert: ((self pointsOf: plot) collect: [ :each | each x ] as: Array) equals: #( 10 20 )
]

{ #category : 'tests - places' }
MRStripPlotTest >> testSameSeedGivesTheSamePoints [

	| first second |
	first := self pointsOf: ((MRStripPlot values: #( 1 2 3 4 ))
		          seed: 7;
		          yourself).
	second := self pointsOf: ((MRStripPlot values: #( 1 2 3 4 ))
		           seed: 7;
		           yourself).
	self assert: first equals: second
]

{ #category : 'tests - swarm' }
MRStripPlotTest >> testSwarmKeepsTheValuesOnTheValueAxis [

	| plot |
	plot := self drawnSwarmOf: #( 1 2 3 ).
	self assert: (plot patches collect: [ :each | each dataPoint ] as: Array) equals: {
		(1 @ 1).
		(1 @ 2).
		(1 @ 3) }
]

{ #category : 'tests - swarm' }
MRStripPlotTest >> testSwarmPutsALonePointOnItsStrip [

	| plot |
	plot := self drawnSwarmOf: #( 1 5 9 ).
	plot patches do: [ :each | self assert: each pixelShift equals: 0 @ 0 ]
]

{ #category : 'tests - swarm' }
MRStripPlotTest >> testSwarmSpreadsEqualValuesOnBothSides [

	| shifts |
	shifts := (self drawnSwarmOf: #( 5 5 5 )) patches collect: [ :each | each pixelShift x ] as: Array.
	self assert: (shifts anySatisfy: [ :each | each > 0 ]).
	self assert: (shifts anySatisfy: [ :each | each < 0 ]).
	self assert: (shifts includes: 0)
]

{ #category : 'tests - swarm' }
MRStripPlotTest >> testSwarmedMarkersDoNotOverlap [

	| plot centers diameter |
	plot := self drawnSwarmOf: #( 5 5 5 5 5 5 5.1 5.2 4.9 ).
	diameter := plot patches first side.
	centers := plot patches collect: [ :each | each pixelBounds center ].
	centers doWithIndex: [ :each :i |
		centers doWithIndex: [ :other :j | i < j ifTrue: [ self assert: (each distanceTo: other) >= (diameter - 1) ] ] ]
]

{ #category : 'tests - places' }
MRStripPlotTest >> testValuesAreOnTheValueAxis [

	self
		assert: ((self pointsOf: (MRStripPlot values: #( #( 1 2 3 ) #( 4 5 ) ))) collect: [ :each | each y ] as: Array)
		equals: #( 1 2 3 4 5 )
]

{ #category : 'tests - errors' }
MRStripPlotTest >> testWrongNumberOfPositionsRaisesError [

	self
		should: [ (MRStripPlot values: #( #( 1 ) #( 2 ) )) positions: #( 1 ) ]
		raise: Error
		whoseDescriptionIncludes: 'One position per strip'
		description: 'there are two strips'
]
