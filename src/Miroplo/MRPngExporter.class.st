"
I export a figure as a PNG image at any scale, the scale coming from the dots per inch of `MRFigure>>saveAsPNG:dpi:`.

## Examples

```
MRFigure exampleTwoByTwo
```

## Design Rationale

- `BAExporter>>export` scales the drawing (`pathScale:`) but lets the canvas keep a clipping rectangle of its own size in pixels, while `BlElement>>aeDrawOn:` compares it with element bounds before scaling: at a scale below 1, every element beyond that fraction of the figure is not drawn. I give the canvas a clipping rectangle of the unscaled extent.
- I am a workaround: once `BAExporter>>export` sets the clipping rectangle itself, `MRFigure>>saveAsPNG:dpi:` can go back to `BAExporter png` and I can be removed.

## Usage

1. `MRFigure>>saveAsPNG:dpi:` creates me with the scale and hands me to `MRFigure>>save:in:`, which exports once.
"
Class {
	#name : 'MRPngExporter',
	#superclass : 'BAPngExporter',
	#category : 'Miroplo-Core-Figure',
	#package : 'Miroplo',
	#tag : 'Core-Figure'
}

{ #category : 'private' }
MRPngExporter >> newCanvas: anExtent [
	"Answer a canvas of anExtent pixels whose clipping rectangle covers my element before scaling, so that every element of it is drawn."

	^ (super newCanvas: anExtent)
		  clippingRectangle: (0 @ 0 extent: anExtent / self scale);
		  yourself
]
