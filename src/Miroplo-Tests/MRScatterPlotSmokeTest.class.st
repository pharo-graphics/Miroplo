"
I verify that the examples of the plotter answered by `plotterClass` draw without error (see `MRPlotSmokeTest`).
"
Class {
	#name : 'MRScatterPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRScatterPlotSmokeTest class >> plotterClass [

	^ MRScatterPlot
]
