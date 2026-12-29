# MRTreeMapPlot

I am a tree map: a tree of objects shown as nested boxes (`MRTreeMapPatch`), the area of each object without children being its value, and the area of the others the sum of the objects in them. The boxes are labeled (`MRTreeMapLabel`) and colored by branch, by a block (`colorsBy:`) or by a number through a color map (`colorValuesBy:`).

## Examples

```
MRTreeMapChart exampleAmounts.
MRTreeMapChart exampleClassesOfPackage.
MRTreeMapChart exampleColorBar
```

## Design Rationale

- I am a plotter drawing in a `MRTreeMapChart`, as the other plotters draw in their charts, instead of being an element of my own: so I have a title, a legend, a background and a color bar as every chart, and the Studio describes me.
- My tree is given by blocks (`roots:children:values:`), as in Roassal and in Plotly's `labels`/`parents`/`values`: any objects (packages, classes, files) can be shown without being converted. Symbols can be given as blocks.
- The boxes are laid out by `MRSquarifier`, level by level, in pixels and not in data coordinates: the room of a box depends on the padding (`padding:`, Plotly's tiling pad) and on the labels of the boxes around it, which have a size in pixels. So my patches ask me for their rectangle when they are measured (`MRTreeMapPatch>>pixelBoundsWith:`), and I lay the whole tree out once per extent of the plot area (`placeIn:`). Their data bounds are kept as fractions of the plot area.
- A label is shown only when it fits in its box; a branch keeps its label at its top left, above its inner boxes, which take the room of a hidden label.
- The leaves take the color of their branch (the colors of the palette of my chart, or `colors:`), and the boxes holding others a lighter one, or a grey when the colors are not the ones of the branches. `paletteColors` comes back to the colors of the branches.
- An object whose value is 0 has no box; a negative value is an error.

## Usage

1. `MRTreeMapPlot class>>roots:children:values:`, `values:` or `values:labels:` creates me; `MRTreeMapChart>>addPlotter:` shows me, or `liveElement` puts me in a new tree map chart.
2. Each setting refreshes my patches and their labels.
3. `whenPatch:do:` adds an interaction handler to my boxes, kept across refreshes; the handler receives the event and the box, whose `object` and `amount` tell what it shows.

## Base examples

### baseAmounts

Seven labeled amounts, each one shown by the area of a box.

![baseAmounts](images/MRTreeMapPlot-baseAmounts.png)

```smalltalk
| chart |
chart := MRTreeMapChart with: MRTreeMapPlot instanceAmounts title: 'Projects'.
chart
```

### baseClassesOfPackage

The classes of a package by lines of code, in the boxes and the colors of their tags.

![baseClassesOfPackage](images/MRTreeMapPlot-baseClassesOfPackage.png)

```smalltalk
| chart |
chart := MRTreeMapChart with: MRTreeMapPlot instanceClassesOfPackage title: 'Classes by tag'.
chart
```

### baseMethodsByColor

The classes of a package: their areas are their lines of code, their colors their numbers of methods, told by a color bar.

![baseMethodsByColor](images/MRTreeMapPlot-baseMethodsByColor.png)

```smalltalk
| plot chart |
plot := MRTreeMapPlot instanceMethodsByColor.
chart := MRTreeMapChart with: plot title: 'Lines of code and methods'.
(chart addColorBarFor: plot) label: 'methods'.
chart
```

## Parameters of MRTreeMapPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Labels | `hideLabels, showLabels` | `#shown` | Write the label of each box that has room for it, or none. |
| Padding | `padding:` | `3` | Set the space in pixels between a box and the boxes in it. |
| Edge color | `edgeColor:` | `Color white` | Outline the boxes in this color. |
| Line width | `lineWidth:` | `0.5` | Set the width of the outline of the boxes, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Labels

Write the label of each box that has room for it, or none. Shown on `baseAmounts`.

| `showLabels` | `hideLabels` |
| --- | --- |
| ![shown](images/MRTreeMapPlot-labels-shown.png) | ![hidden](images/MRTreeMapPlot-labels-hidden.png) |

### Padding

Set the space in pixels between a box and the boxes in it. Shown on `baseAmounts`.

| `padding: 8` |
| --- |
| ![8](images/MRTreeMapPlot-padding-8.png) |

### Edge color

Outline the boxes in this color. Shown on `baseAmounts`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRTreeMapPlot-edgeColor-black.png) |

### Line width

Set the width of the outline of the boxes, in points. Shown on `baseAmounts`.

