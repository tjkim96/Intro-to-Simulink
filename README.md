# Intro to Simulink

MATLAB scripts and Simulink models for the Intro to Simulink video course.

- Course website: https://tjkim96.github.io/intro-to-simulink/
- YouTube channel: https://www.youtube.com/@jaisohnkim

You need MATLAB and Simulink. The files were made in R2026a and haven't been tested in earlier releases.

## first-model/car-power

Used in *Build Your First Simulink Model*. Run `car_parameters.m`, open `car_power.slx`, and click **Run**.

## first-model/cooling

Used in *How to Model a Differential Equation in Simulink* and *Initial Conditions and Reference Checks*. Download the whole folder, because the files use each other. Run `cooling_init.m`, open `cooling.slx`, and click **Run**. Then run `cooling_demo(p)` to compare the model with the exact solution.

`cooling_demo(p,'step')` needs `cooling_step.slx`, which you make in the second video by replacing the `Constant` block with a `Step` block.

## first-model/homework

The four homework problems for the first topic. The problem statements and the solution document are PDFs on the [topic page](https://tjkim96.github.io/intro-to-simulink/first-model.html).

- `starter/`: starter models, parameter scripts, and check scripts. Download the whole folder.
- `solutions/`: solution models. Try the problems first. Run the problem's parameter script from `starter/` before you run its solution model.
