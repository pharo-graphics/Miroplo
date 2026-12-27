"
I am a baseline of a `MRStackPlot` (see `MRStackBaseline`).
"
Class {
	#name : 'MRZeroBaseline',
	#superclass : 'MRStackBaseline',
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'computing' }
MRZeroBaseline >> valuesOf: someLayers sums: someSums [
	"Answer 0 at each x: the layers stand on the x axis."

	^ Array new: someSums last size withAll: 0
]
