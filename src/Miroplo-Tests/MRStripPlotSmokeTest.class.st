"
I check that the sample instances, the base examples and the windowless examples of `MRStripPlot` draw.
"
Class {
	#name : 'MRStripPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRStripPlotSmokeTest class >> plotterClass [

	^ MRStripPlot
]
