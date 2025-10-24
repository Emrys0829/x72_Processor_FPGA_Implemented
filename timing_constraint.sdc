# Minimal SDC for proc_memory_top_level

# Define the primary input clock
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]


# Define clk_10Hz as a generated 50kHz clock as Quartus couldn't simulate 10 Hz clock (too slow)
# If this design can operate fine at 50kHz, it can definitely operate at 10 Hz
create_generated_clock -name clk_10Hz -source [get_ports {CLOCK_50}] \
    -divide_by 1000 -multiply_by 1 [get_nets {clk_10Hz}]



derive_clock_uncertainty

