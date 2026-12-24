"
I decide the limits of one axis of an `MRChart`: the data values at its two ends.

A chart holds one of my subclasses per axis, so that it never tests for a missing setting: `MRAutomaticLimits` computes them from the plotters (the default), `MRFixedLimits` holds given ones.

## Examples

```
MRFixedLimits instanceZeroToEight
```

## Design Rationale

- An object per way of getting the limits replaces a `nil` slot meaning ""compute them"".
- There is no way back to automatic limits once fixed.

## Usage

1. `MRChart>>initializeSettings` creates an `MRAutomaticLimits` per axis.
2. `MRChart>>xLimits:` and `yLimits:` replace it with an `MRFixedLimits`.
3. `MRChart>>rebuild` sends `limitsOn: anAxis of: aChart` and gives the answer to its transform.
"
Class {
	#name : 'MRAxisLimits',
	#superclass : 'Object',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'limits' }
MRAxisLimits >> limitsOn: anAxis of: aChart [
	"Answer the low and high data values of aChart on anAxis."

	^ self subclassResponsibility
]