| `lineWidth: 2` |
| --- |
| ![2](images/MRTreeMapPlot-lineWidth-2.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseAmounts`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRTreeMapPlot-alpha-0.4.png) | ![1](images/MRTreeMapPlot-alpha-1.png) |

## API

### instance creation (class side)

- `ownPackage`: Answer a tree map of my package: its tags, then their classes by number of lines of code.
- `roots: aCollection children: aBlock values: anotherBlock`: Answer a tree map of the objects aCollection and those in them: aBlock answers the objects in an object, and anotherBlock the value of an object without any, its area. Symbols can be given as blocks.
- `values: aCollectionOfNumbers`: Answer a tree map with one box per number.
- `values: aCollectionOfNumbers labels: aCollectionOfStrings`: Answer a tree map with one box per number, labeled by the string at the same index.

### accessing

- `annotations`: Answer the labels of my patches, when shown.
- `boxes`: Answer all my patches, each one followed by the patches in it.
- `branchPatches`: Answer the patches of the branches of my tree, which take the colors of the palette: my root patches, or the patches in a single one.
- `colorScale`: Answer what maps the numbers of colorValuesBy: to colors.
- `colors`
- `labelsBy: aBlock`: Set the block answering the label of an object (its asString by default). A symbol can be given as block.
- `leaves`: Answer my patches that hold no other patch.
- `rootPatches`: Answer the patches of my roots.
- `roots`: Answer the objects at the top of my tree.

### accessing - colors

- `colorAt: anIndex`: Answer the color of the branch at anIndex: one of mine in turn, else the one my chart gave me, else the one of its palette.
- `colorMap: aPaletteOrBlock`: Set what maps the numbers of colorValuesBy: to colors: a `MRInterpolatedPalette` (viridis by default), or a block from a fraction between 0 and 1 to a color.
- `colorOfLeaf: aPatch`: Answer the color of aPatch, which holds no other patch: the one of colorsBy:, else the one of the number of colorValuesBy:, else the one of its branch.
- `colorOfPatch: aPatch`: Answer the color of aPatch: for a leaf, the one of colorsBy:, of colorValuesBy: or of its branch; for the box of other boxes, a lighter one, or a grey when the colors are not the ones of the branches.
- `colorValuesBy: aBlock`: Color each object that holds no other object by the number aBlock answers for it, through my color map, as MRScatterPlot>>colorValues:. A color bar can then tell the numbers (MRChart>>addColorBarFor:).
- `colors: aCollectionOfColors`: Set the colors of my branches, used in turn when there are fewer colors than branches.
- `colorsBy: aBlock`: Color each object that holds no other object with the color aBlock answers for it.
- `vMax: aNumber`: Set the number mapped to the end of the color map.
- `vMin: aNumber`: Set the number mapped to the start of the color map.

### accessing - style

- `edgeColor`
- `edgeColor: aColor`: Outline the boxes in aColor (white by default).
- `lineWidth`
- `lineWidth: aNumber`: Set the width of the outline of the boxes in points (0.5 by default).
- `padding`
- `padding: aNumber`: Set the space in pixels between a box and the boxes in it (3 by default), as Plotly's tiling pad.

### axes

- `colorCount`: Answer one color of the palette per branch.
- `legendEntries`: Answer an entry per branch when the leaves take its color: its label and a swatch of its color.
- `requiredValuesOn: anAxis`: Answer 0 and 1: my patches fill the plot area, whose data coordinates go from 0 to 1 on both axes.
- `showsNumbersByColors`: Answer whether colorValuesBy: gives my colors: I can then have a color bar.

### layout

- `innerRectangleOf: aPatch`: Answer the rectangle of the patches in aPatch, below its label when it is shown. It is empty when the padding takes all the room.
- `place: aCollectionOfPatches in: aRectangle of: anExtent`: Share aRectangle between aCollectionOfPatches, then each patch between those in it, below its label.
- `placeIn: anExtent`: Share a plot area of anExtent between my patches, once per extent: the room of each patch depends on the padding and the labels of the patches around it.

### options

- `automaticLimits`: Map the smallest and the largest numbers of colorValuesBy: to the ends of the color map, the default.
- `hideLabels`: Write no label in the boxes.
- `paletteColors`: Color the objects by their branches, in the colors of the palette of my chart, the default.
- `showLabels`: Write the label of each box that has room for it, the default.

### testing

- `hasBranchColors`: Answer whether my leaves take the colors of their branches.
- `showsLabels`

## API inherited from MRPlotter

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer whether my instances can stand in the main chart of a composite chart of aCompositeClass (see `MRCompositeChart`). By default they cannot: the plotters showing pairs of values answer what the composite needs.

### studio (class side)

- `firstParagraph`: Answer the first paragraph of my comment, which says what I am.
- `summary`: Answer the first paragraph of my comment, which says what I am, then the composite charts I can stand in, asking them at the time (see `canBeDisplayedIn:`).

### testing (class side)

- `readsTables`: Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane.

### accessing

- `alpha`: Answer the opacity of my patches, from 0 to 1.
- `annotations`: Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them.
- `chart`
- `chart: aChart`
- `patches`: Answer the patches I currently draw.

### accessing - style

- `alpha: aNumber`: Set the opacity of my patches, between 0 (transparent) and 1 (opaque).
- `label: aStringOrCollection`: Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets.

### axes

- `allPatches`: Answer all my patches, as a flat collection.
- `aspectRatio`: Answer the ratio of the width to the height that my chart must give its plot area, or nil to let it fill the room.
- `colorCount`: Answer how many colors of the palette of my chart I take.
- `defaultColors: aCollectionOfColors`: Set the colors my chart gives me from its palette, one per color I need (colorCount).
- `invertedAxes`: Answer the axes (#x, #y) I turn around: their values go down to the left or to the top, unless the limits of my chart are given.
- `legendEntries`: Answer my legend entries: associations from a label to a swatch element.
- `logAxes`: Answer the axes (#x, #y) I put on a log scale.
- `managedTicksOn: anAxis`: Answer the ticks I place on anAxis, as location -> label associations, or nil to let my chart choose them.
- `palette`: Answer the palette of my chart, or the default one while I am in no chart.
- `requiredValuesOn: anAxis`: Answer values on anAxis (#x or #y) that autoscaling must cover besides my patches.
- `showsNumbersByColors`: Answer whether the colors of my patches show numbers, on the `MRColorScale` answered by colorScale: I can then have a color bar.
- `stickyValuesOn: anAxis`: Answer the values autoscaling margins must not go past on anAxis (#x or #y).

### composites

- `colorOfPoints`: Answer the color standing for my data, for the marginal plots of a composite chart: the first color my chart gave me, or the first of my palette.

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### options

- `opaque`: Draw my patches opaque, without changing the transparency of their colors, the default.

### testing

- `fillsPlotArea`: Answer whether my patches cover my whole plot area, leaving no room for a legend inside it: the automatic legend location then puts it beside.
- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
