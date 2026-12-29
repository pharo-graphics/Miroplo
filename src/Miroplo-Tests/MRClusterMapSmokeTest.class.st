"
I check that the sample instances, the base examples and the windowless examples of `MRClusterMap` draw.
"
Class {
	#name : 'MRClusterMapSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRClusterMapSmokeTest class >> plotterClass [

	^ MRClusterMap
]
