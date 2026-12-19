program planet_simulation
    use iso_fortran_env
    implicit none

    !Defining the variables:
    character(len=10),allocatable :: name(:)
    character(len=20),allocatable :: file_name(:)
    real(real64),allocatable :: mass(:), x(:), y(:), z(:), u(:), v(:), w(:), a_x(:), a_y(:), a_z(:), distance(:), G
    integer(int64) :: objnumber, step, duration, stepnumber, printnumber, step_per_loop, i, j, k, l

    !Reading the simulation parameters from the input file:
    read(*,*) objnumber                         !Object number isfirst in the input file.
    allocate(name(objnumber), mass(objnumber), x(objnumber), y(objnumber), z(objnumber), u(objnumber), v(objnumber), w(objnumber), a_x(objnumber), a_y(objnumber), a_z(objnumber),file_name(objnumber), distance(objnumber))
    read(*,*) step                              !Timestep second in the input file.
    read(*,*) duration                          !Duration third in the input file 
    stepnumber = duration/step                  !This is calculated to be used in the calculation of steps per loop.
    read(*,*) printnumber                       !Number of printed values fourth in the input file 
    step_per_loop = stepnumber/printnumber      !Number of steps taken in a loop after which values are printed.

    read(*,*) name(:)                           !Reads the planet names from the consecutive rows of input.

    !Reading the (initial) properties of planets which are after the simulation parameters in the input file:
    read(*,*) mass(:)    
    read(*,*) x(:)
    read(*,*) y(:)
    read(*,*) z(:)
    read(*,*) u(:)
    read(*,*) v(:)
    read(*,*) w(:)

    G = 6.674E-11       !Gravitational constant to be used for acceleration calculation.

    !Printing the initial time and positions to the individual output files for each planet:
    do i=1,objnumber,1
        file_name(i) = trim(adjustl(name(i))) // '.dat'
        open(unit=1, file = trim(file_name(i)), status='replace')
        write(1,*) 0.0, x(i), y(i), z(i)
        close(unit=1)
    end do

    !Printing the number of objects and the initial distances from origo to the screen:
    print *, "The number of objects is:", objnumber
    distance = ((x**2.0+y**2.0+z**2.0)**0.5)/1e12
    print *, "The initial distances from origo in billions of kilometers (1e12 m) are:"
    do i=1,objnumber,1
        print '(a10,f10.3)', name(i), distance(i)
    end do

    !Calculating initial acceleration values (first initialized with zeros):
    a_x = 0.0
    a_y = 0.0
    a_z = 0.0

    do i=1,objnumber,1              !Loop for calculating initial acceleration for each planet.
        do j=1,objnumber,1          !Loop for going through all the other planets in acceleration calculation.
            if (j==i) then          !Planet itself is not considered in the acceleration calculation.
                cycle
            else
                a_x(i) = a_x(i) - G * mass(j) * (x(i)-x(j)) / (((x(i)-x(j))**2.0 + (y(i)-y(j))**2.0 + (z(i)-z(j))**2.0)**1.5)
                a_y(i) = a_y(i) - G * mass(j) * (y(i)-y(j)) / (((x(i)-x(j))**2.0 + (y(i)-y(j))**2.0 + (z(i)-z(j))**2.0)**1.5)
                a_z(i) = a_z(i) - G * mass(j) * (z(i)-z(j)) / (((x(i)-x(j))**2.0 + (y(i)-y(j))**2.0 + (z(i)-z(j))**2.0)**1.5)
            end if
        end do
    end do

    !The actual simulation starts here.
    
    !Calculating new values for positions, velocities, and accelerations, and printing the positions at a set interval.
    do k=1,printnumber,1                    !Loop for printing values after a desired number (stepnumber per printnumber) of calculation timesteps.
        do l=1,step_per_loop,1              !Loop for calculating intermediate values at each time step between printing.
            do i=1,objnumber,1              !Loop for calculating new values for each planet.
            !do i=2,objnumber,1              !Alternative option for the loop if you want to fix the Sun to origo. (In that case, the Sun needs to be the first object in the input file.)
                !New positions:
                x(i) = x(i) + u(i)*step + 0.5*a_x(i)*step**2.0
                y(i) = y(i) + v(i)*step + 0.5*a_y(i)*step**2.0
                z(i) = z(i) + w(i)*step + 0.5*a_z(i)*step**2.0
                !New velocities (must be calculated only after the planet's motion has been calculated with the previous velocity):
                u(i) = u(i) + a_x(i)*step
                v(i) = v(i) + a_y(i)*step
                w(i) = w(i) + a_z(i)*step
            end do
            !New accelerations at each time step.
            a_x = 0.0                       !nitial values set at zero before the following loop.
            a_y = 0.0
            a_z = 0.0
            do i=1,objnumber,1              !Loop for calculating acceleration for each planet. (Must not be in the same loop with the motion and velocity calculations because new acceleration values can be calculated only after the other objects' new positions are known.)
                do j=1,objnumber,1          !Loop for going through all the other planets in acceleration calculation.
                    if (j==i) then          !Planet itself is not considered in the acceleration calculation.
                        cycle
                    else
                        a_x(i) = a_x(i) - G * mass(j) * (x(i)-x(j)) / (((x(i)-x(j))**2.0 + (y(i)-y(j))**2.0 + (z(i)-z(j))**2.0)**1.5)
                        a_y(i) = a_y(i) - G * mass(j) * (y(i)-y(j)) / (((x(i)-x(j))**2.0 + (y(i)-y(j))**2.0 + (z(i)-z(j))**2.0)**1.5)
                        a_z(i) = a_z(i) - G * mass(j) * (z(i)-z(j)) / (((x(i)-x(j))**2.0 + (y(i)-y(j))**2.0 + (z(i)-z(j))**2.0)**1.5)
                    end if
                end do
            end do
        end do
        !Printing position values to separate files for each planet:
        do i=1,objnumber,1
            open(unit=1, file = trim(file_name(i)), position="append", status="old")
            write(1,*) step*k*step_per_loop/(365.25*86400), x(i), y(i), z(i)
            close(unit=1)
        end do
        !Printing the status info on screen after every 5 iterations in the printing loop.
        if (mod(k,5)==0) then
            print *, ""
            print *, "The number of objects is:", objnumber
            print *, "Number of steps is so far:", k*step_per_loop
            print *, "Time elapsed in years:", step*k*step_per_loop/(365.25*86400)
            print *, "Number of iteration steps written to file:", k 
            print *, "Printing steps still remaining:", printnumber-k
            distance = ((x**2.0+y**2.0+z**2.0)**0.5)/1e12
            print *, "The planets' distances from origo in billions of kilometers (1e12 m) are:"
            do i=1,objnumber,1
                print '(a10,f10.3)', name(i), distance(i)
            end do
        end if
    end do

end program planet_simulation