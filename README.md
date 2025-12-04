# MSP432 Ports and Registers Complete Guide
<pre style="background:#222; color:#0f0; padding:12px; border-radius:6px;">
<span style="color:#4af; font-weight:bold;">Publisher:</span> 
Date 04/12/2025
Md Harrington
Bexleyheath Kent
London UK DA68NP

<span style="color:#4af; font-weight:bold;">Address</span>
1st Bed
17-19 Heathfeld Road
Bexleyheath 
Kent DA6 8NP

<span style="color:#f88;">Please see links for direct contact at end of this page .</span>


</pre>
<div align="center">
  <img src="Images/PCBOverview.png" alt="Component and Layout">
</div>

## Installation and set up  of environment 
## Overview

This comprehensive bash script automates the entire installation process of Texas Instruments Code Composer Studio (CCS) on Debian 12 Linux systems. It handles system preparation, dependency installation, CCS installation, and XDS110 debugger configuration.

Ive also provide seperate  scripts to over come issues such as

- broken packages 
- fixing apt duplicate entries 
- installing the XDS110 is a USB-based JTAG/SWD debug interface
- Installation of the CSS Studio version 20 although please note that the new version does not cover this development board .  However also note that in the full installation script you are offered with that choice  to begin with 
  


---

## Table of Contents for installation 

Main link to this is as follows  below 

[CCS Script Documentation](ccs_script_docs.md)

### Please note the following

So that you can read between pages then you can follow these links below or   you can simply goto that page  wich includes menu items for each part of the setup 

