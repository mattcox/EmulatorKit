# ``EmulatorKit``

Building blocks for 8-bit emulators.

## Overview

EmulatorKit holds the pieces most 8-bit computers share: memory banked into
the CPU's address space, a keyboard read as a matrix, clocks divided exactly
into audio samples and host frames, and the pictures and sound a machine
hands its host.

It has no dependency on Foundation and builds in Embedded Swift, so
emulators built on it run on microcontrollers as well as desktops.

## Topics

### Memory

- ``PagedMemory``

### Input

- ``KeyMatrix``

### Time

- ``RateConverter``
- ``HostFrameBudget``

### Machines

- ``Resettable``
- ``Bus``
- ``ClockedMachine``
- ``MachineStepResult``
- ``SnapshotCodableMachine``

### Output

- ``FrameBuffer``
- ``AudioBuffer``
- ``IndexedFrame``

### Utilities

- ``BitSet``
- ``Disassembled``
