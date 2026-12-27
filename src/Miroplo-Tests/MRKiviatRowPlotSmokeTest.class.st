"
I verify that the examples of the plotter answered by `plotterClass` draw without error (see `MRPlotSmokeTest`).
"
Class {
	#name : 'MRKiviatRowPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRKiviatRowPlotSmokeTest class >> plotterClass [

	^ MRKiviatRowPlot
]

{ #category : 'private' }
MRKiviatRowPlotSmokeTest >> chartOf: aPlotter [
	"Answer a radar chart showing the row aPlotter: a kiviat row draws only in a `MRKiviat`."

	^ MRKiviat new
		  addKiviatRow: aPlotter;
		  yourself
]
