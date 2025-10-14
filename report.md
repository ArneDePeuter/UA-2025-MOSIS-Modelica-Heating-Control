# Plant model creation

## Task 1: Modelling the hydronic system**

---

<img src="./images/HeatingSystem.png" alt="Task 1 system">

*Figure 1: Task 1 system*

We recreated the system under study just as specified in the assignment. In Figure 1 you can see our model visually.


<img src="./images/test.png" alt="Task 1 graph">

*Figure 2: Task 1 graph*

Figure 2 shows the requested graph, visualizing the tank water level, the mass flow rate through the outlet valve, and the valve opening signal over a simulation period of one hour with a step-size of 1 second.

When extending the simulation to 4 hours, the following error occurred:

```
Assertion violated: (tank.level <= tank.fluidLevel_max)
--> "Vessel is overflowing (fluidLevel > fluidLevel_max = 3.0001)"
```

This indicates that the tank overflows once it reaches its maximum fluid level. A suitable solution is to actively control the pump. We are going to do that with a *bang–bang controller*, which switches the pump on and off to keep the tank level within a desired range. More precisely, the tank’s level must always be between 80% and 95% of the tank's capacity, ensuring that the tank neither runs dry nor overflows.

## Task 2: Modelling the electrical heating system

<img src="./images/PlantModel.png" alt="Task 1 graph">

We added the circuit. There is a constant Voltage currently connected to a clamp which limits the voltage between -500 and 500. We cannot also forget the ground, this way our circuit is correct.

# Plant model calibration

## Task 1: Calibrate thermal conductance parameter

After running our script this was our output:

```
Best G found: 5963
SSE: 93.66093447779865
```

<img src="./images/comparison_5963.png" alt="Calibration graph">

## Task 2: Simulate plant model

<img src="./images/heat.png" alt="Temperature graph">

Above you see the temperature graph. The rate of change of temperature decreasing. The observed decrease occurs because cooler water is continuously flowing in from a reservoir at a constant temperature, which gradually reduces the temperature difference driving heat transfer.

