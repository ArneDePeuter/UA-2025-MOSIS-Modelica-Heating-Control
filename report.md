## Task 1: Modelling the hydronic system**

---

<img src="./images/HeatingSystem.png" alt="Task 1 system" width="300" height="200">

*Figure 1: Task 1 system*

We recreated the system under study just as specified in the assignment. In Figure 1 you can see our model visually.


<img src="./images/test.png" alt="Task 1 graph" width="300" height="200">

*Figure 2: Task 1 graph*

Figure 2 shows the requested graph, visualizing the tank water level, the mass flow rate through the outlet valve, and the valve opening signal over a simulation period of one hour with a step-size of 1 second.

When extending the simulation to 4 hours, the following error occurred:

```
Assertion violated: (tank.level <= tank.fluidLevel_max)
--> "Vessel is overflowing (fluidLevel > fluidLevel_max = 3.0001)"
```

This indicates that the tank overflows once it reaches its maximum fluid level. A suitable solution is to actively control the pump. We are going to do that with a *bang–bang controller*, which switches the pump on and off to keep the tank level within a desired range. More precisely, the tank’s level must always be between 80% and 95% of the tank's capacity, ensuring that the tank neither runs dry nor overflows.

