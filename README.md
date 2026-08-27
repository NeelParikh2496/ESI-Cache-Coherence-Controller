# ESI Cache Coherence Controller

A Verilog RTL implementation and functional verification project for a three-state ESI (Invalid–Shared–Exclusive) cache coherence controller.

## Overview

The ESI cache coherence controller manages cache-line state transitions based on local CPU requests and external snoop events.

### Inputs

- `cpu_read_req` — CPU requests a read operation
- `cpu_write_req` — CPU requests a write operation
- `ext_read_miss` — External agent generates a read miss
- `ext_write_miss` — External agent generates a write miss
- `ext_invalidate_req` — External agent requests cache-line invalidation
- `clk` — System clock
- `resetn` — Synchronous active-low reset

### Outputs

- `current_state` — Current FSM state
- `state_i` — Invalid-state indication
- `state_s` — Shared-state indication
- `state_e` — Exclusive-state indication
- `bus_read_req` — Registered bus-read request
- `bus_write_req` — Registered bus-write request
- `bus_invalidate_req` — Registered bus-invalidate request

## System Architecture

The controller is implemented using a three-state FSM:

- **Invalid (I)** — Cache does not contain a valid copy
- **Shared (S)** — Cache contains a copy that may be shared with other agents
- **Exclusive (E)** — Cache contains an exclusive copy

```text
                  CPU
                   |
           +-------+-------+
           |               |
      CPU Read        CPU Write
           |               |
           +-------+-------+
                   |
                   v
        +----------------------+
        | ESI Cache Coherence  |
        |      Controller      |
        |                      |
        |    I <-> S <-> E     |
        +----------+-----------+
                   |
          +--------+---------+
          |        |         |
          v        v         v
       Bus Read  Bus Write  Bus Invalidate

       External Snoop Events
                |
        +-------+-------+
        |       |       |
       Read    Write   Invalidate
       Miss    Miss     Request
