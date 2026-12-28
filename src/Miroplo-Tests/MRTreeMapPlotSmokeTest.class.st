"
I check that the sample instances, the base examples and the windowless examples of `MRTreeMapPlot` draw, in a `MRTreeMapChart`.
"
Class {
	#name : 'MRTreeMapPlotSmokeTest',
	#superclass : 'MRPlotSmokeTest',
	#category : 'Miroplo-Tests-Smoke',
	#package : 'Miroplo-Tests',
	#tag : 'Smoke'
}

{ #category : 'accessing' }
MRTreeMapPlotSmokeTest class >> plotterClass [

	^ MRTreeMapPlot
]

{ #category : 'running' }
MRTreeMapPlotSmokeTest >> chartOf: aPlotter [
	"Answer a tree map chart showing aPlotter."

	^ MRTreeMapChart new
		  addPlotter: aPlotter;
		  yourself
]
