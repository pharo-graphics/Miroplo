"
I say how a `MRFillBetweenPlot` joins its points: my subclasses turn the x values and the values of a curve into the vertices of its outline. `MRNoSteps` joins the points by straight lines; `MRStepsBefore`, `MRStepsAfter` and `MRStepsMiddle` draw steps that hold each value before its x, after it, or around it.

## Usage

A fill chooses one of us with `stepsBefore`, `stepsAfter`, `stepsMiddle` or `noSteps`, then sends `positions:` and `values:` with the same number of points: the two answers have the same size and give the vertices one by one.

## Design Rationale

- One object per way of joining the points, instead of a Symbol tested in the fill: each says how to compute its vertices.
"
Class {
	#name : 'MRStepping',
	#superclass : 'Object',
	#category : 'Miroplo-Fill',
	#package : 'Miroplo',
	#tag : 'Fill'
}

{ #category : 'computing' }
MRStepping >> positions: someXs [
	"Answer the x values of the vertices of a curve through someXs."

	^ self subclassResponsibility
]

{ #category : 'computing' }
MRStepping >> values: someValues [
	"Answer the values of a curve at the vertices answered by positions:."

	^ self subclassResponsibility
]
