# Plant Model Creation

## Task 1: Modelling the Hydronic System

---

<img src="./images/HydronicSystem.png" alt="Task 1 system">

We recreated the system exactly as specified in the assignment. The figure above shows our model visually.

For the data table, each hour was multiplied by 3600 so that the first column now represents time in seconds.

<img src="./images/tank_level.png" alt="Tank level">

The tank level steadily increases over time.

<img src="./images/outlet_valve_flow.png" alt="Outlet valve flow">

The outlet valve flow increases as the tank fills. This occurs because increasing fluid level raises the pressure, resulting in greater flow. Up until one hour, this behaviour is expected. After one hour, the valve closes a bit, reducing the flow.

<img src="./images/valve_opening_signal.png" alt="Valve opening signal">

As shown above, the outlet valve opening decreases after one hour, which matches the expected system behaviour.

When extending the simulation to four hours, the following error occurred:

```
Assertion violated: (tank.level <= tank.fluidLevel_max)
--> "Vessel is overflowing (fluidLevel > fluidLevel_max = 3.0001)"
```

This indicates that the tank overflows once it reaches its maximum fluid level. To avoid this, we are going to actively control the pump using a *bang-bang controller*. This controller switches the pump on and off to keep the tank level within a target range: between 80% and 95% of the tank’s capacity. This ensures that the tank neither runs dry nor overflows.

## Task 2: Modelling the Electrical Heating System

<img src="./images/PlantModel.png" alt="Task 2 system">

We added the electrical circuit. A constant voltage source is connected to a clamp that limits the voltage between 0 V and 500 V. The circuit also includes a ground connection to ensure correctness.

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

Down here you see the plant block with the added inputs and outputs. <img src="./images/plant.png" alt="Plant">

The visual syntax was also updated for this block for aesthetic purposes. <img src="./images/block.png" alt="Block">

And the tank level connection was done code-wise with an added equation, as mentioned in the assignment:

![alt text](./images/eq.png)

## Task 2: Bang-bang controller

This is how I implemented the Bang-bang controller

```modelica
block BangBangController
  parameter Real maxLevel = 3.0 "Maximum tank level in meters";
  parameter Real lowerFrac = 0.80 "Turn ON at lowerFrac*maxLevel";
  parameter Real upperFrac = 0.95 "Turn OFF at upperFrac*maxLevel";
  parameter Real onSpeed  = 1450 "Pump speed when ON";
  parameter Real offSpeed = 0    "Pump speed when OFF";
  
Modelica.Blocks.Interfaces.RealInput tank_level annotation(
    Placement(transformation(origin = {-100, 0}, extent = {{-20, -20}, {20, 20}}), iconTransformation(origin = {-80, -2}, extent = {{-20, -20}, {20, 20}})));
Modelica.Blocks.Interfaces.RealOutput pump_speed annotation(
    Placement(transformation(origin = {100, 0}, extent = {{-10, -10}, {10, 10}}), iconTransformation(origin = {90, 0}, extent = {{-10, -10}, {10, 10}})));

equation
  when tank_level <= lowerFrac*maxLevel then
    pump_speed = onSpeed;
  elsewhen tank_level >= upperFrac*maxLevel then
    pump_speed = offSpeed;
  end when;
  
initial equation
  pump_speed = onSpeed;
  
end BangBangController;
```

I parameterised this controller as a BONUS feature.

#### Simulation

The simulation was now successful. The bang-bang controller now perfectly manages the tank level as shown in this graph below:

![alt text](./images/tank_level_controlled.png)

This is the bang-bang controller output graph:

![alt text](./images/bang_bang_control.png)

This is the outlet valve opening graph:

<img src="./images/valve_opening_signal.png" alt="Valve opening signal">

This is the graph of the temperature of the medium in the tank:

![alt text](./images/tank_temperature_bang_bang.png)

The tank’s maximum temperature reached is around 350 Kelvin which is 76.85 degrees Celsius. So yes, the temperature is unnecessarily high. That is because we have a constant voltage of 450 V set.

---

Extra context: During this task I also changed the Hydronic system’s design a bit. Before I had the constant table where the key would represent the time in seconds. Now I think it is cleaner to use the division component and keep the table key in hours.

Which makes this:

![alt text](./images/div.png)

## Task 3: PID Controller

This is the temperature trace:

![alt text](./images/temp_pid.png)

This is the PID output:

![alt text](./images/pid_output.png)

First and foremost, we can see it is not an optimal controller because the temperature is not really stable. It even reaches a maximum temperature of above 350 K which is dangerously hot.

To look into why, I noticed that the multisum output was getting really high.

![alt text](./images/multisum.png)

This means there is one component in the PID which is overcompensating. I saw that it was the integrator. Later on, we tune this controller model.

# Controller model tuning

## Task 1: Design of the cost function

This is my implementation of the cost function:

```python
def sum_when_cooler(temperatures: list[float], t_setpoint: float) -> float:
    return sum(max(0, t_setpoint - t) for t in temperatures)
```

## Task 2: Tune PID controller

For tuning I added multithreading since tuning first took around 1 hour. Now I only have to wait around 10-20 minutes.

The best parameters are:
`Best parameters (Kp, Ki, Kd): (500, 0.1, 33) with score: 1811.1852977158128`

This is the trace of temperature in the best simulation:

![](./images/tank_temperature_tuned.png)

This is the trace of tank volume in the simulation:

![](./images/tank_volume_tuned.png)

This now makes sense, as you can see after a while the temperature really stabilises at around 50 degrees Celsius!

### Task 3: Stricter cost function

This is the stricter cost function:

```python
def sum_abs_diff(temperatures: list[float], t_setpoint: float) -> float:
    return sum(abs(t_setpoint - t) for t in temperatures)
```

The best parameters are:
`Best parameters (Kp, Ki, Kd): (500, 0.0, 35) with score: 2741.7896174055213`

This is the trace of temperature in the best simulation:

![](./images/tank_temperature_tuned_strict.png)

This is even better because we now don’t have the first temperature spike that we saw in the previous PID.
