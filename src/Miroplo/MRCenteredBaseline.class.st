"
I am a baseline of a `MRStackPlot` (see `MRStackBaseline`).
"
Class {
	#name : 'MRCenteredBaseline',
	#superclass : 'MRStackBaseline',
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'computing' }
MRCenteredBaseline >> valuesOf: someLayers sums: someSums [
	"Answer minus half the total at each x: the stack is centered on 0."

	^ someSums last collect: [ :total | total / -2 ]
]
