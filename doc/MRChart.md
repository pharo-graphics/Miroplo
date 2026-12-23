# MRChart

I am a plot area with its ticks, title and legend. I hold plotters (`MRPlotter`), such as a `MRHistogram`, a `MRScatterPlot`, a `MRLine`, a `MRBoxPlot`, a `MRStemPlot`, a `MRDensityPlot`, a `MRErrorBar`, a `MRStairs`, a `MRFillBetween`, a `MRStackPlot`, a `MRViolinPlot`, a `MRHexbin` or a `MRHeatmap` added by `addPlotter:`, or a `MRBarPlot` added by `barXValues:heightValues:` or `barhYValues:widthValues:`, compute the limits and scales of the data from them, and show their patches in my `MRPlotArea` through a `MRDataTransform`.

## Base examples

### basePenguinMasses

A chart of the penguins of each species below and above their average body mass.

![basePenguinMasses](images/MRChart-basePenguinMasses.png)

```smalltalk
| chart |
chart := MRChart new.
chart addPlotter: MRBarPlot basePenguinMasses.
chart
```

## Parameters of MRChart

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Title | `title:` | `-` | Set the title shown above my plot area; a line break gives a title on several lines. |
| Legend | `legend` | `false` | Show a legend with the label of each dataset that has one. |
| Grid | `grid:` | `false` | Show or hide lines across the plot area at each tick. |
| X scale | `xScale:` | `#linear` | Set #linear or #log. |
| Y scale | `yScale:` | `#linear` | Set #linear or #log. |
| X ticks | `hideXTicks, showXTicks` | `true` | Show or hide the ticks of the x axis, mark and label. |
| Y ticks | `hideYTicks, showYTicks` | `true` | Show or hide the ticks of the y axis, mark and label. |
| Y zero line | `hideYZeroLine, showYZeroLine` | `false` | Draw a line at the value 0 of the y axis, above the plots: the base of bars going up and down. |

### Title

Set the title shown above my plot area; a line break gives a title on several lines. Shown on `basePenguinMasses`.

| `title: 'Penguins'` |
| --- |
| ![Penguins](images/MRChart-title-Penguins.png) |

### Legend

Show a legend with the label of each dataset that has one. Shown on `basePenguinMasses`.

| (default) | `legend` |
| --- | --- |
| ![false](images/MRChart-legend-false.png) | ![true](images/MRChart-legend-true.png) |

### Grid

Show or hide lines across the plot area at each tick. Shown on `basePenguinMasses`.

| `grid: false` | `grid: true` |
| --- | --- |
| ![false](images/MRChart-grid-false.png) | ![true](images/MRChart-grid-true.png) |

### X scale

Set #linear or #log. Shown on `basePenguinMasses`.

| `xScale: #linear` | `xScale: #log` |
| --- | --- |
| ![linear](images/MRChart-xScale-linear.png) | ![log](images/MRChart-xScale-log.png) |

### Y scale

Set #linear or #log. Shown on `basePenguinMasses`.

| `yScale: #linear` | `yScale: #log` |
| --- | --- |
| ![linear](images/MRChart-yScale-linear.png) | ![log](images/MRChart-yScale-log.png) |

### X ticks

Show or hide the ticks of the x axis, mark and label. Shown on `basePenguinMasses`.

| `hideXTicks` | `showXTicks` |
| --- | --- |
| ![false](images/MRChart-xTicksShown-false.png) | ![true](images/MRChart-xTicksShown-true.png) |

### Y ticks

Show or hide the ticks of the y axis, mark and label. Shown on `basePenguinMasses`.

| `hideYTicks` | `showYTicks` |
| --- | --- |
| ![false](images/MRChart-yTicksShown-false.png) | ![true](images/MRChart-yTicksShown-true.png) |

### Y zero line

Draw a line at the value 0 of the y axis, above the plots: the base of bars going up and down. Shown on `basePenguinMasses`.

| `hideYZeroLine` | `showYZeroLine` |
| --- | --- |
| ![false](images/MRChart-yZeroLineShown-false.png) | ![true](images/MRChart-yZeroLineShown-true.png) |
