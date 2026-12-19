To run the program, an input file is needed. (See more information about the input file below the execution instructions.)

If the Program is compiled to an executable "a.out" and the input is in a file "input.dat", run by typing on command line in Linux:

./a.out < input.dat

The input file is a .dat file with data in one column. The input file must have the following data on consecutive rows, and nothing else.

Number of objects in the simulation.
Time step for Velocity Verlet calculations (integer, in seconds).
Total duration of the simulation (integer, in seconds).
Number of calculation results to be printed. (integer)
Names of the objects on consecutive rows.
Masses of the objects (real number, in kilograms) on consecutive rows, only after all the objects' names.
x-coordinates of the objects' positions (real number, in meters) on consecutive rows, only after all the objects' masses.
y-coordinates of the objects' positions (real number, in meters) on consecutive rows, only after all the objects' x-coordinates.
z-coordinates of the objects' positions (real number, in meters) on consecutive rows, only after all the objects' y-coordinates.
u-components of the objects' velocities (real number, in meters per second) on consecutive rows, only after all the objects' z-coordinates.
v-components of the objects' velocities (real number, in meters per second) on consecutive rows, only after all the objects' u-velocities.
w-components of the objects' velocities (real number, in meters per second) on consecutive rows, only after all the objects' v-velocities.

Included is an example input file which includes the Sun and all planets and the values of their initial quantities for a 5.2-billion second simulation with a calculation time step of 10000 seconds.

Also included is an example output file ('output.dat') which is for the Earth from the aforementioned simulation.