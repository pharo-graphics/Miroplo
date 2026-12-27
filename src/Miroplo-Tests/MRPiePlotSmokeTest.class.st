"
I check that the sample instances, the base examples and the windowless examples of `MRPiePlot` draw, in a `MRPieChart`.
"
Class {
	#name : 'MRPiePlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRPiePlotSmokeTest class >> plotterClass [

	^ MRPiePlot
]

{ #category : 'running' }
MRPiePlotSmokeTest >> chartOf: aPlotter [
	"Answer a pie chart showing aPlotter."

	^ MRPieChart new
		  addPlotter: aPlotter;
		  yourself
]
