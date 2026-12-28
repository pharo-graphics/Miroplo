"
I check that the sample instances, the base examples and the windowless examples of `MRPairPlot` draw.
"
Class {
	#name : 'MRPairPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRPairPlotSmokeTest class >> plotterClass [

	^ MRPairPlot
]
