"
I am a baseline of a `MRStackPlot` (see `MRStackBaseline`).
"
Class {
	#name : 'MRWeightedWiggleBaseline',
	#superclass : 'MRStackBaseline',
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'computing' }
MRWeightedWiggleBaseline >> valuesOf: someLayers sums: someSums [
	"Answer the baseline minimizing the slopes of the layers weighted by their size: from x to x, it moves by the growth of each layer times how far the middle of the layer is above the middle of the stack, relative to the total; the stack is then centered on it."

	| totals center |
	totals := someSums last.
	center := 0.
	^ (1 to: totals size) collect: [ :column |
		  column > 1 ifTrue: [
			  center := center + (someLayers withIndexCollect: [ :layer :row |
				             | total moveUp growth |
				             total := totals at: column.
				             moveUp := total > 0
					                       ifTrue: [ total - ((someSums at: row) at: column) + ((layer at: column) / 2) / total ]
					                       ifFalse: [ 0 ].
				             growth := (layer at: column) - (layer at: column - 1).
				             growth * (moveUp - (1 / 2)) ]) sum ].
		  center - ((totals at: column) / 2) ]
]
