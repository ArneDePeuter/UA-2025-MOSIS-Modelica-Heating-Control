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

def get_experiment_error(g: int, calibration_data: list[int]) -> float:
    names, data = run_experiment(g)
    sim_tank_temp = data[names.index('tank.heatTransfer.states[1].T')]
    error = sse(calibration_data, sim_tank_temp)
    return error

def run_experiment(g: int):
    mat_data = simulate(
        executable_folder="../model_executables/HeatingSystem.PlantExperiment",
        executable_name="PlantExperiment",
        parameters={"thermalConductor.G": g}
    )
    names, data = read_mat(mat_data)
    return names, data

def plot_experiment(experiment_data, reference_data, filename="comparison_plot.png"):
    names, data = experiment_data
    ref_names, ref_data = reference_data
    pyplot.figure()
    pyplot.plot(ref_data[ref_names.index('time')], ref_data[ref_names.index('T')], label='Reference', linestyle='--')
    pyplot.plot(data[names.index('time')], data[names.index('tank.heatTransfer.states[1].T')], label='Simulation')
    pyplot.xlabel('Time (s)')
    pyplot.ylabel('Tank Temperature (K)')
    pyplot.legend()
    pyplot.savefig(filename)

if __name__ == "__main__":
    ref_names, ref_data = read_csv_data("calibration_data.csv")
    ref_temp = ref_data[ref_names.index('T')]

    start = 2500
    end = 7500
    best_g = min(tqdm(range(start, end + 1)), key=lambda g: get_experiment_error(g, ref_temp))
    
    print(f"Best G found: {best_g}")

    names, data = run_experiment(best_g)

    print(f"SSE: {get_experiment_error(best_g, ref_temp)}")

    plot_experiment((names, data), (ref_names, ref_data), filename=f"comparison_{best_g}.png")
