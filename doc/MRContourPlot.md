# MRContourPlot

I am a contour plot of a `MRChart`: the regions of a grid of values z where z is above given levels, filled one over the other (matplotlib's contourf) or drawn as contour lines (contour). I show a surface, a function of two variables, seen from above.

![MRContourPlot](images/overview-MRContourPlot.png)

Part of [Miroplo](README.md): [MiroploOverview](MiroploOverview.md) tells how figures, charts, composite charts and plotters share the work; [MiroploImplementationConcerns](MiroploImplementationConcerns.md) covers what they have in common.

## Quick start

The filled contours of a function of x and y, sampled on a grid: xValues:yValues:function: computes the values.

![baseQuickStart](images/MRContourPlot-baseQuickStart.png)

```smalltalk
| plot chart |
plot := (MRContourPlot
	   xValues: (MRPlotter linspaceFrom: -3 to: 3 count: 61)
	   yValues: (MRPlotter linspaceFrom: -2 to: 2 count: 41)
	   function: [ :x :y | (x squared + y squared) negated exp ])
	  levels: 8;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Configuring MRContourPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Display | `displayedAsAreas, displayedAsOutlines` | `#areas` | Fill the region above each level, or draw the contour lines only. |
| Levels | `levels:` | `8` | Draw this many levels, evenly spread between the smallest and the largest z. |
| Color | `color:` | `-` | Draw the levels in this color instead of a color map: the lines in it, the areas from a light tint to it. |
| Line width | `lineWidth:` | `1` | Set the width of the contour lines, in points. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Display

Fill the region above each level, or draw the contour lines only. Shown on `basePeakAndPit`.

| `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- |
| ![areas](images/MRContourPlot-display-areas.png) | ![outlines](images/MRContourPlot-display-outlines.png) |

### Levels

Draw this many levels, evenly spread between the smallest and the largest z. Shown on `basePeakAndPit`.

| `levels: 4` | `levels: 16` |
| --- | --- |
| ![4](images/MRContourPlot-levels-4.png) | ![16](images/MRContourPlot-levels-16.png) |

### Color

Draw the levels in this color instead of a color map: the lines in it, the areas from a light tint to it. Shown on `basePeakAndPit`.

| `color: Color black` |
| --- |
| ![black](images/MRContourPlot-color-black.png) |

### Line width

Set the width of the contour lines, in points. Shown on `basePeakAndPit`.

| `lineWidth: 2.5` |
| --- |
| ![2.5](images/MRContourPlot-lineWidth-2.5.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `basePeakAndPit`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRContourPlot-alpha-0.4.png) | ![1](images/MRContourPlot-alpha-1.png) |

## More examples

### basePeakAndPit

A peak and a pit filled by viridis, with a color bar of the levels.

![basePeakAndPit](images/MRContourPlot-basePeakAndPit.png)

```smalltalk
| chart plot |
plot := MRContourPlot instancePeakAndPit.
chart := MRChart new.
chart addPlotter: plot.
(chart addColorBarFor: plot) label: 'z'.
chart
```

### basePeakAndPitOutlined

The same grid as black contour lines over 14 filled levels, as matplotlib's contourf then contour. The filled levels are the first plotter, the one the Studio sets.

![basePeakAndPitOutlined](images/MRContourPlot-basePeakAndPitOutlined.png)

```smalltalk
| chart |
chart := MRChart new.
chart
	addPlotter: (MRContourPlot instancePeakAndPit
		 levels: 14;
		 yourself);
	addPlotter: (MRContourPlot instancePeakAndPit
		 displayedAsOutlines;
		 color: Color black;
		 lineWidth: 0.75;
		 yourself).
chart
```

## Design

### Examples

```
MRContourPlot exampleVariations
```

### Design Rationale

- The grid is given as matplotlib's: x values, y values and one row of z per y value (`xValues:yValues:zValues:`), or by a block (`xValues:yValues:function:`). The levels are a count evenly spread between the ends (`levels:`, 8 by default) or given values (`levelValues:`, `automaticLevels` to come back).
- Each level is one `MRContourPatch` holding all the rings `MRContourFinder` finds for it, filled by the even-odd rule: a region with holes (around a pit) is painted exactly, and the higher levels painted over the lower ones give the bands. Filled, a base patch paints the grid under the lowest level, as contourf.
- The rings are closed along the side of the grid so that regions reaching it can be filled; drawn as lines, the segments along the side are left out.
- Colors come from a color map (`colorMap:`, viridis by default; a color bar can show it, `showsNumbersByColors`), or from one color (`color:`): the lines in it, the areas from a light tint to it, darker for higher levels.
- `displayedAsAreas` / `displayedAsOutlines` are the messages of `MRDensityPlot`.

### Usage

1. `MRContourPlot class>>xValues:yValues:zValues:` creates me; `MRChart>>addPlotter:` shows me, `MRChart>>addColorBarFor:` adds my color bar.
2. Each setting recomputes my levels and contours. `MRBivariateDensityPlot` computes its grid from points.

## API

### instance creation (class side)

- `xValues: someXs yValues: someYs function: aBlock`: Answer the contours of aBlock, from x and y to z, on the grid of someXs and someYs.
- `xValues: someXs yValues: someYs zValues: someRows`: Answer the contours of the grid: one row of z values per y value, one z value per x value in each row.

### accessing

- `levels`: Answer the values of z whose contours I draw, increasing.

### accessing - data

- `xValues`
- `xValues: someXs yValues: someYs zValues: someRows`: Set the grid: one row of z values per y value, one z value per x value in each row, as matplotlib's contour(X, Y, Z).
- `yValues`
- `zValues`

### accessing - style

- `color`: Answer my color, or the one my chart gave me.
- `color: aColor`: Draw every level in aColor when outlined, and the filled levels from white to aColor, instead of my color map.
- `colorMap: aPaletteOrBlock`: Color the levels by a color map: a `MRInterpolatedPalette` (viridis by default) or a block from a fraction between 0 and 1 to a color.
- `colorScale`: Answer what maps the levels to colors.
- `levelColorAt: anIndex`: Answer the color of a level, 0 being the grid under the lowest one: from my color map, or, with one color, that color for the lines and a ramp from a light tint to it for the areas, the higher levels the darker.
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the contour lines, in points (1 by default).

### axes

- `legendEntries`: Answer my label and a swatch of my color, when I have a label.
- `showsNumbersByColors`: Answer whether my colors tell the levels, by my color map: I can then have a color bar.

### computing

- `automaticLevelValues`: Answer my level count of values evenly spread between the smallest and the largest z, ends excluded.

### options

- `automaticLevels`: Choose the levels from their count again (see levels:), the default.
- `displayedAsAreas`: Fill the region above each level, the higher levels over the lower ones, as matplotlib's contourf; the default. As MRDensityPlot>>displayedAsAreas.
- `displayedAsOutlines`: Draw the contour lines only, as matplotlib's contour.
- `levelValues: someNumbers`: Draw the contours of these values of z.
- `levels: anInteger`: Draw anInteger levels, evenly spread between the smallest and the largest z, ends excluded (8 by default).

### testing

- `fillsBelowLowestLevel`: Answer whether, filled, I paint the grid under the lowest level too, as matplotlib's contourf.
- `isFilled`

## API inherited from MRPlotter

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

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### options

- `opaque`: Draw my patches opaque, without changing the transparency of their colors, the default.

### testing

- `fillsPlotArea`: Answer whether my patches cover my whole plot area, leaving no room for a legend inside it: the automatic legend location then puts it beside.
- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
