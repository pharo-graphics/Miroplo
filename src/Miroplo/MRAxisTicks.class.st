"
I decide where the ticks of one axis of an `MRChart` are, and how they are labeled before the chart's formatter applies.

A chart holds one of my subclasses per axis, so that it never has to test for a missing setting:
- `MRAutomaticTicks`: the ticks a plotter places, or ticks chosen for the limits and scale (the default);
- `MRFixedTicks`: ticks at given numbers, labeled with their values;
- `MRLabeledTicks`: ticks at given numbers, each with a given label;
- `MRSpreadTickLabels`: given labels spread from one limit to the other.

## Examples

```
MRLabeledTicks instanceLowMiddleHigh
```

## Design Rationale

- One object per way of placing ticks replaces a `nil` slot meaning ""choose them"": the chart asks its setting `ticksOn:of:` and never branches.
- There is no way back to automatic ticks once fixed; a new chart starts automatic.
- Hiding ticks (`MRChart>>hideTicks`) is not one of my subclasses: it keeps the setting, so showing them again gives the same ticks.

## Usage

1. `MRChart>>initializeSettings` creates an `MRAutomaticTicks` per axis.
2. `MRChart>>xTicks:`, `xTicks:labels:`, `xTickLabels:` and their y forms replace it.
3. `MRChart>>newTicksOn:` sends `ticksOn: anAxis of: aChart`, answering location -> label associations, at each rebuild.

Instances are not changed once created.
"
Class {
	#name : 'MRAxisTicks',
	#superclass : 'Object',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'testing' }
MRAxisTicks >> mayDropLabels [
	"Answer whether a chart may leave some of my labels out when they would overlap: not when the ticks are given explicitly."

	^ false
]

{ #category : 'ticks' }
MRAxisTicks >> ticksOn: anAxis of: aChart [
	"Answer the ticks of aChart on anAxis, as location -> label associations."

	^ self subclassResponsibility
]
