# MRClusterMap

I am a cluster map: a heatmap whose rows and columns are ordered by their hierarchical clustering, with the dendrogram of the rows on its left and of the columns above it, as seaborn's clustermap. I show which rows and which columns are alike, and how.

## Examples

```
MRClusterMap exampleFlights
```

## Design Rationale

- The clustering itself belongs to the heatmap (`MRHeatmapPlot>>clusterRows`, `clusterColumns`, computed by `MRHierarchicalClustering`): a clustered heatmap alone needs no new plot. I am the `MRCompositeChart` adding the dendrograms, which need charts of their own beside the heatmap.
- Like `MRJointPlot`, my charts share limits with the heatmap chart (`MRChart>>shareXOf:`, `shareY:of:`) and have fixed margins so that each leaf of a dendrogram is on its row or column; the row names stand between the row dendrogram and the heatmap, where seaborn puts them on the right.
- The dendrograms are drawn with one `MRLinePlot` per merge (`MRHierarchicalClustering>>linksAt:`), the row one turned so that its root is on the left.
- In the Studio, the Chart section edits my own settings (clustering of rows and columns, ratio, title) and the Plot section the heatmap.

## Usage

1. `MRClusterMap class>>of:` creates me around a heatmap or a chart holding one, clustering both its rows and columns; I am shown as a chart (see `MRCompositeChart`).
2. `keepRowOrder`, `keepColumnOrder`, `clusterRows` and `clusterColumns` change the heatmap and draw the dendrograms again.

## Base examples

### baseSeabornFlights

The months and the years of the flights, each ordered by their clustering: seaborn's clustermap(flights).

![baseSeabornFlights](images/MRClusterMap-baseSeabornFlights.png)

```smalltalk
| chart |
chart := MRClusterMap instanceFlights.
chart
```

### baseSeabornFlightsRowsClustered

The months ordered by their clustering, the years kept in order: seaborn's clustermap(flights, col_cluster=False).

![baseSeabornFlightsRowsClustered](images/MRClusterMap-baseSeabornFlightsRowsClustered.png)

```smalltalk
| chart |
chart := MRClusterMap instanceFlights
	  keepColumnOrder;
	  yourself.
chart
```

## Parameters of MRClusterMap

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Rows | `clusterRows, keepRowOrder` | `#clustered` | Order the rows by their clustering and draw their dendrogram, or keep their order. |
| Columns | `clusterColumns, keepColumnOrder` | `#clustered` | Order the columns by their clustering and draw their dendrogram, or keep their order. |
| Ratio | `ratio:` | `4` | Make the heatmap this many times as wide and high as the dendrograms. |
| Title | `title:` | `''` | Set the title shown above all the charts. |

### Rows

Order the rows by their clustering and draw their dendrogram, or keep their order. Shown on `baseSeabornFlights`.

| `clusterRows` | `keepRowOrder` |
| --- | --- |
| ![clustered](images/MRClusterMap-rows-clustered.png) | ![kept](images/MRClusterMap-rows-kept.png) |

### Columns

Order the columns by their clustering and draw their dendrogram, or keep their order. Shown on `baseSeabornFlights`.

| `clusterColumns` | `keepColumnOrder` |
| --- | --- |
| ![clustered](images/MRClusterMap-columns-clustered.png) | ![kept](images/MRClusterMap-columns-kept.png) |

### Ratio

Make the heatmap this many times as wide and high as the dendrograms. Shown on `baseSeabornFlights`.

| `ratio: 2` |
| --- |
| ![2](images/MRClusterMap-ratio-2.png) |

### Title

Set the title shown above all the charts. Shown on `baseSeabornFlights`.

| `title: 'Penguins'` |
| --- |
| ![Penguins](images/MRClusterMap-title-Penguins.png) |

## API

### instance creation (class side)

- `of: aChartOrHeatmap`: Answer a cluster map of aChartOrHeatmap, a heatmap or a chart holding one: its rows and columns ordered by their hierarchical clustering, with their dendrograms on its left and above it (seaborn's clustermap).

### accessing

- `columnDendrogramChart`: Answer the chart above the heatmap, drawing the dendrogram of its columns.
- `heatmap`: Answer the heatmap whose rows and columns I cluster.
- `mainChart`: Answer the chart of my heatmap.
- `rowDendrogramChart`: Answer the chart on the left of the heatmap, drawing the dendrogram of its rows.

### configuring

- `clusterColumns`: Order the columns of my heatmap by their clustering and draw its dendrogram, the default.
- `clusterRows`: Order the rows of my heatmap by their clustering and draw its dendrogram, the default.
- `keepColumnOrder`: Show the columns of my heatmap in their order, without their dendrogram.
- `keepRowOrder`: Show the rows of my heatmap in their order, without their dendrogram.
- `ratio: aNumber`: Make the heatmap aNumber times as wide and as high as the dendrograms (4 by default, as seaborn's dendrogram_ratio of 0.2).

## API inherited from MRCompositeChart

### composites (class side)

- `hostedPlotterClasses`: Answer the plotter classes that can stand in my main chart, asking each of them.
- `showsPairsOfValues`: Answer whether my main chart shows points (x, y), so that the plotters doing so can stand in it (see `MRPlotter class>>canBeDisplayedIn:`).

### studio (class side)

- `baseExamples`: Answer my class-side methods marked <baseExample>, sorted by selector: the Studio and the documentation start from them.
- `editsMainPlot`: Answer whether the Studio edits the plot of my main chart beside my own settings: true when my main chart stands for me, as in a joint plot.
- `readsTables`: Answer false: I am built around a chart, not from a table.
- `summary`: Answer the first paragraph of my comment, then the plotters that can stand in my main chart, asking each of them (see `hostedPlotterClasses`).

### accessing

- `charts`: Answer my charts.
- `mainChart`: Answer the chart standing for me: the one whose plotters the Studio edits.
- `palette`: Answer the palette of my main chart.
- `palette: anEnumeratedPalette`: Give anEnumeratedPalette to all my charts.
- `plotters`: Answer the plotters of my main chart: a figure and the Studio take me for a chart.
- `title`: Answer the title shown above all my charts.
- `title: aString`: Set the title shown above all my charts.
- `xLabel: aString`: Set the title of the x axis of my main chart.
- `yLabel: aString`: Set the title of the y axis of my main chart.

### configuring

- `legend`: Show the legend of my main chart.

### displaying

- `figure`: Answer a figure of one cell holding me.
- `saveAsPNG: aFileReference extent: aPoint`: Save me alone, aPoint pixels large, as a PNG in aFileReference. Answer the file.
- `show: aTitle`: Open a window showing me alone. Answer its space.

### testing

- `isChart`: Answer true: I stand where a chart does, in a figure cell or in the Studio.
