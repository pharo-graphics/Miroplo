# MRStripPlot

I am a strip plot of a `MRChart`: for each category or position, one marker per number of its dataset, spread at random across the strip (jitter) so that equal numbers do not hide each other. Where a `MRBoxPlot` or a `MRViolinPlot` summarizes a dataset, I show every observation, and I am often drawn over them.

## Examples

```
MRStripPlot exampleThreeStrips.
MRStripPlotSeabornExamples exampleTitanic.
MRStripPlotSeabornExamples exampleTitanicSwarms
```

## Design Rationale

- I speak the vocabulary of the other plots of datasets by position (`MRBoxPlot`, `MRViolinPlot`): `values:` takes one collection of numbers per strip, `positions:` and `positionLabels:` place and name the strips, `beHorizontal` / `beVertical` choose the orientation, `dodgedAt:among:` and `groups:labels:` draw groups side by side as seaborn's hue with dodge.
- The jitter is random but reproducible: it is drawn from a generator seeded with `seed:` (42 by default), so a refresh, a test or the Studio redraws the same points. `jitter:` sets how far a point may move on each side of its strip, in data units (0.1 by default, as seaborn), and `noJitter` puts the points on a line. A dodged strip is narrower, and so is its jitter.
- A plot has one color, as the other plotters: the color of a group (seaborn's hue) is the color of its plot, which the chart takes from its palette or `color:` gives.
- Each point is a `MRMarkerPatch` whose `dataset` is the index of its strip and whose `amount` is its number, for interaction handlers.
- `swarmed` makes me a swarm plot, as seaborn's swarmplot: the points of a strip are moved across it just enough that no two markers overlap, from the smallest value up, each at the shift closest to the strip that touches no marker already placed. The room a marker takes is in pixels, so the swarm is laid out when the plot area is (`placeSwarmIn:`, once per extent and limits), by `MRSwarmMarkerPatch`es asking me for their place; `jittered` comes back to the random spread.

## Usage

1. `MRStripPlot class>>values:` or `groups:labels:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting refreshes my markers; `whenPatch:do:` adds an interaction handler kept across refreshes.

## Base examples

### baseSeabornTitanicAgeByClass

The ages of the Titanic passengers in each class, one point each: seaborn's stripplot(data=titanic, x='class', y='age').

![baseSeabornTitanicAgeByClass](images/MRStripPlotSeabornExamples-baseSeabornTitanicAgeByClass.png)

```smalltalk
| chart |
chart := MRStripPlotSeabornExamples chartOf: { ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
	   positionLabels: MRStripPlotSeabornExamples classLabels;
	   color: MRViolinPlotSeabornExamples deepColors first;
	   yourself) }.
chart
```

### baseSeabornTitanicDodged

The passengers who died and who survived side by side in each class: seaborn's hue='alive', dodge=True.

![baseSeabornTitanicDodged](images/MRStripPlotSeabornExamples-baseSeabornTitanicDodged.png)

```smalltalk
| groups chart |
groups := MRStripPlotSeabornExamples hueGroups.
groups withIndexDo: [ :each :index | each dodgedAt: index among: groups size ].
chart := (MRStripPlotSeabornExamples chartOf: groups)
	  legend;
	  yourself.
chart
```

### baseSeabornTitanicHorizontal

The same strips laid along the x axis, with a wider jitter: seaborn's stripplot(x='age', y='class', jitter=0.25).

![baseSeabornTitanicHorizontal](images/MRStripPlotSeabornExamples-baseSeabornTitanicHorizontal.png)

```smalltalk
| chart |
chart := (MRStripPlotSeabornExamples chartOf: { ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
	    positionLabels: MRStripPlotSeabornExamples classLabels;
	    color: MRViolinPlotSeabornExamples deepColors first;
	    jitter: 0.25;
	    beHorizontal;
	    yourself) })
	  xLabel: 'age';
	  yLabel: 'class';
	  yourself.
chart
```

### baseSeabornTitanicHue

The ages in each class of the passengers who died and who survived, mixed in the same strips: seaborn's hue='alive'.

![baseSeabornTitanicHue](images/MRStripPlotSeabornExamples-baseSeabornTitanicHue.png)

```smalltalk
| chart |
chart := (MRStripPlotSeabornExamples chartOf: MRStripPlotSeabornExamples hueGroups)
	  legend;
	  yourself.
chart
```

### baseSeabornTitanicOverBoxes

Small gray points over box plots without fliers, a frequent pairing in seaborn's documentation: the boxes summarize, the points show every passenger.

![baseSeabornTitanicOverBoxes](images/MRStripPlotSeabornExamples-baseSeabornTitanicOverBoxes.png)

```smalltalk
| chart |
chart := MRChart new.
chart addPlotter: ((MRBoxPlotSeabornExamples
	  seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
	  color: MRViolinPlotSeabornExamples deepColors first)
		 hideFliers;
		 positionLabels: MRStripPlotSeabornExamples classLabels;
		 yourself).
