/*
 * MSP432 Project 1: LED Blink and Button Control
 * 
 * Hardware:
 * - Red LED on P1.0
 * - Button S1 on P1.1 (press to toggle LED on/off)
 * 
 * Description:
 * Red LED blinks with 500ms delay. Press S1 to turn LED on/off.
 */

#include "msp.h"

// Simple delay function (approximate milliseconds)
void delay_ms(uint32_t ms) {
    uint32_t i;
    for (i = 0; i < ms * 3000; i++) {
        // Do nothing, just waste time
    }
}

int main(void) {
    // Stop watchdog timer
    WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
    
    // Configure P1.0 as output (Red LED)
    P1->DIR |= BIT0;        // Set P1.0 as output
    P1->OUT &= ~BIT0;       // Initialize LED to OFF
    
    // Configure P1.1 as input (Button S1)
    P1->DIR &= ~BIT1;       // Set P1.1 as input
    P1->REN |= BIT1;        // Enable pull resistor
    P1->OUT |= BIT1;        // Set as pull-up resistor
    
    uint8_t led_enabled = 1;        // LED blinking enabled by default
    uint8_t last_button = 1;        // Button state (1 = not pressed)
    
    while(1) {
        // Read current button state
        uint8_t current_button = (P1->IN & BIT1) >> 1;
        
        // Detect button press (transition from not pressed to pressed)
        if (last_button == 1 && current_button == 0) {
            delay_ms(20);  // Debounce delay
            
            // Toggle LED enable/disable
            led_enabled = !led_enabled;
            
            // If disabling, turn LED off
            if (!led_enabled) {
                P1->OUT &= ~BIT0;
            }
            
            // Wait for button release
            while ((P1->IN & BIT1) == 0) {
                delay_ms(10);
            }
        }
        
        last_button = current_button;
        
        // Only blink if enabled
        if (led_enabled) {
            P1->OUT ^= BIT0;        // Toggle LED
            delay_ms(500);          // 500ms delay
        } else {
            delay_ms(10);           // Small delay when disabled
        }
    }
}
