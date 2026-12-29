<p align="center">
  <img alt="Miroplo" src="doc/logo/miroplo-logo.svg" width="220" />
</p>

# Miroplo

<a href="https://www.pharo.org">
    <img alt="Pharo" src="https://img.shields.io/static/v1?style=for-the-badge&message=Pharo&color=3297d4&logo=Harbor&logoColor=FFFFFF&label=" />
</a>

Pay attention this is a proof of concept. We are not sure to keep it. 

A matplotlib-like plotting library for [Bloc](https://github.com/pharo-graphics/Bloc): figures, axes and plotters
for pie charts, histograms, scatter plots, line plots and box plots, with interactive patches and SVG, PDF and
PNG export.  Main design is based on matplotlib but we will revise. .

Plan:
- get the important plots
- refactor, refactor, refactor by confronting with Roassal.
- separate DSL from core entities.
- Avoid dsl inside strings.
- Minimize isNil, exception, asArray
- More pharoism
- Get uniform options such as beHorizontal, beVertical
- Legend as a first class object
- More metadescription


Miroplo depends on [Bloc](https://github.com/pharo-graphics/Bloc) and [Rainbows](https://github.com/pharo-graphics/Rainbows), which holds the color palettes.

## Gallery

<table>
  <tr><td align="center"><a href="#mrbarplot"><img src="doc/images/overview-MRBarPlot.png" width="180" alt="MRBarPlot" /><br/>MRBarPlot</a></td><td align="center"><a href="#mrhistogramplot"><img src="doc/images/overview-MRHistogramPlot.png" width="180" alt="MRHistogramPlot" /><br/>MRHistogramPlot</a></td><td align="center"><a href="#mrlineplot"><img src="doc/images/overview-MRLinePlot.png" width="180" alt="MRLinePlot" /><br/>MRLinePlot</a></td><td align="center"><a href="#mrscatterplot"><img src="doc/images/overview-MRScatterPlot.png" width="180" alt="MRScatterPlot" /><br/>MRScatterPlot</a></td></tr>
  <tr><td align="center"><a href="#mrregressionplot"><img src="doc/images/overview-MRRegressionPlot.png" width="180" alt="MRRegressionPlot" /><br/>MRRegressionPlot</a></td><td align="center"><a href="#mrdotintervalplot"><img src="doc/images/overview-MRDotIntervalPlot.png" width="180" alt="MRDotIntervalPlot" /><br/>MRDotIntervalPlot</a></td><td align="center"><a href="#mrdumbbellplot"><img src="doc/images/overview-MRDumbbellPlot.png" width="180" alt="MRDumbbellPlot" /><br/>MRDumbbellPlot</a></td><td align="center"><a href="#mrstairsplot"><img src="doc/images/overview-MRStairsPlot.png" width="180" alt="MRStairsPlot" /><br/>MRStairsPlot</a></td></tr>
  <tr><td align="center"><a href="#mrstemplot"><img src="doc/images/overview-MRStemPlot.png" width="180" alt="MRStemPlot" /><br/>MRStemPlot</a></td><td align="center"><a href="#mrfillbetweenplot"><img src="doc/images/overview-MRFillBetweenPlot.png" width="180" alt="MRFillBetweenPlot" /><br/>MRFillBetweenPlot</a></td><td align="center"><a href="#mrstackplot"><img src="doc/images/overview-MRStackPlot.png" width="180" alt="MRStackPlot" /><br/>MRStackPlot</a></td><td align="center"><a href="#mrdensityplot"><img src="doc/images/overview-MRDensityPlot.png" width="180" alt="MRDensityPlot" /><br/>MRDensityPlot</a></td></tr>
  <tr><td align="center"><a href="#mrecdfplot"><img src="doc/images/overview-MREcdfPlot.png" width="180" alt="MREcdfPlot" /><br/>MREcdfPlot</a></td><td align="center"><a href="#mrbivariatedensityplot"><img src="doc/images/overview-MRBivariateDensityPlot.png" width="180" alt="MRBivariateDensityPlot" /><br/>MRBivariateDensityPlot</a></td><td align="center"><a href="#mrrugplot"><img src="doc/images/overview-MRRugPlot.png" width="180" alt="MRRugPlot" /><br/>MRRugPlot</a></td><td align="center"><a href="#mrviolinplot"><img src="doc/images/overview-MRViolinPlot.png" width="180" alt="MRViolinPlot" /><br/>MRViolinPlot</a></td></tr>
  <tr><td align="center"><a href="#mrboxplot"><img src="doc/images/overview-MRBoxPlot.png" width="180" alt="MRBoxPlot" /><br/>MRBoxPlot</a></td><td align="center"><a href="#mrstripplot"><img src="doc/images/overview-MRStripPlot.png" width="180" alt="MRStripPlot" /><br/>MRStripPlot</a></td><td align="center"><a href="#mrerrorbarplot"><img src="doc/images/overview-MRErrorBarPlot.png" width="180" alt="MRErrorBarPlot" /><br/>MRErrorBarPlot</a></td><td align="center"><a href="#mrheatmapplot"><img src="doc/images/overview-MRHeatmapPlot.png" width="180" alt="MRHeatmapPlot" /><br/>MRHeatmapPlot</a></td></tr>
  <tr><td align="center"><a href="#mrhexbinplot"><img src="doc/images/overview-MRHexbinPlot.png" width="180" alt="MRHexbinPlot" /><br/>MRHexbinPlot</a></td><td align="center"><a href="#mrcontourplot"><img src="doc/images/overview-MRContourPlot.png" width="180" alt="MRContourPlot" /><br/>MRContourPlot</a></td><td align="center"><a href="#mrkiviatplot"><img src="doc/images/overview-MRKiviatPlot.png" width="180" alt="MRKiviatPlot" /><br/>MRKiviatPlot</a></td><td align="center"><a href="#mrpieplot"><img src="doc/images/overview-MRPiePlot.png" width="180" alt="MRPiePlot" /><br/>MRPiePlot</a></td></tr>
  <tr><td align="center"><a href="#mrpolarchart"><img src="doc/images/overview-MRPolarChart.png" width="180" alt="MRPolarChart" /><br/>MRPolarChart</a></td><td align="center"><a href="#mrtreemapplot"><img src="doc/images/overview-MRTreeMapPlot.png" width="180" alt="MRTreeMapPlot" /><br/>MRTreeMapPlot</a></td><td align="center"><a href="#mrjointplot"><img src="doc/images/overview-MRJointPlot.png" width="180" alt="MRJointPlot" /><br/>MRJointPlot</a></td><td align="center"><a href="#mrpairplot"><img src="doc/images/overview-MRPairPlot.png" width="180" alt="MRPairPlot" /><br/>MRPairPlot</a></td></tr>
  <tr><td align="center"><a href="#mrclustermap"><img src="doc/images/overview-MRClusterMap.png" width="180" alt="MRClusterMap" /><br/>MRClusterMap</a></td><td align="center"><a href="#mrfacetgrid"><img src="doc/images/overview-MRFacetGrid.png" width="180" alt="MRFacetGrid" /><br/>MRFacetGrid</a></td></tr>
</table>

Four charts per plotter; each name links to the page of the plotter, with its API, parameters and examples.

### [MRBarPlot](doc/MRBarPlot.md)

![MRBarPlot](doc/images/overview-MRBarPlot.png)

### [MRHistogramPlot](doc/MRHistogramPlot.md)

![MRHistogramPlot](doc/images/overview-MRHistogramPlot.png)

### [MRLinePlot](doc/MRLinePlot.md)

![MRLinePlot](doc/images/overview-MRLinePlot.png)

### [MRScatterPlot](doc/MRScatterPlot.md)

![MRScatterPlot](doc/images/overview-MRScatterPlot.png)

### [MRRegressionPlot](doc/MRRegressionPlot.md)

![MRRegressionPlot](doc/images/overview-MRRegressionPlot.png)

### [MRDotIntervalPlot](doc/MRDotIntervalPlot.md)

![MRDotIntervalPlot](doc/images/overview-MRDotIntervalPlot.png)

### [MRDumbbellPlot](doc/MRDumbbellPlot.md)

![MRDumbbellPlot](doc/images/overview-MRDumbbellPlot.png)

### [MRStairsPlot](doc/MRStairsPlot.md)

![MRStairsPlot](doc/images/overview-MRStairsPlot.png)

### [MRStemPlot](doc/MRStemPlot.md)

![MRStemPlot](doc/images/overview-MRStemPlot.png)

### [MRFillBetweenPlot](doc/MRFillBetweenPlot.md)

![MRFillBetweenPlot](doc/images/overview-MRFillBetweenPlot.png)

### [MRStackPlot](doc/MRStackPlot.md)

![MRStackPlot](doc/images/overview-MRStackPlot.png)

### [MRDensityPlot](doc/MRDensityPlot.md)

![MRDensityPlot](doc/images/overview-MRDensityPlot.png)

### [MREcdfPlot](doc/MREcdfPlot.md)

![MREcdfPlot](doc/images/overview-MREcdfPlot.png)

### [MRBivariateDensityPlot](doc/MRBivariateDensityPlot.md)

![MRBivariateDensityPlot](doc/images/overview-MRBivariateDensityPlot.png)

### [MRRugPlot](doc/MRRugPlot.md)

![MRRugPlot](doc/images/overview-MRRugPlot.png)

### [MRViolinPlot](doc/MRViolinPlot.md)

![MRViolinPlot](doc/images/overview-MRViolinPlot.png)

### [MRBoxPlot](doc/MRBoxPlot.md)

![MRBoxPlot](doc/images/overview-MRBoxPlot.png)

### [MRStripPlot](doc/MRStripPlot.md)

![MRStripPlot](doc/images/overview-MRStripPlot.png)

### [MRErrorBarPlot](doc/MRErrorBarPlot.md)

![MRErrorBarPlot](doc/images/overview-MRErrorBarPlot.png)

### [MRHeatmapPlot](doc/MRHeatmapPlot.md)

![MRHeatmapPlot](doc/images/overview-MRHeatmapPlot.png)

### [MRHexbinPlot](doc/MRHexbinPlot.md)

![MRHexbinPlot](doc/images/overview-MRHexbinPlot.png)

### [MRContourPlot](doc/MRContourPlot.md)

![MRContourPlot](doc/images/overview-MRContourPlot.png)

### [MRKiviatPlot](doc/MRKiviatPlot.md)

![MRKiviatPlot](doc/images/overview-MRKiviatPlot.png)

### [MRPiePlot](doc/MRPiePlot.md)

![MRPiePlot](doc/images/overview-MRPiePlot.png)

### MRPolarChart

Line, scatter, histogram and filled-area plotters drawn in polar coordinates (`MRFigure instancePolarPlotters`).

![MRPolarChart](doc/images/overview-MRPolarChart.png)

### [MRTreeMapPlot](doc/MRTreeMapPlot.md)

![MRTreeMapPlot](doc/images/overview-MRTreeMapPlot.png)

### [MRJointPlot](doc/MRJointPlot.md)

![MRJointPlot](doc/images/overview-MRJointPlot.png)

### [MRPairPlot](doc/MRPairPlot.md)

![MRPairPlot](doc/images/overview-MRPairPlot.png)

### [MRClusterMap](doc/MRClusterMap.md)

![MRClusterMap](doc/images/overview-MRClusterMap.png)

### [MRFacetGrid](doc/MRFacetGrid.md)

![MRFacetGrid](doc/images/overview-MRFacetGrid.png)

## Loading

```smalltalk
Metacello new
	mvs;
	baseline: 'Miroplo';
	repository: 'github://pharo-graphics/Miroplo:master/src';
	load.
```

To load the library without its tests, replace `load` with `load: 'Core'`.

## If you want to depend on it

```smalltalk
spec
	baseline: 'Miroplo'
	with: [ spec repository: 'github://pharo-graphics/Miroplo:master/src' ].
```

----

> The best way to predict the future is to do it!
> Less talking more doing.
> Stéphane Ducasse
