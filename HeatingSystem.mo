package HeatingSystem
  
  model HeatingSystemTask2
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
  end HeatingSystemTask2;
  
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
  annotation(
    uses(Modelica(version = "4.0.0")));
end HeatingSystem;