"
I am a way of joining the points of a `MRFillBetweenPlot` (see `MRStepping`).
"
Class {
	#name : 'MRStepsMiddle',
	#superclass : 'MRStepping',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'computing' }
MRStepsMiddle >> positions: someXs [
	"Answer x0, then twice each middle between two x, then the last x: each value holds around its x."

	| result |
	result := OrderedCollection new.
	result add: someXs first.
	1 to: someXs size - 1 do: [ :index |
		| middle |
		middle := (someXs at: index) + (someXs at: index + 1) / 2.
		result
			add: middle;
			add: middle ].
	result add: someXs last.
	^ result asArray
]

{ #category : 'computing' }
MRStepsMiddle >> values: someValues [
	"Answer each value twice, matching positions:."

	^ someValues flatCollect: [ :each |
		  {
			  each.
			  each } ]
]
