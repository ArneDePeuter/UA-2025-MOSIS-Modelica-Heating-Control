from pathlib import Path
import subprocess
from typing import Any, Mapping
from scipy import io
from matplotlib import pyplot
from tqdm import tqdm

def simulate(executable_folder: str, executable_name: str, parameters: Mapping[str, Any]) -> dict:
    exe_dir = Path(executable_folder).resolve()

    override_arg = ",".join(f"{k}={v}" for k, v in parameters.items())
    
    subprocess.run(
        [f"./{executable_name}", "-override", override_arg],
        cwd=str(exe_dir),
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=True
    )

    mat_path = exe_dir / f"{executable_name}_res.mat"
    return io.loadmat(str(mat_path))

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

def sse(experiment, calibration):
    return sum((e - c) ** 2 for e, c in zip(experiment, calibration))

def plot_experiment(time, experiment_temps, calibration_temps, filename="comparison_plot.png"):
    pyplot.figure()
    pyplot.plot(time, calibration_temps, label='Calibration', linestyle='--')
    pyplot.plot(time, experiment_temps, label='Simulation')
    pyplot.xlabel('Time (s)')
    pyplot.ylabel('Temperature (K)')
    pyplot.legend()
    pyplot.savefig(filename)

def get_temperatures(g):
    mat_data = simulate(
        executable_folder="../model_executables/HeatingSystem.PlantExperiment",
        executable_name="PlantExperiment",
        parameters={"thermalConductor.G": g}
    )
    names, data = read_mat(mat_data)
    return data[names.index('tank.heatTransfer.states[1].T')]

def get_error(g, calibration_temp):
    sim_tank_temp = get_temperatures(g)
    return sse(sim_tank_temp, calibration_temp)

if __name__ == "__main__":
    calibration_names, calibration_data = read_csv_data("calibration_data.csv")
    calibration_time = calibration_data[calibration_names.index('time')]
    calibration_temp = calibration_data[calibration_names.index('T')]
    start, end = 2500, 7500

    best_g = min(tqdm(range(start, end + 1)), key=lambda x: get_error(x, calibration_temp))
    # we recalculate here because storing all the T's would be memory intensive
    temp = get_temperatures(best_g)
    error = sse(temp, calibration_temp)

    plot_experiment(calibration_time, temp, calibration_temp, filename="plot.png")
    print(f"Best G: {best_g} with SSE: {error}")
