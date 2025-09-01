import subprocess
import random
import sys
import os
import webbrowser

# --- Helper Functions ---
def run_command(cmd, shell=True):
    print(f"Running: {cmd}")
    result = subprocess.run(cmd, shell=shell, capture_output=True, text=True)
    if result.stdout:
        print(result.stdout)
    if result.stderr:
        print("Error:", result.stderr)
    if result.returncode != 0:
        print(f"Command failed with return code {result.returncode}")
        exit(result.returncode)
    return result

def compile_environment():
    print("[--- Compiling Environment ---]")
    compile_cmd = (
        "vlog -quiet "
        "+incdir+../../yapp/sv +incdir+../../hbus/sv +incdir+../../channel/sv +incdir+../sv "
        "../../hbus/sv/hbus_pkg.svp "
        "../../channel/sv/channel_pkg.sv "
        "../../yapp/sv/yapp_pkg.sv "
        "../../yapp/sv/yapp_if.sv "
        "../../hbus/sv/hbus_if.sv "
        "../../channel/sv/channel_if.sv "
        "../../Encrypted/yapp_router.svh "
        "top_dut.sv"
    )
    run_command(compile_cmd)
    print("[--- Compilation Successful ---]")

def run_single_test(test_name, verbosity="UVM_MEDIUM"):
    seed = random.randint(1, 2**31 - 1)
    print(f"\n[--- Running Single Test: {test_name} with SEED={seed} ---]")
    
    vsim_cmd = (
        f"vsim -c -voptargs=+acc -sv_seed {seed} "
        f"+UVM_TESTNAME={test_name} +UVM_VERBOSITY={verbosity} "
        f"-coverage "
        f"-do \"coverage save -onexit {test_name}.ucdb; run -all; quit\" "
        f"top_dut"
    )
    run_command(vsim_cmd)
    print(f"\n[--- Test '{test_name}' Complete. Coverage saved to {test_name}.ucdb ---]")

def run_regression(test_list):
    print("\n[--- Starting Full Regression ---]")
    # Clean previous results
    run_command("rm -rf logs cov_work regression.ucdb *.ucdb coverage_report")
    run_command("mkdir -p logs")

    for test in test_list:
        seed = random.randint(1, 2**31 - 1)
        print(f"\n[==================== Running Test: {test} with SEED={seed} ====================]")
        
        vsim_cmd = (
            f"vsim -c -voptargs=+acc -sv_seed {seed} "
            f"+UVM_TESTNAME={test} +UVM_VERBOSITY=UVM_LOW "
            f"-coverage "
            f"-do \"coverage save -onexit {test}.ucdb; run -all; quit\" "
            f"top_dut"
        )
        log_file_path = f"logs/{test}.log"
        with open(log_file_path, "w") as log_file:
            result = subprocess.run(vsim_cmd, shell=True, text=True, stdout=log_file, stderr=subprocess.STDOUT)
            if result.returncode != 0:
                print(f"!!! SIMULATION FAILED for {test}. Check log: {log_file_path} !!!")
            else:
                print(f"+++ SIMULATION PASSED for {test}. Log: {log_file_path} +++")

    # --- NEW: Merge, Report, and Open ---
    
    # 1. Merge all the coverage databases into one
    print("\n[--- Merging Coverage Results ---]")
    ucdb_files = " ".join([f"{test}.ucdb" for test in test_list])
    merge_cmd = f"vcover merge -out regression.ucdb {ucdb_files}"
    run_command(merge_cmd)

    # 2. Generate an HTML report from the merged database
    print("\n[--- Generating HTML Coverage Report ---]")
    report_dir = "coverage_report"
    run_command(f"mkdir -p {report_dir}")
    report_cmd = f"vcover report -html -output {report_dir} regression.ucdb"
    run_command(report_cmd)

    # 3. Automatically open the report in Firefox
    print(f"\n[--- Opening report in Firefox... ---]")
    report_path = os.path.join(report_dir, 'summary.html')
    try:
        webbrowser.get('firefox').open('file://' + os.path.abspath(report_path))
    except webbrowser.Error:
        print("Could not find Firefox. Please open the report manually:")
        print(f"file://{os.path.abspath(report_path)}")

    print("\n[--- Regression Complete ---]")


# --- Main Script Execution ---

compile_environment()

regression_list = [
    "simple_test",
    "virtual_seq_test",
    "dropped_packet_test",
    "disable_while_sending_test",
    "directed_api_test"
]

# Check for command-line arguments
if len(sys.argv) > 1:
    test_to_run = sys.argv[1]
    verbosity_level = "UVM_MEDIUM"
    if len(sys.argv) > 2:
        verbosity_level = sys.argv[2]
    run_single_test(test_to_run, verbosity_level)
else:
    run_regression(regression_list)
