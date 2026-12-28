"
I check that the sample instances, the base examples and the windowless examples of `MRBivariateDensityPlot` draw.
"
Class {
	#name : 'MRBivariateDensityPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRBivariateDensityPlotSmokeTest class >> plotterClass [

	^ MRBivariateDensityPlot
]
