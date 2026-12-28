"
I check that the sample instances, the base examples and the windowless examples of `MRContourPlot` draw.
"
Class {
	#name : 'MRContourPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRContourPlotSmokeTest class >> plotterClass [

	^ MRContourPlot
]
