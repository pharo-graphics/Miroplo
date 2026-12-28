"
I check that the sample instances, the base examples and the windowless examples of `MRRegressionPlot` draw.
"
Class {
	#name : 'MRRegressionPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRRegressionPlotSmokeTest class >> plotterClass [

	^ MRRegressionPlot
]
