"
I describe how Metacello loads Miroplo, the matplotlib-like plotting library built on Bloc: its packages `Miroplo` and `Miroplo-Tests`, and the Bloc release they depend on.

I am used through `Metacello new baseline: 'Miroplo'; repository: 'github://pharo-graphics/Miroplo:master/src'; load`; `load: 'Core'` loads the library without its tests.

## Design Rationale

- Bloc is pinned to the tag `v3.0.0` instead of a branch, so a load always gets the Bloc API Miroplo was written against (`BlElement`, `BlSvgPath`, the `BAExporter` family of `Bloc-Alexandrie-Exporter` used by `MRFigure>>#saveAsSVG:`, `MRFigure>>#saveAsPDF:` and `MRFigure>>#saveAsPNG:dpi:`).
- I depend on the whole Bloc baseline rather than on some of its packages: Miroplo uses both the core elements and the Alexandrie exporters, and Bloc's baseline has no groups to pick from.
- The groups `Core` (the library) and `Tests` let a user load the plotting library alone; `default` loads both.

## Usage

Metacello creates and uses me when a user loads the project, or when Iceberg loads the repository; nobody else sends me messages.
"
Class {
	#name : 'BaselineOfMiroplo',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMiroplo',
	#package : 'BaselineOfMiroplo'
}

{ #category : 'baselines' }
BaselineOfMiroplo >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:dev/src' ].
		spec
			package: 'Miroplo' with: [ spec requires: #( 'Bloc' ) ];
			package: 'Miroplo-Tests' with: [ spec requires: #( 'Miroplo' ) ];
			package: 'Miroplo-Rules' with: [ spec requires: #( 'Miroplo' ) ];
			package: 'Miroplo-Rules-Tests' with: [ spec requires: #( 'Miroplo-Rules' ) ].
		spec
			group: 'Core' with: #( 'Miroplo' );
			group: 'Rules' with: #( 'Miroplo-Rules' );
			group: 'Tests' with: #( 'Miroplo-Tests' 'Miroplo-Rules-Tests' );
			group: 'default' with: #( 'Core' 'Rules' 'Tests' ) ]
]