1. [Script Architecture](ccs_script_docs.md#script-architecture)
2. [Auto-Elevation to Root](ccs_script_docs.md#auto-elevation-to-root)
3. [Version Selection System](ccs_script_docs.md#version-selection-system)
4. [Step-by-Step Breakdown](ccs_script_docs.md#step-by-step-breakdown)
5. [Key Technical Decisions](ccs_script_docs.md#key-technical-decisions)
6. [Error Handling](ccs_script_docs.md#error-handling)
7. [Troubleshooting](ccs_script_docs.md#troubleshooting)



## Table of Contents ,  *"The how what and why of this subject"*

1.  [Introduction](#Introduction)
2.  [Terms Explained](#Terms_explained)
3.  [Differencial SAR ADC](#What-is-a-Differential-SAR-ADC)
4.  [The AE256 Accelerator](#What-is-a-AES-256-Accelerator)
5.  [The term Arm Vortex](#arm-cortex-m4f-and-what-this-implies)
6.  [Table Comparisons](#arm-cortex-m-family-comparison)
7.  [Understanding GPIO Ports](#understanding-gpio-ports)
8.  [Port Registers Explained](#port-registers-explained)
9.  [Watchdog Timer](#watchdog-timer)
10. [Bit Manipulation](#bit-manipulation)
11. [Complete Examples](#complete-examples)

# Intoduction 
---

<div align="center">
  <img src="Images/PCBOverview.png" alt="Component and Layout">
</div>

---
# General over view


The MSP432P401R LaunchPad enables you to develop high performance applications that benefit from low power operation. It features the MSP432P401R – which includes a 48MHz ARM Cortex M4F, 95uA/MHz active power and 850nA RTC operation, 14-bit 1MSPS differential SAR ADC and AES256 accelerator.

This Launchpad includes an on-board emulator with EnergyTrace+ Technology, which means you can program and debug your projects without the need for additional tools, while also measuring total system energy consumption.

All pins of the MSP-EXP432P401R device are fanned out for easy access. These pins make it easy to plug in 20-pin and 40-pin BoosterPacks that add additional functionality like wireless, capacitive touch and more.

---
<div align="center">
  <img src="Images/Pin_Out.png" alt="Pin Out">
</div>

# Terms-explained 

---
## What is a Differential SAR ADC
---

### Analog and Security Features in Microcontrollers

### ADC = Analog-to-Digital Converter
It converts real-world voltages (analogue) into numbers (digital) the microcontroller can use.

### SAR = Successive Approximation Register
This is a type of ADC that works by quickly narrowing down the voltage using a binary search technique. It is:
* very accurate
* low power
* commonly used in microcontrollers

### Differential ADC
Instead of measuring one voltage referenced to ground, a differential ADC measures the difference between two input pins:

```
ADC_value = (V+ – V-)
```

### Why differential is useful
* rejects noise that appears equally on both lines (common-mode noise)
* lets you measure small signals riding on a noisy background
* works well with sensors that have differential outputs

### Example
If you have:
* `V+ = 1.8V`
* `V– = 1.2V`

The ADC measures 0.6V difference, even if both wires have noise added.

**So, differential SAR ADC = an accurate, low-power ADC that measures voltage differences and uses successive approximation.**

---

## 2. What is a AES-256 Accelerator

### AES-256
* **AES** = Advanced Encryption Standard
* **256** = 256-bit key length

It's a very strong symmetric encryption method that protects data.

### Accelerator
A hardware accelerator means the microcontroller has a dedicated crypto engine built into the silicon.

### What it does
Instead of letting the CPU do encryption in software (slow), the hardware block:
* encrypts / decrypts data very fast
* uses much less power
* securely manages keys
* offloads the CPU

### Example
If you need to:
* encrypt Wi-Fi packets
* secure data storage
* run TLS/HTTPS
* protect firmware updates

…the AES-256 accelerator does the heavy lifting.

### Why it's important
Microcontrollers with a crypto accelerator can:
* run secure communication without lag
* perform secure boot
* protect IoT devices from attackers
* use less battery

---

## Summary Table

| Feature | What it is | Why it's used |
|---------|-----------|---------------|
| **Differential SAR ADC** | Measures difference between two voltages using a binary-search ADC technique | High accuracy, noise rejection, sensor interfaces |
| **AES-256 Accelerator** | Dedicated hardware engine for AES encryption | Fast & secure crypto, lower CPU load, necessary for IoT security |



---

## ARM Cortex-M4F and what this implies

**ARM Cortex-M4F** is a type of CPU core used inside many microcontrollers (e.g., MSP432, STM32F4, Teensy 3.x, etc.).

Let's break it down:

## 🔹 Cortex-M
* "Cortex-M" is ARM's family designed for microcontrollers
* Low power, real-time, deterministic, used in embedded systems

## 🔹 Cortex-M4
Cortex-M4 is a mid-range performance core.

### It includes:
* a 32-bit ARM processor
* DSP instructions (Digital Signal Processing enhancements)
* single-cycle MAC (Multiply-Accumulate)
* optimized for control systems, audio processing, motor control, IoT, etc.

**Typical clock speeds:** 48 MHz to 180+ MHz depending on chip

### Good for:
* digital filters (IIR/FIR)
* motor control (FOC, PID)
* FFT / audio processing

## 🔹 The "F" in M4F

**The F = Floating Point Unit (FPU)**  
A hardware block for fast floating-point math.

### It supports:
* single-precision 32-bit floats (IEEE 754)

### Why this matters:
* **Without FPU** → floating-point math is slow and done in software
* **With FPU** → FAST floating-point calculations

### This is extremely useful for:
* sensor fusion
* robotics
* control loops
* DSP
* machine learning on microcontrollers

---

## Summary Table

| Term | Meaning | Benefit |
|------|---------|---------|
| **ARM** | Company & instruction set architecture | Standard 32-bit MCU CPUs |
| **Cortex-M** | MCU-focused ARM core family | Low power, real-time |
| **M4** | Model with DSP extensions | Fast math, digital filters, motor control |
| **F** | Floating-point unit | Hardware float support = big speed boost |

---

##  Example — MSP432P401R

This uses an ARM Cortex-M4F @ 48 MHz:
* Very low power (TI optimized)
* FPU and DSP instructions included
* Good for precise timing + math-heavy tasks

# ARM Cortex-M Family Comparison


## CPU Core Comparison (Simple Overview)

## Knowing your hardware 


| ARM Core | Performance | FPU | DSP Instructions | Typical Clock | Use Case |
|----------|-------------|-----|------------------|---------------|----------|
| **Cortex-M0+** | ★☆☆☆☆ (basic) | ❌ | ❌ | 20–80 MHz | Small, low-power, cheap MCUs (simple sensors, GPIO control) |
| **Cortex-M3** | ★★☆☆☆ | ❌ | Some basic | 40–120 MHz | General-purpose MCUs (RTOS, mid-range apps) |
| **Cortex-M4** | ★★★★☆ | ❌ | ✔️ Full DSP | 48–180 MHz | DSP tasks, motor control, audio without floating point |
| **Cortex-M4F** | ★★★★☆ | ✔️ Single-precision FPU | ✔️ Full DSP | 48–180 MHz | Sensor fusion, robotics, control loops, audio with floating point |
| **Cortex-M7** | ★★★★★ | ✔️ FPU (single & sometimes double) | ✔️ Full DSP | 200–600+ MHz | High-end microcontrollers, SDR, ML, advanced DSP |

---

##  More Detailed Comparison Table

| Feature | M0+ | M3 | M4 | M4F | M7 |
|---------|-----|----|----|-----|-----|
| **Instruction Set** | ARMv6-M | ARMv7-M | ARMv7-M | ARMv7-M | ARMv7E-M |
| **Pipeline** | 2-stage | 3-stage | 3-stage | 3-stage | 6-stage (superscalar) |
| **FPU** | No | No | No | Yes (single-precision) | Yes (single or double) |
| **DSP Instructions** | No | Partial | Yes | Yes | Yes |
| **Max Frequency** | ~80 MHz | ~120 MHz | ~180 MHz | ~180 MHz | 600+ MHz |
| **Branch Prediction** | No | Yes | Yes | Yes | Yes (advanced) |
| **Typical Flash Size** | 16–256 KB | 32–512 KB | 64 KB–1 MB | 64 KB–1 MB | 512 KB–2+ MB |
| **Price Tier** | $0.30–$1 | $1–$2 | $2–$4 | $2–$4 | $5–$10+ |
| **Power Consumption** | Lowest | Low | Medium | Medium | Higher |
| **Typical Use** | Tiny devices | General MCU | DSP / control | DSP + FPU | High performance computing |

---

##  What each core is best for

### Cortex-M0+
* Lowest power
* Cheapest
* Basic control
* LED blinking, sensors, simple IoT

### Cortex-M3
* Good for RTOS (FreeRTOS)
* Mid-performance tasks

### Cortex-M4
* DSP without floats
* Motor control, filters, FFT

### Cortex-M4F (what MSP432 uses)
* DSP + fast floating-point
* Precision control loops
* Robotics, advanced sensors

### Cortex-M7
* Very fast (almost like a small CPU)
* Audio, SDR radios, machine learning
* High-end STM32H7, Teensy 4.x



---

## Understanding GPIO Ports

### What is a GPIO Port?

**GPIO** = General Purpose Input/Output

Think of ports as groups of physical pins on the microcontroller that you can control through software.

### MSP432P401R Port Structure

```
Port 1 (P1): 8 pins → P1.0, P1.1, P1.2, P1.3, P1.4, P1.5, P1.6, P1.7
Port 2 (P2): 8 pins → P2.0, P2.1, P2.2, P2.3, P2.4, P2.5, P2.6, P2.7
Port 3 (P3): 8 pins → P3.0 through P3.7
...
Port 10 (P10): 6 pins → P10.0 through P10.5
```

### Physical Meaning

Each pin can:
- **Output HIGH (3.3V)** - Send power out
- **Output LOW (0V)** - Connect to ground
- **Input** - Read voltage level from external source

### On Your MSP432 LaunchPad

```
P1.0 → Red LED (LED1)
P1.1 → Button S1
P1.4 → Button S2

P2.0 → RGB LED Red
P2.1 → RGB LED Green  
P2.2 → RGB LED Blue
```

---

## Port Registers Explained

Each port has several **registers** (special memory locations) that control its behavior.

### Register Overview

| Register | Full Name | Purpose | Size |
|----------|-----------|---------|------|
| `DIR` | Direction Register | Sets pin as input (0) or output (1) | 16-bit |
| `OUT` | Output Register | Sets output pin HIGH (1) or LOW (0) | 16-bit |
| `IN` | Input Register | Reads current pin state | 16-bit |
| `REN` | Resistor Enable | Enables pull-up/pull-down resistor | 16-bit |
| `SEL0` | Select Register 0 | Selects pin function (with SEL1) | 16-bit |
| `SEL1` | Select Register 1 | Selects pin function (with SEL0) | 16-bit |
| `IES` | Interrupt Edge Select | High-to-low (1) or low-to-high (0) | 16-bit |
| `IE` | Interrupt Enable | Enables interrupt for pin | 16-bit |
| `IFG` | Interrupt Flag | Shows if interrupt occurred | 16-bit |

### Memory-Mapped I/O

Registers are accessed through **pointers**:

```c
P1->DIR   // Points to Port 1 Direction Register
P2->OUT   // Points to Port 2 Output Register
```

**What does `P1->DIR` mean?**
- `P1` is a pointer to Port 1's register structure
- `->` accesses a member of that structure
- `DIR` is the Direction Register member

**Memory Address (example):**
```
P1->DIR is at address 0x40004C04
P1->OUT is at address 0x40004C02
P1->IN  is at address 0x40004C00
```

---

## The DIR Register (Direction)

### Purpose
Controls whether each pin is an INPUT or OUTPUT.

### Bit Values
- **0** = Input (read from external world)
- **1** = Output (control from software)

### Example: Configure P1.0 as Output

```c
P1->DIR |= BIT0;
```

**What happens:**

```
Before: DIR = 0b00000000  (all inputs)
BIT0    =     0b00000001  (bit 0 = 1)
After:  DIR = 0b00000001  (bit 0 is now output)
```

**Visual:**
```
Pin:    P1.7  P1.6  P1.5  P1.4  P1.3  P1.2  P1.1  P1.0
DIR:      0     0     0     0     0     0     0     1
Mode:    IN    IN    IN    IN    IN    IN    IN   OUT
```

### Example: Configure Multiple Pins

```c
// Set P1.0, P1.1, P1.2 as outputs
P1->DIR |= (BIT0 | BIT1 | BIT2);

// Result in binary:
// DIR = 0b00000111
```

### Example: Configure P1.1 as Input

```c
P1->DIR &= ~BIT1;
```

**What happens:**

```
Before: DIR = 0b11111111  (all outputs)
~BIT1   =     0b11111101  (bit 1 = 0, all others = 1)
After:  DIR = 0b11111101  (bit 1 is now input)
```

---

## The OUT Register (Output)

### Purpose
Controls the output level when pin is configured as OUTPUT.

### Bit Values
- **0** = LOW (0V, ground, off)
- **1** = HIGH (3.3V, power, on)

### Example: Turn LED ON

```c
P1->OUT |= BIT0;  // Set bit 0 to 1 (HIGH)
```

**What happens:**

```
Before: OUT = 0b00000000  (all LOW)
BIT0    =     0b00000001  
After:  OUT = 0b00000001  (P1.0 is HIGH, LED ON)
```

**Electrical:**
```
P1.0 pin → 3.3V → LED → Resistor → Ground
Result: LED lights up!
```

### Example: Turn LED OFF

```c
P1->OUT &= ~BIT0;  // Clear bit 0 to 0 (LOW)
```

**What happens:**

```
Before: OUT = 0b00000001  (P1.0 HIGH)
~BIT0   =     0b11111110  (bit 0 = 0)
After:  OUT = 0b00000000  (P1.0 LOW, LED OFF)
```

### Example: Toggle LED

```c
P1->OUT ^= BIT0;  // Flip bit 0
```

**What happens:**

```
If OUT was 0b00000000 → becomes 0b00000001 (LED ON)
If OUT was 0b00000001 → becomes 0b00000000 (LED OFF)
```

**XOR Truth Table:**
```
Current | XOR 1 | Result
   0    |   1   |   1     (OFF → ON)
   1    |   1   |   0     (ON → OFF)
```

---

## The IN Register (Input)

### Purpose
Reads the current voltage level on input pins.

### Bit Values (Read Only)
- **0** = LOW voltage detected (~0V)
- **1** = HIGH voltage detected (~3.3V)

### Example: Read Button State

```c
uint8_t button_state = (P1->IN & BIT1) >> 1;
```

**Step by step:**

1. **`P1->IN`** - Read entire port (8 bits)
   ```
   P1->IN = 0b11111110  (button pressed on P1.1)
   ```

2. **`& BIT1`** - Mask to isolate bit 1
   ```
   0b11111110  (P1->IN)
   0b00000010  (BIT1)
   ----------  (AND operation)
   0b00000010  (result)
   ```

3. **`>> 1`** - Shift right by 1 position
   ```
   0b00000010 >> 1 = 0b00000001 = 1
   ```

**Result:** `button_state = 1` (not pressed, pull-up makes it HIGH)

### Button with Pull-up Resistor

```
When NOT pressed:
Pin → Pull-up resistor → 3.3V
IN register reads: 1 (HIGH)

When PRESSED:
Pin → Button → Ground
IN register reads: 0 (LOW)
```

**Code to detect press:**
```c
if ((P1->IN & BIT1) == 0) {
    // Button is pressed!
}
```

---

## The REN Register (Resistor Enable)

### Purpose
Enables internal pull-up or pull-down resistors.

### Why Do We Need This?

**Problem: Floating Input**
```
Without resistor:
Pin (not connected to anything) → ??? (undefined state)
Could read 0 or 1 randomly (electrical noise)
```

**Solution: Pull-up/Pull-down Resistor**
```
With pull-up:
Pin → Resistor → 3.3V
Default state: HIGH (1)

With pull-down:
Pin → Resistor → Ground
Default state: LOW (0)
```

### Configuring Pull-up for Button

```c
P1->DIR &= ~BIT1;   // 1. Set as input
P1->REN |= BIT1;    // 2. Enable resistor
P1->OUT |= BIT1;    // 3. Make it pull-UP (if OUT=0, it's pull-down)
```

**Result:**
```
        3.3V
         |
    [Resistor] ← Internal pull-up (when REN=1, OUT=1)
         |
        P1.1 ← Button ← Ground
         |
    [Button Open]  → P1.1 reads 1 (HIGH)
    [Button Closed] → P1.1 reads 0 (LOW, connected to ground)
```

### Pull-up vs Pull-down

| Configuration | OUT Bit | Default State | Button Pressed Reads |
|---------------|---------|---------------|----------------------|
| Pull-up | 1 | HIGH (1) | LOW (0) |
| Pull-down | 0 | LOW (0) | HIGH (1) |

**Most buttons use pull-up** because:
- Button connects pin to ground when pressed
- Safer (prevents accidental short circuits)
- Industry standard

---

## The SEL0 and SEL1 Registers (Function Select)

### Purpose
Select between GPIO mode and special peripheral functions.

### Pin Function Selection

Each pin can have up to 4 functions:

| SEL1 | SEL0 | Function |
|------|------|----------|
| 0 | 0 | GPIO (general input/output) |
| 0 | 1 | Primary peripheral (e.g., UART, SPI) |
| 1 | 0 | Secondary peripheral |
| 1 | 1 | Tertiary peripheral |

### Example Pin Functions

**P1.2 can be:**
- GPIO (SEL1=0, SEL0=0) → General purpose I/O
- UCA0RXD (SEL1=0, SEL0=1) → UART receive
- Other functions...

**P1.3 can be:**
- GPIO → General purpose I/O
- UCA0TXD → UART transmit

### For Basic LED/Button Use

**Always use GPIO mode:**
```c
P1->SEL0 = 0;  // All pins in GPIO mode
P1->SEL1 = 0;
```

**Or leave them alone** - GPIO is the default after reset.

---

## Watchdog Timer

### What is the Watchdog Timer?

A **safety mechanism** that resets the microcontroller if software hangs or crashes.

### How It Works

```
Start program
  ↓
Watchdog timer starts counting
  ↓
Software must "pet the dog" (reset timer) periodically
  ↓
If timer reaches zero → RESET THE ENTIRE CHIP
```

**Purpose:** Recover from software crashes automatically.

### The Problem for Development

When you're learning and debugging:
- Your code might take a long time in a loop
- You might use breakpoints
- Watchdog sees this as "crash" and resets
- **Very annoying during development!**

### Disabling the Watchdog

```c
WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
```

**Breaking this down:**

#### WDT_A->CTL
- `WDT_A` = Watchdog Timer A (pointer to watchdog registers)
- `->CTL` = Control Register
- Memory address: `0x4000480C`

#### WDT_A_CTL_PW (Password)
- Value: `0x5A00`
- **Required for ANY write to watchdog register**
- Security feature to prevent accidental changes

**Why password?**
```c
// Accidental bug in code:
random_variable = 0x1234;
// If this accidentally wrote to watchdog, bad things happen!

// With password requirement:
// Only intentional writes with correct password work
```

#### WDT_A_CTL_HOLD
- Value: `0x0080`
- Bit 7 = 1
- **Stops the watchdog timer**

#### Combined Operation

```c
WDT_A_CTL_PW  = 0x5A00  (password)
WDT_A_CTL_HOLD = 0x0080  (hold bit)
Combined       = 0x5A80  (password + hold)
```

**Binary view:**
```
0x5A80 = 0101 1010 1000 0000
         ^^^^^^^^^ ^^^^ ^^^^
         Password  Hold Bits
         (required)(stop timer)
```

### What Happens If You Don't Disable It?

```c
int main(void) {
    // Forgot to disable watchdog!
    
    P1->DIR |= BIT0;
    
    while(1) {
        P1->OUT ^= BIT0;
        delay_ms(1000);  // Takes too long!
    }
}
```

**Result:**
```
Program starts
  ↓
Watchdog counting: 10, 9, 8, 7, 6...
  ↓
delay_ms() takes too long
  ↓
Watchdog reaches 0
  ↓
RESET! Program restarts
  ↓
(Infinite reset loop - LED might flicker)
```

### When to Use Watchdog Timer

**Leave it enabled when:**
- Production code (deployed devices)
- Reliability critical applications
- Remote devices that can't be physically reset

**Disable it when:**
- Learning and development
- Debugging with breakpoints
- Using long delays
- Prototyping

### Full Watchdog Register Breakdown

```c
// Watchdog Timer Control Register bits:

Bit 15-8: Password (must be 0x5A for write)
Bit 7:    HOLD (1 = stop timer, 0 = run timer)
Bit 6:    NMI edge select
Bit 5:    NMI enable
Bit 4:    TMSEL (interval timer mode)
Bit 3:    CNTCL (counter clear)
Bit 2-1:  Clock source select
Bit 0:    Interval select LSB
```

**Most common operations:**

```c
// Stop watchdog (what we always do)
WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;

// Reset watchdog counter ("pet the dog")
WDT_A->CTL = (WDT_A->CTL & 0x00FF) | WDT_A_CTL_PW;

// Start watchdog with default settings
WDT_A->CTL = WDT_A_CTL_PW;  // Just password, HOLD bit = 0
```

---

## Bit Manipulation

Understanding bitwise operations is critical for embedded programming.

### BIT Definitions

```c
#define BIT0  0x0001  // 0b0000000000000001
#define BIT1  0x0002  // 0b0000000000000010
#define BIT2  0x0004  // 0b0000000000000100
#define BIT3  0x0008  // 0b0000000000001000
#define BIT4  0x0010  // 0b0000000000010000
#define BIT5  0x0020  // 0b0000000000100000
#define BIT6  0x0040  // 0b0000000001000000
#define BIT7  0x0080  // 0b0000000010000000
```

**Pattern:** Each BIT is 2^n

### OR Operation ( | )

**Purpose:** Set specific bits to 1 without affecting others

**Truth Table:**
```
A | B = Result
0 | 0 = 0
0 | 1 = 1
1 | 0 = 1
1 | 1 = 1
```

**Example:**
```c
P1->DIR |= BIT0;  // Set bit 0 to 1, keep others unchanged
```

**Step by step:**
```
Current DIR: 0b00000000
BIT0:        0b00000001
           |__________ (OR)
Result:      0b00000001  (only bit 0 changed to 1)
```

**Multiple bits:**
```c
P1->DIR |= (BIT0 | BIT1 | BIT2);
```

```
Current: 0b00000000
Mask:    0b00000111  (BIT0 | BIT1 | BIT2)
       |__________
Result:  0b00000111  (bits 0,1,2 are now 1)
```

### AND Operation ( & )

**Purpose:** Check specific bits or clear bits (with NOT)

**Truth Table:**
```
A & B = Result
0 & 0 = 0
0 & 1 = 0
1 & 0 = 0
1 & 1 = 1
```

**Example: Read specific bit**
```c
uint8_t button = P1->IN & BIT1;
```

```
P1->IN:  0b11111110
BIT1:    0b00000010
       &__________
Result:  0b00000010  (isolates bit 1)
```

**Example: Clear bit with AND + NOT**
```c
P1->OUT &= ~BIT0;  // Clear bit 0, keep others unchanged
```

```
Current OUT: 0b11111111
~BIT0:       0b11111110  (NOT flips: 0→1, 1→0)
           &__________
Result:      0b11111110  (only bit 0 changed to 0)
```

### XOR Operation ( ^ )

**Purpose:** Toggle specific bits

**Truth Table:**
```
A ^ B = Result
0 ^ 0 = 0
0 ^ 1 = 1
1 ^ 0 = 1
1 ^ 1 = 0  ← Key: XOR with 1 flips the bit
```

**Example:**
```c
P1->OUT ^= BIT0;  // Toggle bit 0
```

**First call:**
```
Current: 0b00000000
BIT0:    0b00000001
       ^__________
Result:  0b00000001  (0 became 1, LED ON)
```

**Second call:**
```
Current: 0b00000001
BIT0:    0b00000001
       ^__________
Result:  0b00000000  (1 became 0, LED OFF)
```

### NOT Operation ( ~ )

**Purpose:** Invert all bits

**Truth Table:**
```
~A = Result
~0 = 1
~1 = 0
```

**Example:**
```c
~BIT0 = ~0b00000001 = 0b11111110
```

**Used with AND to clear bits:**
```c
register &= ~BIT0;  // Clear bit 0
```

### Shift Operations

**Left Shift ( << ):** Multiply by 2^n
```c
1 << 0 = 1   // 0b00000001
1 << 1 = 2   // 0b00000010
1 << 2 = 4   // 0b00000100
1 << 3 = 8   // 0b00001000
```

**Right Shift ( >> ):** Divide by 2^n
```c
8 >> 1 = 4   // 0b00001000 → 0b00000100
8 >> 2 = 2   // 0b00001000 → 0b00000010
8 >> 3 = 1   // 0b00001000 → 0b00000001
```

**Example: Extract specific bit**
```c
uint8_t bit_value = (P1->IN & BIT3) >> 3;
```

```
P1->IN:       0b00001000  (bit 3 is set)
& BIT3:       0b00001000  (isolate bit 3)
>> 3:         0b00000001  (shift to position 0)
Result: bit_value = 1
```

---

## Complete Examples

### Example 1: Blink LED (Simplest Possible)

```c
#include "msp.h"

int main(void) {
    // 1. Stop watchdog timer
    WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
    //   Password required  ^^^^ Stop timer ^^^^
    
    // 2. Configure P1.0 as output
    P1->DIR |= BIT0;
    //  Set bit 0 to 1 (output mode)
    
    // 3. Main loop
    while(1) {
        // Turn LED ON
        P1->OUT |= BIT0;    // Set bit 0 to 1 (HIGH, 3.3V)
        
        // Delay (approximately)
        volatile uint32_t i;
        for(i = 0; i < 100000; i++);  // Wait
        
        // Turn LED OFF
        P1->OUT &= ~BIT0;   // Clear bit 0 to 0 (LOW, 0V)
        
        // Delay again
        for(i = 0; i < 100000; i++);  // Wait
    }
}
```

**What each line does:**

```c
WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
```
- Write to Watchdog Control Register
- Use password (0x5A00) + HOLD bit (0x80)
- Result: Watchdog timer stopped

```c
P1->DIR |= BIT0;
```
- Read current P1 Direction Register
- OR with 0b00000001
- Write back: Bit 0 = 1 (output), others unchanged

```c
P1->OUT |= BIT0;
```
- Set P1.0 HIGH (3.3V)
- Current flows: P1.0 → LED → Resistor → Ground
- LED lights up

```c
for(i = 0; i < 100000; i++);
```
- Count from 0 to 99,999
- Each iteration takes ~10 CPU cycles
- Total delay ~0.2 seconds (depends on clock speed)
- `volatile` prevents compiler from removing the loop

```c
P1->OUT &= ~BIT0;
```
- Clear P1.0 to LOW (0V)
- LED turns off

### Example 2: Read Button, Control LED

```c
#include "msp.h"

int main(void) {
    // Stop watchdog
    WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
    
    // Configure P1.0 as output (LED)
    P1->DIR |= BIT0;       // Bit 0 = 1 (output)
    P1->OUT &= ~BIT0;      // Start with LED OFF
    
    // Configure P1.1 as input with pull-up (Button)
    P1->DIR &= ~BIT1;      // Bit 1 = 0 (input)
    P1->REN |= BIT1;       // Enable resistor
    P1->OUT |= BIT1;       // Make it pull-up
    
    while(1) {
        // Read button state
        if ((P1->IN & BIT1) == 0) {
            // Button pressed (LOW)
            P1->OUT |= BIT0;   // LED ON
        } else {
            // Button not pressed (HIGH due to pull-up)
            P1->OUT &= ~BIT0;  // LED OFF
        }
    }
}
```

**Button circuit:**
```
       3.3V
         |
    [Pull-up] ← REN=1, OUT=1 enables this
         |
        P1.1
         |
     [Button] ← When open: P1.1 = HIGH (1)
         |       When closed: P1.1 = LOW (0)
       Ground
```

**Logic flow:**
```
1. Read P1->IN register
2. AND with BIT1 to isolate bit 1
3. Compare to 0
   - If == 0: Button pressed → Turn LED ON
   - If != 0: Button not pressed → Turn LED OFF
```

### Example 3: Toggle LED with Button Press Detection

```c
#include "msp.h"

void delay_ms(uint32_t ms) {
    volatile uint32_t i;
    for(i = 0; i < ms * 3000; i++);
}

int main(void) {
    WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
    
    // LED setup
    P1->DIR |= BIT0;
    P1->OUT &= ~BIT0;
    
    // Button setup
    P1->DIR &= ~BIT1;
    P1->REN |= BIT1;
    P1->OUT |= BIT1;
    
    uint8_t last_button_state = 1;  // Not pressed
    
    while(1) {
        // Read current button state
        uint8_t current_button = (P1->IN & BIT1) >> 1;
        
        // Detect falling edge (press event)
        if (last_button_state == 1 && current_button == 0) {
            delay_ms(20);  // Debounce delay
            
            // Toggle LED
            P1->OUT ^= BIT0;
            
            // Wait for release
            while ((P1->IN & BIT1) == 0) {
                delay_ms(10);
            }
        }
        
        last_button_state = current_button;
        delay_ms(10);
    }
}
```

**Edge detection:**
```
State diagram:
  
  Last=1, Current=1 → No press
  Last=1, Current=0 → Press detected! ← Action here
  Last=0, Current=0 → Still pressed
  Last=0, Current=1 → Release
```

**Debouncing:**
```
Mechanical button:
Physical press: ___↓╱╲╱╲_____
                    ↑
               Bouncing (0-20ms)

With 20ms delay:
Read state → Wait 20ms → Read again
Ignores the bouncing!
```

---

## Register Summary Table

| Register | Access | Purpose | Common Values |
|----------|--------|---------|---------------|
| `P1->DIR` | R/W | Set pin direction | 0=in, 1=out |
| `P1->OUT` | R/W | Output level / pull resistor | 0=LOW, 1=HIGH |
| `P1->IN` | R | Read input level | 0=LOW, 1=HIGH |
| `P1->REN` | R/W | Enable pull resistor | 0=disabled, 1=enabled |
| `P1->SEL0` | R/W | Function select bit 0 | 0=GPIO |
| `P1->SEL1` | R/W | Function select bit 1 | 0=GPIO |
| `WDT_A->CTL` | W (with password) | Watchdog control | 0x5A80=hold |

---

## Common Patterns Cheat Sheet

```c
// === OUTPUTS (LEDs) ===

// Set as output
P1->DIR |= BIT0;

// Turn ON
P1->OUT |= BIT0;

// Turn OFF
P1->OUT &= ~BIT0;

// Toggle
P1->OUT ^= BIT0;

// === INPUTS (Buttons) ===

// Set as input
P1->DIR &= ~BIT1;

// Enable pull-up
P1->REN |= BIT1;
P1->OUT |= BIT1;

// Read state
uint8_t state = (P1->IN & BIT1) >> 1;

// Check if pressed (with pull-up)
if ((P1->IN & BIT1) == 0) {
    // Pressed!
}

// === MULTIPLE PINS ===

// Set pins 0, 1, 2 as outputs
P1->DIR |= (BIT0 | BIT1 | BIT2);

// Turn on pins 0 and 2
P1->OUT |= (BIT0 | BIT2);

// === WATCHDOG ===

// Always do this first!
WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
```

---

## Memory Map Reference

### Port Addresses (for reference)

```
Port 1:
  P1->IN  = 0x40004C00
  P1->OUT = 0x40004C02
  P1->DIR = 0x40004C04
  P1->REN = 0x40004C06

Port 2:
  P2->IN  = 0x40004C01
  P2->OUT = 0x40004C03
  P2->DIR = 0x40004C05
  P2->REN = 0x40004C07

Watchdog:
  WDT_A->CTL = 0x4000480C
```

You don't need to memorize these - the `P1->DIR` syntax handles it for you!

---

## Visual Summary

### Complete LED Blink Workflow

```
1. RESET → All pins are inputs by default
          ↓
2. Stop Watchdog Timer
   WDT_A->CTL = 0x5A80
          ↓
3. Configure Pin Direction
   P1->DIR |= BIT0  (make P1.0 output)
          ↓
4. Set Pin HIGH
   P1->OUT |= BIT0  (3.3V on P1.0)
          ↓
       LED LIGHTS UP
          ↓
5. Delay (software loop)
          ↓
6. Set Pin LOW
   P1->OUT &= ~BIT0  (0V on P1.0)
          ↓
       LED TURNS OFF
          ↓
7. Delay again
          ↓
8. Repeat from step 4 (infinite loop)
```

---

## Key Takeaways

1. **Ports are groups of pins** you control with registers
2. **DIR register** sets input/output mode
3. **OUT register** controls output level (HIGH/LOW)
4. **IN register** reads input level
5. **REN register** enables pull-up/pull-down resistors


## Aditional links to this subject inclusive me personal links 

-   [FaceBook](https://www.facebook.com/mark.harrington.14289)
-   [Instagram](https://www.instagram.com/markukh2021/)
-   [Utube Channel](www.youtube.com/@markharrington5826)
-   [Threads](https://www.threads.com/@markukh2021)
-   [X formerly Twitter](https://x.com/MarkHar11467143)
-   [Personal Webpage](https://eliteprojects.x10host.com) 
-   [Texas Instruments](https://www.ti.com/)
