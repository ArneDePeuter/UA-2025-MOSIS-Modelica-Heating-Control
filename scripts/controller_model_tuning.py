from pathlib import Path
import subprocess
from typing import Any, Mapping
from scipy import io
from tqdm import tqdm
from uuid import uuid4
from concurrent.futures import ThreadPoolExecutor, as_completed
from math import inf
from functools import partial

def simulate(executable_folder: str, executable_name: str, parameters: Mapping[str, Any]) -> dict:
    exe_dir = Path(executable_folder).resolve()
    output_file = f"{uuid4().hex}.mat"

    override_arg = ",".join(f"{k}={v}" for k, v in parameters.items())
    
    subprocess.run(
        [f"./{executable_name}", "-r", output_file, "-override", override_arg],
        cwd=str(exe_dir),
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=True
    )

    file_path = exe_dir / output_file
    mat_data = io.loadmat(str(file_path))
    file_path.unlink(missing_ok=True)
    return mat_data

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

def get_temperatures(g):
    mat_data = simulate(
        executable_folder="../model_executables/HeatingSystem.PlantExperiment",
        executable_name="PlantExperiment",
        parameters={"thermalConductor.G": g}
    )
    names, data = read_mat(mat_data)
    return data[names.index('tank.heatTransfer.states[1].T')]

def sum_when_cooler(temperatures: list[float], t_setpoint: float) -> float:
    return sum(max(0, t_setpoint - t) for t in temperatures)

def sum_abs_diff(temperatures: list[float], t_setpoint: float) -> float:
    return sum(abs(t_setpoint - t) for t in temperatures)

def eval_combo(combo, cost_function):
    kp, ki, kd = combo
    mat_data = simulate(
        executable_folder="../model_executables/HeatingSystem.HeatingControlSystem",
        executable_name="HeatingControlSystem",
        parameters={"pid.Kp": kp, "pid.Ki": ki, "pid.Kd": kd},
    )
    names, data = read_mat(mat_data)
    calibration_temps = data[names.index('plant.tank_temperature')]
    score = cost_function(calibration_temps, t_setpoint=323.15)
    return score, combo

if __name__ == "__main__":
    kps = range(100, 500+1, 100)
    kis = [num/10 for num in range(0, 10+1, 1)]
    kds = range(30, 40+1, 1)

    eval_combo = partial(eval_combo, cost_function=sum_when_cooler)

    best = (inf, None)
    max_workers = 5

    with ThreadPoolExecutor(max_workers=max_workers) as ex:
        futures = [ex.submit(eval_combo, (kp, ki, kd)) for kp in kps for ki in kis for kd in kds]
        for fut in tqdm(as_completed(futures), total=len(futures)):
            res = fut.result()
            best = min(best, res, key=lambda x: x[0])
           
    print(f"Best parameters (Kp, Ki, Kd): {best[1]} with score: {best[0]}")
