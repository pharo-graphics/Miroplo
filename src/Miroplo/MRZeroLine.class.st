"
I am the line of the value 0 of an axis of a `MRChart`: a dark gray line across the plot area, drawn above the patches, so that bars going up and down from 0 have a visible base (Plotly's `zeroline`, matplotlib's `axhline(0)`).

## Examples

```
MRZeroLine instanceHorizontal
```

## Design Rationale

- I am a `MRGridLine` placed at 0: I share its layout (`boundsWith:in:`) and only change my color and my width (`lineWidth`, 1 point instead of 0.8).
- Unlike the grid lines, I am drawn above the patches: the bars start or end on me, so I would be hidden under them.
- I am not shown when 0 is outside the limits of my axis.

## Usage

1. `MRChart>>newZeroLines` creates me with `axis:location:` at each rebuild, for each axis whose zero line was asked with `MRChart>>showXZeroLine` or `MRChart>>showYZeroLine`, and gives me to its `MRPlotArea` (`zeroLines:`).
2. `MRPlotAreaLayout` places me as it places the grid lines.
"
Class {
	#name : 'MRZeroLine',
	#superclass : 'MRGridLine',
	#category : 'Miroplo-Core-Chart',
	#package : 'Miroplo',
	#tag : 'Core-Chart'
}

{ #category : 'instances' }
MRZeroLine class >> instanceHorizontal [
	"Answer the line of the value 0 of the y axis."

	<sampleInstance>
	^ self axis: #y location: 0
]

{ #category : 'initialization' }
MRZeroLine >> initialize [

	super initialize.
	self background: (Color
		 r: 68
		 g: 68
		 b: 68
		 range: 255)
]

{ #category : 'accessing' }
MRZeroLine >> lineWidth [
	"Answer my width in points: wider than a grid line."

	^ 1
]
