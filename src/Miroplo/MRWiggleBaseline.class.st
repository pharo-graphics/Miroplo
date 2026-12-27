"
I am a baseline of a `MRStackPlot` (see `MRStackBaseline`).
"
Class {
	#name : 'MRWiggleBaseline',
	#superclass : 'MRStackBaseline',
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'computing' }
MRWiggleBaseline >> valuesOf: someLayers sums: someSums [
	"Answer the baseline minimizing the sum of the squared slopes of the layers: minus the sum of the layers weighted by m + 1/2 - i for the i-th of m layers, divided by m."

	| count |
	count := someLayers size.
	^ (1 to: someSums last size) collect: [ :column |
		  (someLayers withIndexCollect: [ :layer :row | (layer at: column) * (count + (1 / 2) - row) ]) sum / count negated ]
]
