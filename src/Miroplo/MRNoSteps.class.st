"
I am a way of joining the points of a `MRFillBetweenPlot` (see `MRStepping`).
"
Class {
	#name : 'MRNoSteps',
	#superclass : 'MRStepping',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'computing' }
MRNoSteps >> positions: someXs [
	"Answer someXs: the points are joined by straight lines."

	^ someXs
]

{ #category : 'computing' }
MRNoSteps >> values: someValues [
	"Answer someValues: the points are joined by straight lines."

	^ someValues
]
