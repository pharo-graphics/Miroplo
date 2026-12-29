# MRPiePlot

I am a pie: values shown as wedges (`MRPieWedgePatch`), labeled with `labels:`, `percentFormat:` and `addLabels:`.

## Examples

```
MRPieChart examplePieFeatures.
MRPieChart examplePieLabels
```

## Design Rationale

- A pie is data in polar coordinates: each wedge is a range of angles at a fixed radius. So I am a plotter drawing in a polar chart (`MRAbstractPolarChart`), as a pie is a stacked bar chart in polar coordinates in the grammar of graphics. I build my wedges in data coordinates (an angle in radians @ a radius); the chart turns them with its start angle and direction (`startAngle:`, `clockwise`) and scales them with its radius limits. I draw best in a `MRPieChart`, which shows no ticks and no grid, and also in a `MRPolarChart`, with its rings.
- My wedges are polygons with a point every degree of their arc, so that exploded wedges, moved along their bisector, are drawn by the same transform: their points are computed in x and y, then turned into angles and radii.
- My texts are annotations (`MRPieLabel`) on the bisectors of the wedges; a `MRPieChart` shrinks the pie so that they stay inside it.
- Angles are in degrees, counterclockwise from the angle 0 of my chart, as matplotlib gives them.
- `percentFormat:` takes a printf string or a block; `addLabels:` takes strings, a format string or a block (`MRPieLabelSet`).
- The default colors are the ones of the palette of my chart, one per value; `colors:` gives others.

## Usage

1. `MRPiePlot class>>values:` creates me; `MRPieChart>>addPlotter:` shows me, or `liveElement` puts me in a new pie chart.
2. Each setting refreshes my wedges and my texts.
3. `whenPatch:do:` adds an interaction handler to my wedges, kept across refreshes.

## Base examples

### baseExplodedWithShadows

The hogs pulled out of the pie, with shadows, and white edges between the wedges.

![baseExplodedWithShadows](images/MRPiePlot-baseExplodedWithShadows.png)

```smalltalk
| plot chart |
plot := MRPiePlot values: #( 15 30 45 10 ).
plot
	labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
	percentFormat: '%1.1f%%';
	explode: #( 0 0.1 0 0 );
	showShadows;
	edgeColor: Color white.
chart := MRPieChart new.
chart
	addPlotter: plot;
	startAngle: 90;
	title: 'Pets'.
chart
```

### baseFrogs

Matplotlib's basic pie: labels outside, percentages inside, starting at the top.

![baseFrogs](images/MRPiePlot-baseFrogs.png)

```smalltalk
| plot chart |
plot := MRPiePlot values: #( 15 30 45 10 ).
plot
	labels: #( 'Frogs' 'Hogs' 'Dogs' 'Logs' );
	percentFormat: '%1.1f%%'.
chart := MRPieChart new.
chart
	addPlotter: plot;
	startAngle: 90.
chart
```

### baseSpamWithLegend

The values and percentages of each wedge inside, the names in a legend.

![baseSpamWithLegend](images/MRPiePlot-baseSpamWithLegend.png)

```smalltalk
| plot chart |
plot := MRPiePlot values: #( 36 24 8 12 ).
plot
	labels: #( 'spam' 'eggs' 'bacon' 'sausage' );
	hideLabels;
	addLabels: '{absval:d}\n{frac:.1%}' distance: 0.65.
chart := MRPieChart new.
chart
	addPlotter: plot;
	legend.
chart
```

## Parameters of MRPiePlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Percent format | `percentFormat:` | `-` | Write the percentage of each wedge with this printf format, such as %1.1f%%. |
| Percent distance | `percentDistance:` | `0.6` | Set the distance of the percentages from the center, as a fraction of the radius. |
| Label distance | `labelDistance:` | `1.1` | Set the distance of the labels from the center, as a fraction of the radius. |
| Labels | `hideLabels, showLabels` | `#shown` | Write the labels around the pie, or only in the legend. |
| Shadows | `hideShadows, showShadows` | `#hidden` | Draw a darker copy of each wedge below it, or not. |
| Sizes | `asFractions, normalized` | `#normalized` | Divide the values by their sum to fill the pie, or take them as fractions of the pie. |
| Edge color | `edgeColor:` | `-` | Outline the wedges in this color. |
| Line width | `lineWidth:` | `1` | Set the width of the outline of the wedges, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Percent format

