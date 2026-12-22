"
I describe how Metacello loads Miroplo, the matplotlib-like plotting library built on Bloc: its packages `Miroplo` and `Miroplo-Tests`, the packages `Miroplo-Rules` and `Miroplo-Rules-Tests` of its Renraku rules, and the projects they depend on: Bloc and Rainbows.

I am used through `Metacello new baseline: 'Miroplo'; repository: 'github://pharo-graphics/Miroplo:master/src'; load`; `load: 'Core'` loads the library without its tests.

## Design Rationale

- Bloc and Rainbows are loaded from a branch (`dev` and `master`), so a load gets their latest versions: Miroplo follows them, and a load is not reproducible.
- Rainbows holds the color palettes (`MRPalette` and its subclasses). It knows nothing of Bloc: the examples showing palettes in a space are extensions of the package `Miroplo`.
- Miroplo relies on this part of the Bloc API (`BlElement`, `BlSvgPath`, the `BAExporter` family of `Bloc-Alexandrie-Exporter` used by `MRFigure>>#saveAsSVG:`, `MRFigure>>#saveAsPDF:` and `MRFigure>>#saveAsPNG:dpi:`).
- I depend on the whole Bloc baseline rather than on some of its packages: Miroplo uses both the core elements and the Alexandrie exporters, and Bloc's baseline has no groups to pick from.
- The group `Core` lets a user load the plotting library alone; `default` adds `Rules` and `Tests`.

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
		spec
			baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:dev/src' ];
			baseline: 'Rainbows' with: [ spec repository: 'github://pharo-graphics/Rainbows:master/src' ].
		spec
			package: 'Miroplo' with: [ spec requires: #( 'Bloc' 'Rainbows' ) ];
			package: 'Miroplo-Tests' with: [ spec requires: #( 'Miroplo' ) ];
			package: 'Miroplo-Rules' with: [ spec requires: #( 'Miroplo' ) ];
			package: 'Miroplo-Rules-Tests' with: [ spec requires: #( 'Miroplo-Rules' ) ];
			package: 'Miroplo-Studio' with: [ spec requires: #( 'Miroplo' ) ];
			package: 'Miroplo-Studio-Tests' with: [ spec requires: #( 'Miroplo-Studio' ) ].
		spec
			group: 'Core' with: #( 'Miroplo' );
			group: 'Rules' with: #( 'Miroplo-Rules' );
			group: 'Studio' with: #( 'Miroplo-Studio' );
			group: 'Tests' with: #( 'Miroplo-Tests' 'Miroplo-Rules-Tests' 'Miroplo-Studio-Tests' );
			group: 'default' with: #( 'Core' 'Rules' 'Studio' 'Tests' ) ]
]