chart addPlotter: ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
	 color: (Color gray: 0.2);
	 markerSize: 3;
	 alpha: 0.6;
	 yourself).
chart := chart
	  xLabel: 'class';
	  yLabel: 'age';
	  yourself.
chart
```

### baseSeabornTitanicSwarm

The ages in each class as a swarm, the points side by side without overlapping: seaborn's swarmplot(data=titanic, x='class', y='age', size=3).

![baseSeabornTitanicSwarm](images/MRStripPlotSeabornExamples-baseSeabornTitanicSwarm.png)

```smalltalk
| chart |
chart := MRStripPlotSeabornExamples chartOf: { ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
	   positionLabels: MRStripPlotSeabornExamples classLabels;
	   color: MRViolinPlotSeabornExamples deepColors first;
	   markerSize: 3;
	   swarmed;
	   yourself) }.
chart
```

### baseSeabornTitanicSwarmDodged

The passengers who died and who survived in two swarms side by side in each class: seaborn's swarmplot with hue='alive', dodge=True.

![baseSeabornTitanicSwarmDodged](images/MRStripPlotSeabornExamples-baseSeabornTitanicSwarmDodged.png)

```smalltalk
| groups chart |
groups := MRStripPlotSeabornExamples hueGroups.
groups withIndexDo: [ :each :index |
	each
		dodgedAt: index among: groups size;
		markerSize: 3;
		swarmed ].
chart := (MRStripPlotSeabornExamples chartOf: groups)
	  legend;
	  yourself.
chart
```

### baseSeabornTitanicSwarmOverViolins

A swarm of small white points over violins: seaborn's catplot(kind='violin') with a swarmplot on top, the violins summarizing and the points showing every passenger. The swarm is the first plotter, the one the Studio sets.

![baseSeabornTitanicSwarmOverViolins](images/MRStripPlotSeabornExamples-baseSeabornTitanicSwarmOverViolins.png)

```smalltalk
| chart |
chart := MRChart new.
chart
	addPlotter: ((MRStripPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		 color: Color white;
		 edgeColor: (Color gray: 0.3);
		 lineWidth: 0.5;
		 markerSize: 3;
		 swarmed;
		 positionLabels: MRStripPlotSeabornExamples classLabels;
		 yourself);
	addPlotter: ((MRViolinPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		 widths: 0.8;
		 cut: 0;
		 hideExtrema;
		 hideInnerBox;
		 color: MRViolinPlotSeabornExamples deepColors first;
		 positionLabels: MRStripPlotSeabornExamples classLabels;
		 yourself).
chart := chart
	  xLabel: 'class';
	  yLabel: 'age';
	  yourself.
chart
```

### baseThreeStrips

Three strips of forty normally distributed numbers each.

![baseThreeStrips](images/MRStripPlot-baseThreeStrips.png)

```smalltalk
| plot chart |
plot := MRStripPlot instanceThreeStrips.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRStripPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Spread | `jittered, swarmed` | `#jittered` | Spread the points of a strip at random (strip plot), or side by side without overlapping (swarm plot). |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the strips up, or lay them along the x axis. |
| Jitter | `jitter:` | `0.1` | Spread the points of a strip at random up to this distance on each side of its position, in data units. |
| Seed | `seed:` | `42` | Draw the jitter from a random generator with this seed. |
| Marker size | `markerSize:` | `5` | Set the size of the markers, in points. |
| Color | `color:` | `-` | Fill the markers with this color. |
| Edge color | `edgeColor:` | `Color white` | Outline the markers in this color. |
| Line width | `lineWidth:` | `0` | Set the width of the outline of the markers, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Spread

Spread the points of a strip at random (strip plot), or side by side without overlapping (swarm plot). Shown on `baseThreeStrips`.

| `jittered` | `swarmed` |
| --- | --- |
| ![jittered](images/MRStripPlot-spread-jittered.png) | ![swarmed](images/MRStripPlot-spread-swarmed.png) |

### Orientation

Stand the strips up, or lay them along the x axis. Shown on `baseThreeStrips`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRStripPlot-orientation-vertical.png) | ![horizontal](images/MRStripPlot-orientation-horizontal.png) |

### Jitter

Spread the points of a strip at random up to this distance on each side of its position, in data units. Shown on `baseThreeStrips`.

| `jitter: 0` | `jitter: 0.3` |
| --- | --- |
| ![0](images/MRStripPlot-jitter-0.png) | ![0.3](images/MRStripPlot-jitter-0.3.png) |

### Seed

Draw the jitter from a random generator with this seed. Shown on `baseThreeStrips`.

| `seed: 7` |
| --- |
| ![7](images/MRStripPlot-seed-7.png) |

### Marker size

Set the size of the markers, in points. Shown on `baseThreeStrips`.

| `markerSize: 3` | `markerSize: 9` |
| --- | --- |
| ![3](images/MRStripPlot-markerSize-3.png) | ![9](images/MRStripPlot-markerSize-9.png) |

### Color

Fill the markers with this color. Shown on `baseThreeStrips`.

| `color: Color black` |
| --- |
| ![black](images/MRStripPlot-color-black.png) |

### Edge color

Outline the markers in this color. Shown on `baseThreeStrips`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRStripPlot-edgeColor-black.png) |