Write the percentage of each wedge with this printf format, such as %1.1f%%. Shown on `baseExplodedWithShadows`.

| `percentFormat: '%1.0f%%'` |
| --- |
| ![1.0f](images/MRPiePlot-percentFormat-1.0f.png) |

### Percent distance

Set the distance of the percentages from the center, as a fraction of the radius. Shown on `baseExplodedWithShadows`.

| `percentDistance: 1.25` |
| --- |
| ![1.25](images/MRPiePlot-percentDistance-1.25.png) |

### Label distance

Set the distance of the labels from the center, as a fraction of the radius. Shown on `baseExplodedWithShadows`.

| `labelDistance: 0.6` |
| --- |
| ![0.6](images/MRPiePlot-labelDistance-0.6.png) |

### Labels

Write the labels around the pie, or only in the legend. Shown on `baseExplodedWithShadows`.

| `showLabels` | `hideLabels` |
| --- | --- |
| ![shown](images/MRPiePlot-labels-shown.png) | ![hidden](images/MRPiePlot-labels-hidden.png) |

### Shadows

Draw a darker copy of each wedge below it, or not. Shown on `baseExplodedWithShadows`.

| `hideShadows` | `showShadows` |
| --- | --- |
| ![hidden](images/MRPiePlot-shadows-hidden.png) | ![shown](images/MRPiePlot-shadows-shown.png) |

### Sizes

Divide the values by their sum to fill the pie, or take them as fractions of the pie. Shown on `baseExplodedWithShadows`.

| `normalized` | `asFractions` |
| --- | --- |
| ![normalized](images/MRPiePlot-sizes-normalized.png) | ![fractions](images/MRPiePlot-sizes-fractions.png) |

### Edge color

Outline the wedges in this color. Shown on `baseExplodedWithShadows`.

| `edgeColor: Color white` |
| --- |
| ![white](images/MRPiePlot-edgeColor-white.png) |

### Line width

Set the width of the outline of the wedges, in points. Shown on `baseExplodedWithShadows`.

