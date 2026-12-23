# DamBreak_Scour

OpenFOAM cases of a dam-break wave that runs over a sand pit and hits a square structure embedded in the sand. The cases use sedInterFoam, an Eulerian two-phase sediment transport solver with a free surface, to model the flow, the sediment transport and the scour around the structure. The same setup is given twice, once with a RANS turbulence closure and once with LES, so the two approaches can be compared on identical geometry, mesh, sediment and initial conditions. The setup follows dam-break experiments in the wave flume at Stony Brook University.

## Setup

Coordinates start at the back wall of the reservoir, with x along the flume and z up from the flume floor.

| | |
|---|---|
| Flume | 18.2 m long, 1.5 m wide, 1.5 m high |
| Reservoir | water 0.80 m deep behind a gate at x = 2.1 m |
| Still water | surface at z = 0.38 m between the gate and a 0.4 m high barrier at x = 16.1 m |
| Bed | flat up to x = 7.42 m, a 1:14 slope up to the sand pit, then a 1:9.5 slope down to the floor at x = 15.92 m |
| Sand pit | x = 11.42 to 13.22 m, 0.285 m deep, sand surface at z = 0.285 m |
| Structure | square, 0.25 m by 0.25 m in plan, at x = 12.19 to 12.44 m in the middle of the flume, base at z = 0.08 m |
| Sediment | d50 = 0.28 mm, density 2650 kg/m³, initial solid volume fraction 0.61 |
| Outlet | waves2Foam relaxation zone from x = 16 m |
| Mesh | blockMesh background of about 12.8 million cells (about 1.3 cm by 2 cm by 1.25 cm), refined with snappyHexMesh near the sand surface, around the structure and at the gate, barrier and structure surfaces |
| Time | 20 s, adaptive time step (maximum Courant number 0.1, maximum time step 0.0001 s), output every 0.02 s |
| Measurements | 7 wave gauges, 3 velocity probes 2 cm above the bed, pore pressure probes in the bed and on the structure |

## RANS and LES

| | RANS | LES |
|---|---|---|
| Fluid phase turbulence | two-phase k-ω (`twophasekOmega`) | dynamic Lagrangian subgrid model (`fluidDynamicLagrangian`) |
| Sediment phase turbulence | laminar | dynamic Lagrangian subgrid model (`partDynamicLagrangian`) |
| Turbulent suspension term | on (`SUS 1`) | off (`SUS 0`) |
| Extra entries in `fvSchemes` and `fvSolution` | none | the Lagrangian averaging fields |

All other settings are identical in the two folders.

## Requirements

- OpenFOAM, ESI version ([openfoam.com](https://www.openfoam.com))
- [sedInterFoam](https://github.com/SedFoam/sedInterFoam)
- [waves2Foam](https://openfoamwiki.net/index.php/Contrib/waves2Foam), for the wave gauges and the outlet relaxation zone
- [swak4Foam](https://openfoamwiki.net/index.php/Contrib/swak4Foam), for `funkySetFields`
- MPI, since both cases are set up for 200 ranks

## Running a case

```bash
cd RANS      # or LES
./Allrun
```

`Allrun` runs every step in order and writes the output of each step to a `log.*` file.

1. Removes the output of any earlier run in the folder
2. Builds the background mesh with `blockMesh` and extracts the surface features
3. Runs `snappyHexMesh` in parallel and rebuilds the full mesh
4. Copies `0_org` to `0` and sets the initial fields (sand bed, wave gauges, water)
5. Decomposes the case and runs `sedInterFoam` in parallel

Running `Allrun` again deletes the results already in that folder.

The number of ranks is `numberOfSubdomains` in `system/decomposeParDict`. If you change it, change `n` in `simpleCoeffs` to match. The mesh and the run are sized for an HPC cluster, where `./Allrun` can be called from the batch script once the modules are loaded.

Results are written in collated format to `processors200/`, and the probe and wave gauge data go to `postProcessing/`.

## Layout

```
RANS/ and LES/
├── 0_org/      initial and boundary conditions (Allrun copies them to 0/)
├── constant/   sediment, fluid, turbulence and wave properties, geometry in triSurface/
├── system/     mesh, numerics, decomposition and probe settings
└── Allrun      runs the case from start to finish
```

## License

MIT, see [LICENSE](LICENSE).

## Author

Sadegh Nouri, University of Delaware