### Line width

Set the width of the outline of the markers, in points. Shown on `baseThreeStrips`.

| `lineWidth: 0.5` | `lineWidth: 1` |
| --- | --- |
| ![0.5](images/MRStripPlot-lineWidth-0.5.png) | ![1](images/MRStripPlot-lineWidth-1.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseThreeStrips`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRStripPlot-alpha-0.4.png) | ![1](images/MRStripPlot-alpha-1.png) |

## API

### instance creation (class side)

- `groups: someGroups labels: someStrings`: Answer one strip plot per group of someGroups, dodged side by side at the positions 1, 2, 3, ... labeled someStrings: each group holds one collection of numbers per position. Add them all to a chart, which gives each the next color of its palette. As seaborn's hue with dodge.
- `values: aCollection`: Answer strips of the data aCollection (a collection of numbers for one strip, or one collection per strip) at the positions 1, 2, 3, ...

### accessing

- `positionAxis`: Answer the axis along which my strips are placed: #x for vertical strips, #y for horizontal ones.

### accessing - data

- `positionLabels`
- `positionLabels: someStrings`: Label my positions with someStrings, one per position, instead of their numbers.
- `positions`: Answer where the strips are on the position axis: the given positions, or 1, 2, 3, ...
- `positions: aCollectionOfNumbers`: Set where the strips are on the position axis, one per strip (1, 2, 3, ... by default).
- `values`: Answer my datasets, one collection of numbers per strip.
- `values: aCollection`: Set the data: a collection of numbers for one strip, or one collection of numbers per strip.

### accessing - options

- `dodgedAt: anIndex among: aCount`: Make me the strip plot anIndex of aCount drawn side by side at the same positions: each takes 1/aCount of 0.8, shifted so that the group is centered on the position. As seaborn's hue with dodge.
- `jitter`
- `jitter: aNumber`: Spread the points of a strip at random up to aNumber on each side of its position, in data units (0.1 by default), so that equal values do not hide each other. As seaborn's jitter.
- `seed`
- `seed: anInteger`: Draw the jitter from a random generator seeded with anInteger (42 by default): the same seed gives the same points.

### accessing - style

- `color`: Answer the color of my markers: the given one, else the one my chart gave me, else the first one of its palette.
- `color: aColor`: Fill my markers with aColor instead of the color my chart gives me.
- `edgeColor`
- `edgeColor: aColor`: Outline the markers in aColor (white by default), when lineWidth is not 0.
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the outline of the markers in points (0 by default: no outline).
- `marker`
- `marker: aMarker`: Draw the points with aMarker (`MRMarker circle` by default).
- `markerSize`
- `markerSize: aNumberOfPoints`: Set the size of the markers in points (5 by default, as seaborn's size).

### axes

- `legendEntries`: Answer my label with a marker of my color.
- `managedTicksOn: anAxis`: Answer a tick at each of my positions on my position axis, labeled by my position labels, else by the position.
- `requiredValuesOn: anAxis`: Answer half a unit around my extreme positions on my position axis, so that even a single strip looks right.
- `stickyValuesOn: anAxis`: Answer my required values on my position axis: autoscaling adds no margin beyond them.

### computing

- `drawnPositionAt: anIndex`: Answer where the strip anIndex is drawn: its position, shifted when I am dodged among other strip plots.

### layout

- `pixelAlongOf: aMarker in: aTransform`: Answer the pixel coordinate of aMarker along the value axis.
- `placeSwarm: someMarkers in: aTransform`: Give each of someMarkers, one strip, the smallest shift across the strip at which it overlaps none of the markers placed before it.
- `placeSwarmIn: aTransform`: Move each marker across its strip, in pixels, so that it overlaps no marker of its strip already placed, the markers being placed from the smallest value: once per extent and limits of the plot area.
- `shiftAt: aNumber diameter: aDiameter among: somePlaced`: Answer the shift, closest to 0, of a marker at aNumber along the value axis that keeps it aDiameter away from each placed marker (along -> shift): 0, or a shift touching one of the placed markers near it.

### options

- `beHorizontal`: Lay the strips along the x axis, their positions on the y axis.
- `beVertical`: Stand the strips up, their positions on the x axis, the default.
- `jittered`: Spread the points of a strip at random across it (see jitter:), as seaborn's stripplot, the default.
- `noJitter`: Put the points of a strip on its position, on a line.
- `swarmed`: Move the points of a strip across it just enough that no two markers overlap, as seaborn's swarmplot: the shape of the swarm shows the distribution. The jitter is not used.

### testing

- `isHorizontal`
- `isSwarmed`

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
