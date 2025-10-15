# Plant Model Creation

## Task 1: Modelling the Hydronic System

---

<img src="./images/HydronicSystem.png" alt="Task 1 system">

We recreated the system exactly as specified in the assignment. The figure above shows our model visually.

For the data table, each hour was multiplied by 3600 so that the first column now represents time in seconds.

<img src="./images/tank_level.png" alt="Tank level">

The tank level steadily increases over time.

<img src="./images/outlet_valve_flow.png" alt="Outlet valve flow">

The outlet valve flow increases as the tank fills. This occurs because increasing fluid level raises the pressure, resulting in greater flow. Up until one hour, this behavior is expected. After one hour, the valve closes a bit, reducing the flow.

<img src="./images/valve_opening_signal.png" alt="Valve opening signal">

As shown above, the outlet valve opening decreases after one hour, which matches the expected system behavior.

When extending the simulation to four hours, the following error occurred:

```
Assertion violated: (tank.level <= tank.fluidLevel_max)
--> "Vessel is overflowing (fluidLevel > fluidLevel_max = 3.0001)"
```

This indicates that the tank overflows once it reaches its maximum fluid level. To avoid this, we are going to actively control the pump using a *bang–bang controller*. This controller switches the pump on and off to keep the tank level within a target range: between 80% and 95% of the tank’s capacity. This ensures that the tank neither runs dry nor overflows.

## Task 2: Modelling the Electrical Heating System

<img src="./images/PlantModel.png" alt="Task 2 system">

We added the electrical circuit. A constant voltage source is connected to a clamp that limits the voltage between -500 V and 500 V. The circuit also includes a ground connection to ensure correctness.

# Plant Model Calibration

## Task 1: Calibrating Thermal Conductance Parameter

After running the calibration script, the following results were obtained:

```
Best G: 5963 with SSE: 93.66093447779865
```

<img src="./images/comparison_5963.png" alt="Calibration graph">

## Task 2: Simulating the Plant Model

<img src="./images/heat.png" alt="Temperature graph">

The graph above shows the temperature profile. The rate of temperature change decreases over time. This occurs because cooler water continuously flows in from a reservoir at a constant temperature, gradually reducing the temperature difference that drives heat transfer.

# Controller Model Creation

## Task 1: Plant block

Down here you see the plant block with the added inputs and outputs.
<img src="./images/plant.png" alt="Plant">

The visual syntax was also updated for this block for aesthetic purposes.
<img src="./images/block.png" alt="Block">

And the tank level connection was done codewise, as mentioned in the assignment: `connect(tank.level, tank_level);`

## Task 2: Bang-bang controller

