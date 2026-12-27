"
I verify that the examples of the plotter answered by `plotterClass` draw without error (see `MRPlotSmokeTest`).
"
Class {
	#name : 'MRErrorBarPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRErrorBarPlotSmokeTest class >> plotterClass [

	^ MRErrorBarPlot
]
