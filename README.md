ESI Cache Coherence Controller

A Verilog RTL implementation and functional verification project for a three-state ESI (Invalid–Shared–Exclusive) cache coherence controller.

Overview

The controller manages cache-line coherence based on:

Local CPU read/write requests
External read-miss snoops
External write-miss snoops
External invalidation requests

The design uses a 3-state FSM and generates registered bus requests for read, write, and invalidation transactions.

System Architecture
                 CPU
                  │
          ┌───────┴───────┐
          │               │
     CPU Read        CPU Write
          │               │
          └───────┬───────┘
                  │
                  ▼
        ┌───────────────────┐
        │ ESI Cache         │
        │ Coherence         │
        │ Controller        │
        │                   │
        │ I  S  E FSM       │
        └─────────┬─────────┘
                  │
        ┌─────────┼──────────┐
        │         │          │
        ▼         ▼          ▼
    Bus Read   Bus Write   Bus Invalidate
Cache States
State	Meaning
I – Invalid	Cache does not have a valid copy
S – Shared	Cache has a copy that may be shared
E – Exclusive	Cache has exclusive ownership
State Transitions
Current State	Event	Next State	Bus Action
I	CPU Read	S	Bus Read
I	CPU Write	E	Bus Write
S	CPU Read	S	None
S	CPU Write	E	Bus Invalidate
E	CPU Read	E	None
E	CPU Write	E	None
E	External Read Miss	S	None
S/E	External Write Miss	I	None
S/E	External Invalidate	I	None
RTL Design

The RTL is implemented using a two-process FSM architecture:

Combinational logic calculates the next state and next bus requests.
Sequential logic updates the state and registered bus outputs on the rising clock edge.

The controller uses:

Synchronous active-low reset
Registered bus request outputs
Priority-based request handling
Illegal-state recovery to Invalid
Verification

A self-checking Verilog testbench was developed with:

Reference-model-based expected-value generation
Automated PASS/FAIL checking
Reset verification
FSM state verification
Bus-output verification
Pulse deassertion checking
Directed corner-case testing
Key Corner Cases Verified
Snoop priority over CPU requests
CPU write priority over CPU read when both are asserted
Simultaneous CPU read/write requests
External read/write/invalidate events
No-op transitions in Shared and Exclusive states
Illegal FSM state (2'b11) recovery
One-cycle bus-request assertion and deassertion
Reset behavior

66 simulation test cases were executed to validate functional behavior and FSM coverage.

Project Structure
ESI-Cache-Coherence-Controller/
│
├── rtl/
│   └── esi_cache_controller.v
│
├── tb/
│   └── esi_cache_controller_tb.v
│
├── docs/
│
└── README.md
Tools
Verilog HDL
RTL Simulation
FSM-based Design
Functional Verification
Reference Model / Self-Checking Testbench
Key Highlights
3-state ESI cache-coherence FSM
Registered bus transaction outputs
Snoop-over-CPU priority handling
Illegal-state recovery
Self-checking verification environment
66 directed simulation test cases
Reset and FSM coverage
Corner-case and priority verification
Author

Neel Parikh
