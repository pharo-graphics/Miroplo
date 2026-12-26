"
I am a way of joining the points of a `MRFillBetweenPlot` (see `MRStepping`).
"
Class {
	#name : 'MRStepsAfter',
	#superclass : 'MRStepping',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'computing' }
MRStepsAfter >> positions: someXs [
	"Answer x0 x1 x1 x2 ... xn: each value holds after its x, until the next one."

	| result |
	result := OrderedCollection new.
	1 to: someXs size - 1 do: [ :index |
		result
			add: (someXs at: index);
			add: (someXs at: index + 1) ].
	result add: someXs last.
	^ result asArray
]

{ #category : 'computing' }
MRStepsAfter >> values: someValues [
	"Answer y0 y0 y1 y1 ... yn, matching positions:."

	| result |
	result := OrderedCollection new.
	1 to: someValues size - 1 do: [ :index |
		result
			add: (someValues at: index);
			add: (someValues at: index) ].
	result add: someValues last.
	^ result asArray
]
