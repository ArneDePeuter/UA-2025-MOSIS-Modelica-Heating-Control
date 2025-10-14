package HeatingSystem
  
  model HeatingSystemTask1
    Modelica.Fluid.Pipes.StaticPipe inlet_pipe(diameter(displayUnit = "mm") = 0.09718, redeclare package Medium = Modelica.Media.Water.StandardWater, length = 38, height_ab = 38) annotation(
      Placement(transformation(origin = {-8, 70}, extent = {{-10, -10}, {10, 10}}, rotation = 90)));
    inner Modelica.Fluid.System system(p_ambient = 1e5, T_ambient = 290.15) annotation(
      Placement(transformation(origin = {-70, 170}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Fluid.Vessels.OpenTank tank(nPorts = 2, T_start = system.T_ambient, portsData(diameter(each displayUnit = "mm") = {0.09718, 0.07934}, height = {3, 0}), redeclare package Medium = Modelica.Media.Water.StandardWater, height = 3, crossArea = 20) annotation(
      Placement(transformation(origin = {38, 164}, extent = {{-20, -20}, {20, 20}})));
    Modelica.Fluid.Pipes.StaticPipe outlet_pipe(length = 15, diameter(displayUnit = "mm") = 0.07934, redeclare package Medium = Modelica.Media.Water.StandardWater, height_ab = -15) annotation(
      Placement(transformation(origin = {37, 71}, extent = {{-10, -10}, {10, 10}}, rotation = -90)));
    Modelica.Fluid.Valves.ValveLinear outlet_valve(m_flow_start = 0.5, redeclare package Medium = Modelica.Media.Water.StandardWater, dp_nominal = 1e4, m_flow_nominal = 0.5) annotation(
      Placement(transformation(origin = {132, -8}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Fluid.Sources.FixedBoundary underground_water_reservoir(nPorts = 1, redeclare package Medium = Modelica.Media.Water.StandardWater, p = system.p_ambient, T = 288.15) annotation(
      Placement(transformation(origin = {-68, -46}, extent = {{-10, -10}, {10, 10}})));
    Modelica.Fluid.Sources.FixedBoundary sink(redeclare package Medium = Modelica.Media.Water.StandardWater, nPorts = 1, p = system.p_ambient) annotation(
      Placement(transformation(origin = {170, -9}, extent = {{-10, -10}, {10, 10}}, rotation = 180)));
    Modelica.Blocks.Tables.CombiTable1Ds valve_opening_map(table = [0, 0.09; 3600, 0.07; 7200, 0.07; 10800, 0.12; 14400, 0.41; 18000, 0.45; 21600, 0.48; 25200, 0.61; 28800, 0.53; 32400, 0.60; 36000, 0.59; 39600, 0.48; 43200, 0.43; 46800, 0.37; 50400, 0.44; 54000, 0.38; 57600, 0.46; 61200, 0.53; 64800, 0.50; 68400, 0.59; 72000, 0.60; 75600, 0.51; 79200, 0.35; 82800, 0.23], smoothness = Modelica.Blocks.Types.Smoothness.ConstantSegments) annotation(
      Placement(transformation(origin = {132, 20}, extent = {{-10, -10}, {10, 10}}, rotation = 270)));
    Modelica.Blocks.Sources.ContinuousClock continuousClock annotation(
      Placement(transformation(origin = {132, 54}, extent = {{-10, -10}, {10, 10}}, rotation = -90)));
  Modelica.Fluid.Machines.PrescribedPump pump(redeclare package Medium = Modelica.Media.Water.StandardWater, checkValveHomotopy = Modelica.Fluid.Types.CheckValveHomotopyType.Closed, N_nominal = 1450, redeclare function flowCharacteristic = Modelica.Fluid.Machines.BaseClasses.PumpCharacteristics.quadraticFlow(V_flow_nominal (each displayUnit = "l/s")= {0, 0.003, 0.006}, head_nominal = {80, 60, 30}), V = 0.005, checkValve = true, energyDynamics = Modelica.Fluid.Types.Dynamics.DynamicFreeInitial, massDynamics = Modelica.Fluid.Types.Dynamics.DynamicFreeInitial)  annotation(
      Placement(transformation(origin = {-38, -46}, extent = {{-10, -10}, {10, 10}})));
  equation
    connect(outlet_valve.port_b, sink.ports[1]) annotation(
      Line(points = {{142, -8}, {160, -8}, {160, -9}}, color = {0, 127, 255}));
    connect(valve_opening_map.y[1], outlet_valve.opening) annotation(
      Line(points = {{132, 9}, {132, 0}}, color = {0, 0, 127}));
  connect(pump.port_b, inlet_pipe.port_a) annotation(
      Line(points = {{-28, -46}, {-8, -46}, {-8, 60}}, color = {0, 127, 255}));
  connect(pump.port_a, underground_water_reservoir.ports[1]) annotation(
      Line(points = {{-48, -46}, {-58, -46}}, color = {0, 127, 255}));
  connect(continuousClock.y, valve_opening_map.u) annotation(
      Line(points = {{132, 43}, {132, 32}}, color = {0, 0, 127}));
  connect(inlet_pipe.port_b, tank.ports[1]) annotation(
      Line(points = {{-8, 80}, {-8, 184}, {38, 184}, {38, 144}}, color = {0, 127, 255}));
  connect(outlet_pipe.port_b, outlet_valve.port_a) annotation(
      Line(points = {{37, 61}, {37, -8}, {122, -8}}, color = {0, 127, 255}));
  connect(outlet_pipe.port_a, tank.ports[2]) annotation(
      Line(points = {{37, 81}, {38, 81}, {38, 144}}, color = {0, 127, 255}));
    annotation(
      Diagram(coordinateSystem(extent = {{-100, -100}, {200, 200}})),
      Icon(coordinateSystem(extent = {{-100, -100}, {200, 200}})));
  end HeatingSystemTask1;

  model PlantModel
    extends HeatingSystem.HeatingSystemTask1(tank(use_HeatTransfer = true, redeclare model HeatTransfer = Modelica.Fluid.Vessels.BaseClasses.HeatTransfer.IdealHeatTransfer));
  Modelica.Electrical.Analog.Sources.SignalVoltage voltage_source annotation(
      Placement(transformation(origin = {149, 146}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Nonlinear.Limiter voltage_limiter(uMax = 500, uMin = -500) annotation(
      Placement(transformation(origin = {133, 176}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Sources.Constant const(k = 450) annotation(
      Placement(transformation(origin = {105, 176}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Electrical.Analog.Basic.Resistor resistor(useHeatPort = true, R(displayUnit = "mOhm") = 0.2) annotation(
      Placement(transformation(origin = {107, 134}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Thermal.HeatTransfer.Components.ThermalConductor thermalConductor(G = 5963)  annotation(
      Placement(transformation(origin = {-44, 140}, extent = {{10, -10}, {-10, 10}}, rotation = -0)));
  Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature(T = system.T_ambient)  annotation(
      Placement(transformation(origin = {-78, 140}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Electrical.Analog.Basic.Ground ground annotation(
      Placement(transformation(origin = {182, 132}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor temperatureSensor annotation(
      Placement(transformation(origin = {-44, 100}, extent = {{10, -10}, {-10, 10}}, rotation = -0)));
  equation
    connect(voltage_limiter.y, voltage_source.v) annotation(
      Line(points = {{144, 176}, {149, 176}, {149, 158}}, color = {0, 0, 127}));
    connect(const.y, voltage_limiter.u) annotation(
      Line(points = {{116, 176}, {121, 176}}, color = {0, 0, 127}));
    connect(voltage_source.n, resistor.n) annotation(
      Line(points = {{159, 146}, {171, 146}, {171, 134}, {117, 134}}, color = {0, 0, 255}));
    connect(resistor.p, voltage_source.p) annotation(
      Line(points = {{97, 134}, {87, 134}, {87, 146}, {139, 146}}, color = {0, 0, 255}));
  connect(tank.heatPort, thermalConductor.port_a) annotation(
      Line(points = {{18, 164}, {-16, 164}, {-16, 140}, {-34, 140}}, color = {191, 0, 0}));
  connect(fixedTemperature.port, thermalConductor.port_b) annotation(
      Line(points = {{-68, 140}, {-54, 140}}, color = {191, 0, 0}));
  connect(resistor.heatPort, tank.heatPort) annotation(
      Line(points = {{108, 124}, {12, 124}, {12, 161.625}, {18, 161.625}, {18, 164}}, color = {191, 0, 0}));
  connect(voltage_source.n, ground.p) annotation(
      Line(points = {{160, 146}, {182, 146}, {182, 142}}, color = {0, 0, 255}));
  connect(temperatureSensor.port, tank.heatPort) annotation(
      Line(points = {{-34, 100}, {18, 100}, {18, 164}}, color = {191, 0, 0}));
  annotation(
      Diagram(coordinateSystem(extent = {{-100, -100}, {200, 200}})),
      Icon(coordinateSystem(extent = {{-100, -100}, {200, 200}})));
end PlantModel;

  model PlantExperiment
  Modelica.Fluid.Vessels.OpenTank tank(redeclare package Medium = Modelica.Media.Water.StandardWater, T_start(displayUnit = "K") = 323.15, crossArea = 20, height = 3, nPorts = 2, portsData(diameter(each displayUnit = "mm") = {0.09718, 0.07934}, height = {3, 0}), use_HeatTransfer = true, level_start = 1.5, redeclare model HeatTransfer = Modelica.Fluid.Vessels.BaseClasses.HeatTransfer.IdealHeatTransfer) annotation(
      Placement(transformation(origin = {44, 47}, extent = {{-20, -20}, {20, 20}})));
  inner Modelica.Fluid.System system(T_ambient = 290.15, p_ambient = 1e5) annotation(
      Placement(transformation(origin = {-80, 83}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Thermal.HeatTransfer.Components.ThermalConductor thermalConductor(G = 2500)  annotation(
      Placement(transformation(origin = {-16, 48}, extent = {{10, -10}, {-10, 10}}, rotation = -0)));
  Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature(T = system.T_ambient)  annotation(
      Placement(transformation(origin = {-64, 48}, extent = {{-10, -10}, {10, 10}})));
  equation
  connect(tank.heatPort, thermalConductor.port_a) annotation(
      Line(points = {{24, 48}, {-6, 48}}, color = {191, 0, 0}));
  connect(fixedTemperature.port, thermalConductor.port_b) annotation(
      Line(points = {{-54, 48}, {-26, 48}}, color = {191, 0, 0}));
  end PlantExperiment;
  annotation(
    uses(Modelica(version = "4.0.0")));
end HeatingSystem;