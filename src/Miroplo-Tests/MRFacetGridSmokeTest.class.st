"
I check that the sample instances, the base examples and the windowless examples of `MRFacetGrid` draw.
"
Class {
	#name : 'MRFacetGridSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRFacetGridSmokeTest class >> plotterClass [

	^ MRFacetGrid
]
