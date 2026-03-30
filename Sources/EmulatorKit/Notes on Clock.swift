//
//  Notes on Clock.swift
//  EmulatorKit
//
//  Created by Matt Cox on 27/09/2024.
//

/*

The "clock" isn't going to use ticks. Instead the Display Sync running at 60Hz
will call a function every 1/60 second. The program will then execute the
required number of instructions that would execute in 1/60 second on the original
hardware. For example if the Z80 ran at 3.5 MHz, it will run 3500000/60=58333
cycles worth of instructions. If these were just NOPs, then it would run 14583
instructions per display update, as the NOP instruction takes 4 cycles.

After N instructions, the interupts can be tested.

After all instructions for that update, the display would draw. But this requires
extra care because of the two interupts to refresh the display.

Not sure how threading will work, as this potentially needs to run async so
external events can interact with the system, but that will slow down the display
sync.

 */
