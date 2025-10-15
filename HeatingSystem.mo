package HeatingSystem
  model HydronicSystem
    Modelica.Fluid.Pipes.StaticPipe inlet_pipe(diameter(displayUnit = "mm") = 0.09718, redeclare package Medium = Modelica.Media.Water.StandardWater, length = 38, height_ab = 38) annotation(
      Placement(transformation(origin = {-46, 4}, extent = {{-10, -10}, {10, 10}}, rotation = 90)));
    inner Modelica.Fluid.System system(p_ambient = 1e5, T_ambient = 290.15) annotation(
      Placement(transformation(origin = {-168, 166}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Fluid.Vessels.OpenTank tank(nPorts = 2, T_start = system.T_ambient, portsData(diameter(each displayUnit = "mm") = {0.09718, 0.07934}, height = {3, 0}), redeclare package Medium = Modelica.Media.Water.StandardWater, height = 3, crossArea = 20) annotation(
      Placement(transformation(origin = {0, 98}, extent = {{20, -20}, {-20, 20}}, rotation = -0)));
    Modelica.Fluid.Pipes.StaticPipe outlet_pipe(length = 15, diameter(displayUnit = "mm") = 0.07934, redeclare package Medium = Modelica.Media.Water.StandardWater, height_ab = -15) annotation(
      Placement(transformation(origin = {-1, 5}, extent = {{-10, -10}, {10, 10}}, rotation = -90)));
    Modelica.Fluid.Valves.ValveLinear outlet_valve(m_flow_start = 0.5, redeclare package Medium = Modelica.Media.Water.StandardWater, dp_nominal = 1e4, m_flow_nominal = 0.5) annotation(
      Placement(transformation(origin = {94, -74}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Fluid.Sources.FixedBoundary underground_water_reservoir(nPorts = 1, redeclare package Medium = Modelica.Media.Water.StandardWater, p = system.p_ambient, T = 288.15) annotation(
      Placement(transformation(origin = {-106, -112}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Fluid.Sources.FixedBoundary sink(redeclare package Medium = Modelica.Media.Water.StandardWater, nPorts = 1, p = system.p_ambient) annotation(
      Placement(transformation(origin = {132, -75}, extent = {{-10, -10}, {10, 10}}, rotation = 180)));
    Modelica.Blocks.Tables.CombiTable1Ds valve_opening_map(table = [0, 0.09; 1, 0.07; 2, 0.07; 3, 0.12; 4, 0.41; 5, 0.45; 6, 0.48; 7, 0.61; 8, 0.53; 9, 0.60; 10, 0.59; 11, 0.48; 12, 0.43; 13, 0.37; 14, 0.44; 15, 0.38; 16, 0.46; 17, 0.53; 18, 0.50; 19, 0.59; 20, 0.60; 21, 0.51; 22, 0.35; 23, 0.23], smoothness = Modelica.Blocks.Types.Smoothness.ConstantSegments, extrapolation = Modelica.Blocks.Types.Extrapolation.Periodic) annotation(
      Placement(transformation(origin = {94, -46}, extent = {{-10, -10}, {10, 10}}, rotation = 270)));
    Modelica.Blocks.Sources.ContinuousClock continuousClock annotation(
      Placement(transformation(origin = {74, 20}, extent = {{-10, -10}, {10, 10}}, rotation = -90)));
    Modelica.Fluid.Machines.PrescribedPump pump(redeclare package Medium = Modelica.Media.Water.StandardWater, checkValveHomotopy = Modelica.Fluid.Types.CheckValveHomotopyType.Closed, redeclare function flowCharacteristic = Modelica.Fluid.Machines.BaseClasses.PumpCharacteristics.quadraticFlow(V_flow_nominal(each displayUnit = "l/s") = {0, 0.003, 0.006}, head_nominal = {80, 60, 30}), V = 0.005, checkValve = true, energyDynamics = Modelica.Fluid.Types.Dynamics.DynamicFreeInitial, massDynamics = Modelica.Fluid.Types.Dynamics.DynamicFreeInitial, use_N_in = true, N(start = 1450), N_nominal = 1450) annotation(
      Placement(transformation(origin = {-76, -112}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Blocks.Math.Division division annotation(
      Placement(transformation(origin = {94, -18}, extent = {{10, -10}, {-10, 10}}, rotation = 90)));
    Modelica.Blocks.Sources.Constant seconds_in_hour(k = 3600) annotation(
      Placement(transformation(origin = {116, 20}, extent = {{-10, -10}, {10, 10}}, rotation = -90)));
  equation
    connect(outlet_valve.port_b, sink.ports[1]) annotation(
      Line(points = {{104, -74}, {122, -74}, {122, -75}}, color = {0, 127, 255}));
    connect(valve_opening_map.y[1], outlet_valve.opening) annotation(
      Line(points = {{94, -57}, {94, -66}}, color = {0, 0, 127}));
    connect(pump.port_b, inlet_pipe.port_a) annotation(
      Line(points = {{-66, -112}, {-46, -112}, {-46, -6}}, color = {0, 127, 255}));
    connect(pump.port_a, underground_water_reservoir.ports[1]) annotation(
      Line(points = {{-86, -112}, {-96, -112}}, color = {0, 127, 255}));
    connect(inlet_pipe.port_b, tank.ports[1]) annotation(
      Line(points = {{-46, 14}, {-46, 118}, {0, 118}, {0, 78}}, color = {0, 127, 255}));
    connect(outlet_pipe.port_b, outlet_valve.port_a) annotation(
      Line(points = {{-1, -5}, {-1, -74}, {84, -74}}, color = {0, 127, 255}));
    connect(outlet_pipe.port_a, tank.ports[2]) annotation(
      Line(points = {{-1, 15}, {0, 15}, {0, 78}}, color = {0, 127, 255}));
    connect(division.y, valve_opening_map.u) annotation(
      Line(points = {{94, -29}, {94, -34}}, color = {0, 0, 127}));
    connect(seconds_in_hour.y, division.u2) annotation(
      Line(points = {{116, 10}, {116, 0}, {100, 0}, {100, -6}}, color = {0, 0, 127}));
    connect(continuousClock.y, division.u1) annotation(
      Line(points = {{74, 10}, {74, 0}, {88, 0}, {88, -6}}, color = {0, 0, 127}));
    annotation(
      Diagram(coordinateSystem(extent = {{-200, -200}, {200, 200}})),
      Icon(coordinateSystem(extent = {{-200, -200}, {200, 200}})));
  end HydronicSystem;

  model PlantModel
    extends HeatingSystem.HydronicSystem(tank(use_HeatTransfer = true, redeclare model HeatTransfer = Modelica.Fluid.Vessels.BaseClasses.HeatTransfer.IdealHeatTransfer));
    Modelica.Electrical.Analog.Sources.SignalVoltage voltage_source annotation(
      Placement(transformation(origin = {123, 146}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Blocks.Nonlinear.Limiter voltage_limiter(uMax = 500, uMin = 0) annotation(
      Placement(transformation(origin = {107, 176}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Electrical.Analog.Basic.Resistor resistor(useHeatPort = true, R(displayUnit = "Ohm") = 0.2) annotation(
      Placement(transformation(origin = {81, 134}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Thermal.HeatTransfer.Components.ThermalConductor thermalConductor(G = 5963) annotation(
      Placement(transformation(origin = {86, 98}, extent = {{-10, -10}, {10, 10}}, rotation = -0)));
    Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature(T = system.T_ambient) annotation(
      Placement(transformation(origin = {122, 98}, extent = {{10, -10}, {-10, 10}}, rotation = -0)));
    Modelica.Electrical.Analog.Basic.Ground ground annotation(
      Placement(transformation(origin = {156, 132}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor temperatureSensor annotation(
      Placement(transformation(origin = {48, 52}, extent = {{-10, -10}, {10, 10}}, rotation = -0)));
  equation
    connect(voltage_limiter.y, voltage_source.v) annotation(
      Line(points = {{118, 176}, {123, 176}, {123, 158}}, color = {0, 0, 127}));
    connect(voltage_source.n, resistor.n) annotation(
      Line(points = {{133, 146}, {145, 146}, {145, 134}, {91, 134}}, color = {0, 0, 255}));
    connect(resistor.p, voltage_source.p) annotation(
      Line(points = {{71, 134}, {61, 134}, {61, 146}, {113, 146}}, color = {0, 0, 255}));
    connect(voltage_source.n, ground.p) annotation(
      Line(points = {{133, 146}, {155, 146}, {155, 142}}, color = {0, 0, 255}));
    connect(tank.heatPort, temperatureSensor.port) annotation(
      Line(points = {{20, 98}, {38, 98}, {38, 52}}, color = {191, 0, 0}));
    connect(tank.heatPort, thermalConductor.port_a) annotation(
      Line(points = {{20, 98}, {76, 98}}, color = {191, 0, 0}));
    connect(thermalConductor.port_b, fixedTemperature.port) annotation(
      Line(points = {{96, 98}, {112, 98}}, color = {191, 0, 0}));
    connect(resistor.heatPort, tank.heatPort) annotation(
      Line(points = {{82, 124}, {38, 124}, {38, 98}, {20, 98}}, color = {191, 0, 0}));
    annotation(
      Diagram(coordinateSystem(extent = {{-200, -200}, {200, 200}})),
      Icon(coordinateSystem(extent = {{-200, -200}, {200, 200}})));
  end PlantModel;

  model PlantExperiment
    Modelica.Fluid.Vessels.OpenTank tank(redeclare package Medium = Modelica.Media.Water.StandardWater, T_start(displayUnit = "K") = 323.15, crossArea = 20, height = 3, nPorts = 2, portsData(diameter(each displayUnit = "mm") = {0.09718, 0.07934}, height = {3, 0}), use_HeatTransfer = true, level_start = 1.5, redeclare model HeatTransfer = Modelica.Fluid.Vessels.BaseClasses.HeatTransfer.IdealHeatTransfer) annotation(
      Placement(transformation(origin = {44, 47}, extent = {{-20, -20}, {20, 20}})));
    inner Modelica.Fluid.System system(T_ambient = 290.15, p_ambient = 1e5) annotation(
      Placement(transformation(origin = {-80, 83}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Thermal.HeatTransfer.Components.ThermalConductor thermalConductor(G = 2500) annotation(
      Placement(transformation(origin = {-16, 48}, extent = {{10, -10}, {-10, 10}}, rotation = -0)));
    Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature(T = system.T_ambient) annotation(
      Placement(transformation(origin = {-64, 48}, extent = {{-10, -10}, {10, 10}})));
  equation
    connect(tank.heatPort, thermalConductor.port_a) annotation(
      Line(points = {{24, 48}, {-6, 48}}, color = {191, 0, 0}));
    connect(fixedTemperature.port, thermalConductor.port_b) annotation(
      Line(points = {{-54, 48}, {-26, 48}}, color = {191, 0, 0}));
  end PlantExperiment;

  block Plant
    extends HeatingSystem.PlantModel;
    Modelica.Blocks.Interfaces.RealInput heater_voltage annotation(
      Placement(transformation(origin = {-158, 56}, extent = {{-20, -20}, {20, 20}}), iconTransformation(origin = {-180, 80}, extent = {{-20, -20}, {20, 20}})));
    Modelica.Blocks.Interfaces.RealInput pump_speed annotation(
      Placement(transformation(origin = {-158, 14}, extent = {{-20, -20}, {20, 20}}), iconTransformation(origin = {-180, -80}, extent = {{-20, -20}, {20, 20}})));
    Modelica.Blocks.Interfaces.RealOutput tank_temperature annotation(
      Placement(transformation(origin = {160, 44}, extent = {{-10, -10}, {10, 10}}), iconTransformation(origin = {190, 80}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Blocks.Interfaces.RealOutput tank_level annotation(
      Placement(transformation(origin = {160, 14}, extent = {{-10, -10}, {10, 10}}), iconTransformation(origin = {190, -80}, extent = {{-10, -10}, {10, 10}})));
  equation
    connect(pump_speed, pump.N_in) annotation(
      Line(points = {{-158, 14}, {-76, 14}, {-76, -102}}, color = {0, 0, 127}));
    connect(heater_voltage, voltage_limiter.u) annotation(
      Line(points = {{-158, 56}, {-106, 56}, {-106, 176}, {96, 176}}, color = {0, 0, 127}));
    connect(temperatureSensor.T, tank_temperature) annotation(
      Line(points = {{60, 52}, {106, 52}, {106, 44}, {160, 44}}, color = {0, 0, 127}));
    tank_level = tank.level;
  end Plant;

  block BangBangController
    parameter Real maxLevel = 3.0 "Maximum tank level in meters";
    parameter Real lowerFrac = 0.80 "Turn ON at lowerFrac*maxLevel";
    parameter Real upperFrac = 0.95 "Turn OFF at upperFrac*maxLevel";
    parameter Real onSpeed = 1450 "Pump speed when ON";
    parameter Real offSpeed = 0 "Pump speed when OFF";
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

  model HeatingControlSystem
    Plant plant annotation(
      Placement(transformation(origin = {-4, 32}, extent = {{20, -20}, {-20, 20}}, rotation = -0)));
    BangBangController bangBangController annotation(
      Placement(transformation(origin = {-4, -6}, extent = {{-10, -10}, {10, 10}})));
  PID pid annotation(
      Placement(transformation(origin = {2, 66}, extent = {{-15, -10}, {15, 10}})));
  equation
    connect(bangBangController.pump_speed, plant.pump_speed) annotation(
      Line(points = {{5, -6}, {40, -6}, {40, 24}, {14, 24}}, color = {0, 0, 127}));
    connect(plant.tank_level, bangBangController.tank_level) annotation(
      Line(points = {{-22, 24}, {-34, 24}, {-34, -6}, {-12, -6}}, color = {0, 0, 127}));
  connect(pid.heater_voltage, plant.heater_voltage) annotation(
      Line(points = {{16, 66}, {40, 66}, {40, 40}, {14, 40}}, color = {0, 0, 127}));
  connect(plant.tank_temperature, pid.tank_temperature) annotation(
      Line(points = {{-22, 40}, {-34, 40}, {-34, 66}, {-10, 66}}, color = {0, 0, 127}));
  end HeatingControlSystem;

  block PID
  parameter Real Kp = 3;
  parameter Real Ki = 0.5;
  parameter Real Kd = 0.2;
  
    Modelica.Blocks.Interfaces.RealInput tank_temperature annotation(
      Placement(transformation(origin = {-100, -32}, extent = {{-20, -20}, {20, 20}}), iconTransformation(origin = {-80, 2}, extent = {{-20, -20}, {20, 20}})));
    Modelica.Blocks.Interfaces.RealOutput heater_voltage annotation(
      Placement(transformation(origin = {200, 0}, extent = {{-10, -10}, {10, 10}}), iconTransformation(origin = {190, 0}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Blocks.Math.Gain gain(k = Kp)  annotation(
      Placement(transformation(origin = {84, 40}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Continuous.Integrator integrator(k = Ki)  annotation(
      Placement(transformation(origin = {84, 0}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Continuous.Derivative derivative(k = Kd)  annotation(
      Placement(transformation(origin = {84, -40}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Sources.Constant setpoint(k = 323.15)  annotation(
      Placement(transformation(origin = {-90, 34}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Math.Add add annotation(
      Placement(transformation(origin = {-6, 0}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Math.Gain inverse(k = -1)  annotation(
      Placement(transformation(origin = {-60, -32}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Math.MultiSum multiSum(nu = 3)  annotation(
      Placement(transformation(origin = {140, 0}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Nonlinear.Limiter voltage_limiter(uMax = 500, uMin = 0) annotation(
      Placement(transformation(origin = {173, -1}, extent = {{-10, -10}, {10, 10}})));
  equation
    connect(tank_temperature, inverse.u) annotation(
      Line(points = {{-100, -32}, {-72, -32}}, color = {0, 0, 127}));
    connect(inverse.y, add.u2) annotation(
      Line(points = {{-49, -32}, {-33.5, -32}, {-33.5, -6}, {-18, -6}}, color = {0, 0, 127}));
    connect(setpoint.y, add.u1) annotation(
      Line(points = {{-79, 34}, {-32.5, 34}, {-32.5, 6}, {-18, 6}}, color = {0, 0, 127}));
    connect(add.y, integrator.u) annotation(
      Line(points = {{6, 0}, {72, 0}}, color = {0, 0, 127}));
    connect(add.y, gain.u) annotation(
      Line(points = {{6, 0}, {26, 0}, {26, 40}, {72, 40}}, color = {0, 0, 127}));
    connect(add.y, derivative.u) annotation(
      Line(points = {{6, 0}, {26, 0}, {26, -40}, {72, -40}}, color = {0, 0, 127}));
  connect(integrator.y, multiSum.u[1]) annotation(
      Line(points = {{96, 0}, {130, 0}}, color = {0, 0, 127}));
  connect(gain.y, multiSum.u[2]) annotation(
      Line(points = {{96, 40}, {120, 40}, {120, 0}, {130, 0}}, color = {0, 0, 127}));
  connect(derivative.y, multiSum.u[3]) annotation(
      Line(points = {{96, -40}, {120, -40}, {120, 0}, {130, 0}}, color = {0, 0, 127}));
  connect(voltage_limiter.y, heater_voltage) annotation(
      Line(points = {{184, -1}, {200, -1}, {200, 0}}, color = {0, 0, 127}));
  connect(multiSum.y, voltage_limiter.u) annotation(
      Line(points = {{152, 0}, {161, 0}, {161, -1}}, color = {0, 0, 127}));
    annotation(
      Diagram(coordinateSystem(extent = {{-100, -100}, {200, 100}})),
      Icon(coordinateSystem(extent = {{-100, -100}, {200, 100}})));
end PID;
  annotation(
    uses(Modelica(version = "4.0.0")));
end HeatingSystem;