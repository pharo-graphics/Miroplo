"
I check that the sample instances, the base examples and the windowless examples of `MRRugPlot` draw.
"
Class {
	#name : 'MRRugPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRRugPlotSmokeTest class >> plotterClass [

	^ MRRugPlot
]