| `lineWidth: 3` |
| --- |
| ![3](images/MRPiePlot-lineWidth-3.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseExplodedWithShadows`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRPiePlot-alpha-0.4.png) | ![1](images/MRPiePlot-alpha-1.png) |

## API

### instance creation (class side)

- `values: aCollectionOfNumbers`: Answer a pie of aCollectionOfNumbers, one wedge each.

### accessing

- `annotations`: Answer the texts of my label sets, one per wedge each.
- `colorCount`: Answer one color of the palette per wedge.
- `colors`
- `colors: aCollectionOfColors`: Set the colors of my wedges, used in turn when there are fewer colors than wedges.
- `edgeColor`
- `edgeColor: aColor`: Outline my wedges in aColor.
- `explode`
- `explode: aCollectionOfNumbers`: Set, for each wedge, how far it is moved away from the center along its bisector, as a fraction of the radius.
- `isNormalized`
- `labelDistance`
- `labelDistance: aNumber`: Set the distance of the labels from the center, as a fraction of the radius (1.1 by default).
- `labelSets`: Answer the label sets added with addLabels:...
- `labels`
- `labels: aCollectionOfStrings`: Set one label per wedge, written at labelDistance and shown in my legend.
- `legendEntries`: Answer an entry per labeled wedge: its label and a swatch of its color.
- `lineWidth`
- `lineWidth: aNumber`: Set the width of the outline of my wedges, in points (1 by default), shown with edgeColor:.
- `percentDistance`
- `percentDistance: aNumber`: Set the distance of the percentages from the center, as a fraction of the radius (0.6 by default).
- `percentFormat`
- `percentFormat: aStringOrBlock`: Write the percentage of each wedge at percentDistance, formatted with a printf string such as '%1.1f%%' or by a block receiving the percentage.
- `radius`
- `radius: aNumber`: Set my radius in data units (1 by default): in a pie chart, it matters only next to other pies.
- `requiredValuesOn: anAxis`: Answer the radii my wedges reach, exploded ones and shadows included, for the radius limits of my chart.
- `showsLabels`
- `showsShadows`
- `textStyle`
- `textStyle: aBlockOrNil`: aBlockOrNil receives the BlText of each label and percentage, to change its font, size or color.
- `values`
- `values: aCollectionOfNumbers`: Set the sizes of my wedges.
- `wedgeStyle`
- `wedgeStyle: aBlockOrNil`: aBlockOrNil receives each wedge (`MRPieWedgePatch`) once it is built, to change what the other settings do not: its opacity, a border of its own, ...
- `wedges`

### computing

- `cartesianAt: anAngle distance: aDistance explode: anExplode`: Answer the point at anAngle (degrees) and aDistance (a fraction of my radius) from the center of a wedge whose bisector is anAngle and that is moved anExplode along it.
- `cartesianAt: anAngle distance: aDistance from: aCenter`: Answer the point at anAngle (degrees) and aDistance (a fraction of my radius) from aCenter.
- `cartesianOffsetAt: aMidAngle explode: anExplode`: Answer the center of a wedge whose bisector is aMidAngle (degrees), moved anExplode times my radius along it.
- `colorAt: anIndex`: Answer the color of my wedge at anIndex: one of mine in turn, else the one my chart gave me, else the one of its palette.
- `compute`: Nothing to compute: my wedges are built with my patches.
- `newLabelFor: aWedge from: aLabelSet`: Answer the text of aLabelSet for aWedge, on its bisector at the distance of the set.
- `newPatches`: Answer the shadows of my wedges, when shown, then my wedges.
- `newShadowOf: aWedge`: Answer a darker, half transparent copy of aWedge, moved down right.
- `newWedgeAt: anIndex from: aStartAngle fraction: aFraction`: Answer the wedge of my value at anIndex, starting at aStartAngle (degrees) and covering aFraction of the pie, painted and given my handlers.
- `newWedges`: Answer one wedge per value, each starting where the previous one ends, from the angle 0 of my chart.
- `polarPointOf: aCartesianPoint`: Answer aCartesianPoint, in the data units of my radius, as an angle in radians @ a radius.
- `verticesFrom: aStartAngle to: anEndAngle center: aCenter offset: anOffset`: Answer the polygon of a wedge in polar data coordinates: its center, then a point every degree of its arc, all moved by anOffset (x and y).

### inspecting

- `liveElement`: Answer the figure showing me. When I have no chart yet, I am added to a pie chart of a new figure.

### labels

- `addLabels: aSource`: Write a text per wedge at 0.6 of the radius (see addLabels:distance:rotate:textStyle:) and answer the label set.
- `addLabels: aSource distance: aNumber`: Write a text per wedge at aNumber times the radius (see addLabels:distance:rotate:textStyle:) and answer the label set.
- `addLabels: aSource distance: aNumber rotate: aBoolean textStyle: aBlockOrNil`: Write a text per wedge. aSource is a collection of strings, a format string such as '{absval:d}\n{frac:.1%}', or a block receiving the wedge. aNumber is the distance from the center as a fraction of the radius. Answer the new label set.
- `allLabelSets`: Answer the label sets of my labels, when shown, and of my percentages (labels: and percentFormat:), followed by the ones added with addLabels:...

### options

- `asFractions`: Take my values as fractions of the pie: a sum below 1 leaves a gap.
- `hideLabels`: Write no label around the pie: my labels are then only in the legend, as with matplotlib's labeldistance=None.
- `hidePercentages`: Write no percentage, the default.
- `hideShadows`: Draw no shadow, the default.
- `noEdges`: Draw no outline around my wedges, the default.
- `normalized`: Divide my values by their sum to make a full pie, the default.
- `paletteColors`: Take the colors of the palette of my chart, one per wedge, the default.
- `showLabels`: Write my labels around the pie at labelDistance, the default.
- `showShadows`: Draw a darker, half transparent copy of each wedge below it, moved down right.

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
