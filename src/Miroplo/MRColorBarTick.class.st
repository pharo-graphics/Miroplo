"
I am a tick of a `MRColorBar`: I place my mark on the right of the strip, beside the color of my location, and my label next to it. See `MRTick`.

## Examples

```
MRColorBarTick instanceOfHarvest
```

## Usage

`MRColorBar>>newTicks` creates me, and `MRColorBarLayout` sends me `layoutIn:context:` with the bar.
"
Class {
	#name : 'MRColorBarTick',
	#superclass : 'MRTick',
	#category : 'Miroplo-Core-ColorBar',
	#package : 'Miroplo',
	#tag : 'Core-ColorBar'
}

{ #category : 'instances' }
MRColorBarTick class >> instanceOfHarvest [
	"Answer the lowest tick of a color bar."

	<sampleInstance>
	^ MRColorBar instanceOfHarvest ticks first
]

{ #category : 'layout' }
MRColorBarTick >> layoutIn: aColorBar context: aBlElementBoundsUpdater [
	"Place my mark on the right of the strip, beside the color of my location, and my label next to it."

	| y size |
	y := aColorBar yOf: location in: aColorBar measuredExtent y.
	size := label measuredExtent.
	mark applyLayoutIn: (aColorBar thickness @ (y - 0.5) extent: 3.5 @ 1) context: aBlElementBoundsUpdater.
	label applyLayoutIn: (aColorBar thickness + 6 @ (y - (size y / 2)) extent: size) context: aBlElementBoundsUpdater
]
