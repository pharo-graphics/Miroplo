"
I check that the sample instances, the base examples and the windowless examples of `MREcdfPlot` draw.
"
Class {
	#name : 'MREcdfPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MREcdfPlotSmokeTest class >> plotterClass [

	^ MREcdfPlot
]
