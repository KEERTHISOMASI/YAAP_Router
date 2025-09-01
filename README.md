# UVM Verification Environment for a YAPP Router

This repository contains a complete, industry-standard UVM (Universal Verification Methodology) testbench built from the ground up to verify a YAPP (Yet Another Packet Protocol) router. The project was developed incrementally through the labs of the "SystemVerilog Advanced Verification Using UVM" course.

The environment is built to be modular, reusable, and self-checking, demonstrating a wide range of advanced verification concepts from basic UVC construction to system-level, coverage-driven verification.

## Project Overview

### The DUT: YAPP Packet Router

The Design Under Test (DUT) is a packet router with three primary interfaces:
1.  **YAPP Input Port**: Receives variable-length data packets based on the YAPP protocol.
2.  **Channel Output Ports**: Routes incoming packets to one of three output channels based on a 2-bit address in the packet header.
3.  **HBUS Host Interface**: A simple host bus used to read and write internal configuration registers, such as the `MAXPKT_SIZE` and `ROUTER_EN` registers.



The packet structure consists of a header (length and address), a variable-size payload, and a parity byte.



### The Verification Environment Architecture

The final testbench is a sophisticated, multi-UVC environment orchestrated by a virtual sequencer. It features a complete closed-loop, self-checking system.

* **YAPP UVC**: An input UVC built from scratch to generate and drive YAPP packet stimulus.
* **Channel UVCs**: Three instances of a pre-built UVC to monitor the three output channels.
* **HBUS UVC**: A pre-built UVC to act as a master for configuring the DUT's registers.
* **Router Module UVC**: A custom, module-level verification component containing:
    * A **Reference Model** to predict DUT behavior (e.g., which packets should be dropped).
    * A **Scoreboard** that uses TLM analysis ports to compare packets sent from the reference model to those received by the channel monitors.
* **Virtual Sequencer**: A top-level sequencer that coordinates stimulus across the YAPP and HBUS UVCs to create realistic, system-level test scenarios.

---

## Lab-by-Lab Breakdown and Instructions

This section details the objective of each lab and provides the specific commands to run the key test for that stage of development. All commands should be run from within the respective `labXX/tb` directory.

### Lab 1: Creating a Stimulus Model
* **Objective**: Define the basic data transaction (`yapp_packet`) using `uvm_sequence_item` and explore UVM's field automation macros and constrained randomization.
* **How to Run**:
    ```bash
    cd lab01/tb
    # This lab uses a simple top.sv to generate and print 5 packets.
    vsim -c -do "run -all; quit" top.sv -f run.f
    ```

### Lab 2: Creating a Simple UVC
* **Objective**: Build the fundamental components of a UVC (driver, sequencer, monitor, agent, env) and learn to print the testbench topology.
* **How to Run**:
    ```bash
    cd lab02/tb
    # This test runs a pre-defined sequence to send 5 random packets.
    vsim -c -do "run -all; quit" top.sv -f run.f
    ```

### Lab 3: Adding Test Classes
* **Objective**: Move test control from the top-level module into a proper UVM test class (`base_test`) that extends `uvm_test`.
* **How to Run**:
    ```bash
    cd lab03/tb
    # The test to run is now specified on the command line.
    python3 run.py base_test
    ```

### Lab 4: Using the UVM Factory
* **Objective**: Refactor the testbench to use the UVM factory (`::type_id::create()`) for component creation. Create new tests to demonstrate factory overrides and configuration database (`uvm_config_db`) usage.
* **How to Run**:
    ```bash
    cd lab04/tb
    # Run a test that uses a factory override to constrain packet generation.
    python3 run.py short_packet_test
    ```

### Lab 5: Generating UVM Sequences
* **Objective**: Develop a comprehensive library of constrained-random sequences to generate interesting and complex stimulus patterns.
* **How to Run**:
    ```bash
    cd lab05/tb
    # Runs an exhaustive test that executes all sequences from a sequence library.
    python3 run.py exhaustive_seq_test
    ```

### Lab 6: Connecting to the DUT
* **Objective**: Bridge the gap between the UVM testbench and the RTL by connecting the driver and monitor to the DUT using a SystemVerilog `virtual interface`.
* **How to Run**:
    ```bash
    cd lab06/tb
    # Runs a simple test sending packets through the actual DUT.
    python3 run.py dut base_test
    ```

### Lab 7: Integrating Multiple UVCs
* **Objective**: Assemble the full system-level environment by instantiating and connecting the pre-built HBUS and Channel UVCs alongside the YAPP UVC.
* **How to Run**:
    ```bash
    cd lab07/tb
    # Runs a test that sends packets and verifies they are routed to the correct output channels.
    python3 run.py dut simple_test
    ```

### Lab 8: Writing System-Level Tests
* **Objective**: Create a **virtual sequencer** to coordinate stimulus between the YAPP and HBUS UVCs, enabling complex, synchronized, system-level test scenarios.
* **How to Run**:
    ```bash
    cd lab08/tb
    # Runs a virtual sequence that first programs the DUT via HBUS, then sends YAPP packets.
    python3 run.py dut virtual_seq_test
    ```

### Lab 9 (A, B, C): Scoreboarding and TLM
* **Objective**: Implement a fully automated self-checking environment.
    * **9A**: Create a scoreboard that uses TLM analysis ports to receive transactions from the monitors and compare expected vs. actual results.
    * **9B**: Create a predictive **reference model** and wrap it with the scoreboard into a reusable, module-level verification component (`router_module_env`).
    * **9C**: Refactor the module-level UVC to use TLM `export`s for better encapsulation.
* **How to Run (from final lab directory)**:
    ```bash
    cd lab09c/tb
    python3 run.py dut virtual_seq_test
    ```

### Lab 10 & B: Advanced Tests and Functional Coverage
* **Objective**: Write targeted tests for specific DUT features and add a functional coverage model to measure verification completeness.
    * **Lab 10**: Create advanced virtual sequences and a test-level API for writing directed tests.
    * **Lab B**: Implement `covergroup`s in the monitor to track which packet lengths, addresses, and parity types have been stimulated.
* **How to Run**:
    ```bash
    cd labB/tb
    # To run the full regression and generate a merged coverage report:
    python3 run.py

    # To run a single test (e.g., the API test):
    python3 run.py directed_api_test
    ```
After the regression, a merged coverage database `regression.ucdb` is created. An HTML report can be generated with `vcover report -html -output coverage_report regression.ucdb`.

---

## Dependencies
* **Simulator**: Mentor Graphics QuestaSim / ModelSim
* **UVM Version**: UVM 1.1d (or compatible)
