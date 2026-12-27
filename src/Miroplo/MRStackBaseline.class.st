"
I say where the layers of a `MRStackPlot` start: my subclasses compute the curve under the first layer, one value per x, from the layers and their running sums. `MRZeroBaseline` stacks on 0, `MRCenteredBaseline` centers the stack on 0, `MRWiggleBaseline` minimizes the sum of the squared slopes of the layers (streamgraphs), and `MRWeightedWiggleBaseline` does the same weighting each slope by the size of its layer.

## Usage

A stack plot chooses one of us with `stackedOnZero`, `centered`, `wiggled` or `weightedWiggled`, then sends `valuesOf:sums:` with its layers and their running sums, both non-empty.

## Design Rationale

- One object per baseline, instead of a Symbol tested in the stack plot: each says how to compute its curve.
"
Class {
	#name : 'MRStackBaseline',
	#superclass : 'Object',
	#category : 'Miroplo-Stack',
	#package : 'Miroplo',
	#tag : 'Stack'
}

{ #category : 'computing' }
MRStackBaseline >> valuesOf: someLayers sums: someSums [
	"Answer the curve under the first of someLayers, one value per x; someSums are their running sums."

	^ self subclassResponsibility
]
