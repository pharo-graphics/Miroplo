"
I check that the sample instances, the base examples and the windowless examples of `MRJointPlot` draw.
"
Class {
	#name : 'MRJointPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRJointPlotSmokeTest class >> plotterClass [

	^ MRJointPlot
]
