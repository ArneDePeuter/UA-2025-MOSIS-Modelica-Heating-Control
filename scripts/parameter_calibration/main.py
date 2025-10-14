import os
from scipy import io
from typing import Any
from matplotlib import pyplot

def simulate(executable_folder: str, executable_name: str, parameters: dict) -> (Any | dict):
    cur_dir = os.getcwd()
    os.chdir(executable_folder)
    simulationCommand = f"./{executable_name} -override "
    simulationCommand += ', '.join([f"{key}={value}" for key, value in parameters.items()])
    print(simulationCommand)
    os.system(simulationCommand)
    matFileName = executable_name + '_res.mat'
    mat = io.loadmat(matFileName)
    os.chdir(cur_dir)
    return mat

def read_mat(data_mat):
    names = [''] * len(data_mat['name'][0])
    data = [None] * len(names)
    # Check if the matrix of metadatas are transposed.
    if data_mat['Aclass'][3] == 'binTrans':
        # If the matrix of  matadata needs to be transposed, the names nead to be read from each string
        for x in range(len(data_mat['name'])):
            for i in range(len(data_mat['name'][x])):
                if data_mat['name'][x][i] != '\x00':
                    names[i] = names[i] + data_mat['name'][x][i]
        # If the matrix of metadata needs to be transposed, the index of variable trace needs to be read in a transposed fashion
        for i in range(len(names)):
            # If it is a variable, read the whole array
            if (data_mat['dataInfo'][0][i] == 0) or (data_mat['dataInfo'][0][i] == 2):
                data[i] = data_mat['data_2'][data_mat['dataInfo'][1][i]-1]
            # If it is a parameter, read only the first value
            elif data_mat['dataInfo'][0][i] == 1:
                data[i] = data_mat['data_1'][data_mat['dataInfo'][1][i]-1][0]
    else:
        # If the matrix of metadata need not be transposed, the names can be read directly as individual strings
        names = data_mat['name']
        # If the matrix of metadata need not be transposed, the index of variable trace needs to be read directly
        for i in range(len(names)):
            # If it is a variable, read the whole array
            if (data_mat['dataInfo'][i][0] == 0) or (data_mat['dataInfo'][i][0] == 2):
                data[i] = data_mat['data_2'][data_mat['dataInfo'][i][1]-1]
            # If it is a parameter, read only the first value
            elif data_mat['dataInfo'][i][0] == 1:
                data[i] = data_mat['data_1'][data_mat['dataInfo'][i][1]-1][0]
    # Return the names of variables, and their corresponding values
    return [names,data]

def open_plot_data(xdata, ydata, xLabel, yLabel):
    figure, axis = pyplot.subplots()
    axis.plot(xdata, ydata)
    pyplot.xlabel(xLabel)
    pyplot.ylabel(yLabel)
    pyplot.savefig("plot.png")

def read_csv_data(file_name):
    with open(file_name, 'r') as f:
        lines = f.readlines()
    names = lines[0].strip().split(',')
    data = [[] for _ in names]
    for line in lines[1:]:
        values = line.strip().split(',')
        for i, value in enumerate(values):
            data[i].append(float(value))
    return names, data

def sse(actual, simulated):
    return sum((a - p) ** 2 for a, p in zip(actual, simulated))

if __name__ == "__main__":
    mat_data = simulate(
        executable_folder="../../executables/HeatingSystem.PlantExperiment", 
        executable_name="PlantExperiment",
        parameters={
            "thermalConductor.G": 6000
        })
    names, data = read_mat(mat_data)
    ref_names, ref_data = read_csv_data("calibration_data.csv")

    # plot tank temperature vs time from simulation with reference data
    pyplot.figure()
    pyplot.plot(data[names.index('time')], data[names.index('tank.heatTransfer.states[1].T')], label='Simulation')
    pyplot.plot(ref_data[ref_names.index('time')], ref_data[ref_names.index('T')], label='Reference', linestyle='--')
    pyplot.xlabel('Time (ms)')
    pyplot.ylabel('Tank Temperature (K)')
    pyplot.legend()
    pyplot.savefig("comparison_plot.png")
