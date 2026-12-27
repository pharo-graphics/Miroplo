"
I check that the sample instances, the base examples and the windowless examples of `MRKiviatPlot` draw, in a `MRKiviat`: a kiviat plot draws only there.
"
Class {
	#name : 'MRKiviatPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRKiviatPlotSmokeTest class >> plotterClass [

	^ MRKiviatPlot
]

{ #category : 'running' }
MRKiviatPlotSmokeTest >> chartOf: aPlotter [
	"Answer a kiviat showing aPlotter: a kiviat plot draws only in a `MRKiviat`."

	^ MRKiviat new
		  addKiviatPlot: aPlotter;
		  yourself
]
