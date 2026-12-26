"
I am a way of joining the points of a `MRFillBetweenPlot` (see `MRStepping`).
"
Class {
	#name : 'MRStepsBefore',
	#superclass : 'MRStepping',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'computing' }
MRStepsBefore >> positions: someXs [
	"Answer x0 x0 x1 x1 ... xn: each value holds before its x."

	| result |
	result := OrderedCollection new.
	1 to: someXs size - 1 do: [ :index |
		result
			add: (someXs at: index);
			add: (someXs at: index) ].
	result add: someXs last.
	^ result asArray
]

{ #category : 'computing' }
MRStepsBefore >> values: someValues [
	"Answer y0 y1 y1 y2 ... yn, matching positions:."

	| result |
	result := OrderedCollection new.
	1 to: someValues size - 1 do: [ :index |
		result
			add: (someValues at: index);
			add: (someValues at: index + 1) ].
	result add: someValues last.
	^ result asArray
]
