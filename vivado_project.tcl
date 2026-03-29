# Vivado TCL script to create and simulate the Radar Anomaly Detector project
# Usage: vivado -mode batch -source vivado_project.tcl
# Or in Vivado TCL console: source vivado_project.tcl

# Project configuration
set project_name "radar_anomaly_detector"
set project_dir "./vivado_project"
set top_module "radar_anomaly_detector"
set testbench "tb_radar_anomaly_detector"

# Target FPGA (change as needed)
# ZedBoard: xc7z020clg484-1
# Zybo: xc7z010clg400-1
# PYNQ-Z1: xc7z020clg400-1
set fpga_part "xc7z020clg484-1"

puts "=========================================="
puts "Creating Vivado Project"
puts "=========================================="
puts "Project: $project_name"
puts "Target: $fpga_part"
puts ""

# Create project
create_project $project_name $project_dir -part $fpga_part -force

# Add RTL source files
puts "Adding RTL source files..."
add_files [list \
    mac_unit.v \
    conv1d_layer.v \
    fc_layer.v \
    argmax.v \
    radar_anomaly_detector.v \
]

# Add simulation files
puts "Adding simulation files..."
add_files -fileset sim_1 tb_radar_anomaly_detector.v

# Set top module
set_property top $top_module [current_fileset]

# Set testbench as top for simulation
set_property top $testbench [get_filesets sim_1]

# Update compile order
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts ""
puts "=========================================="
puts "Project created successfully!"
puts "=========================================="
puts ""

# Optional: Run synthesis
set run_synthesis 0
if {$run_synthesis} {
    puts "Running synthesis..."
    launch_runs synth_1
    wait_on_run synth_1
    
    # Open synthesized design
    open_run synth_1
    
    # Report utilization
    report_utilization -file $project_dir/utilization.txt
    
    puts "Synthesis complete. Check $project_dir/utilization.txt for resource usage."
}

# Optional: Run simulation
set run_simulation 1
if {$run_simulation} {
    puts "=========================================="
    puts "Running Behavioral Simulation"
    puts "=========================================="
    puts ""
    
    # Set simulation properties
    set_property -name {xsim.simulate.runtime} -value {5000ns} -objects [get_filesets sim_1]
    
    # Launch simulation
    launch_simulation
    
    # Run simulation
    run 5000ns
    
    puts ""
    puts "Simulation complete!"
    puts "Check waveform window for results."
}

puts ""
puts "=========================================="
puts "Next Steps:"
puts "=========================================="
puts "1. Review simulation waveforms"
puts "2. Run synthesis: launch_runs synth_1"
puts "3. Run implementation: launch_runs impl_1"
puts "4. Generate bitstream: launch_runs impl_1 -to_step write_bitstream"
puts ""
