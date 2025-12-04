/*
 * MSP432 Project 2: RGB LED Color Cycling
 * 
 * Hardware:
 * - RGB LED: Red (P2.0), Green (P2.1), Blue (P2.2)
 * - Button S1 on P1.1 (press to cycle through colors)
 * 
 * Description:
 * Press S1 to cycle through colors: RED → GREEN → BLUE → OFF → repeat
 * Each color blinks at different speeds to show which is active.
 */

#include "msp.h"

// Color definitions
#define COLOR_OFF   0
#define COLOR_RED   1
#define COLOR_GREEN 2
#define COLOR_BLUE  3

// Simple delay function (approximate milliseconds)
void delay_ms(uint32_t ms) {
    uint32_t i;
    for (i = 0; i < ms * 3000; i++) {
        // Do nothing, just waste time
    }
}

// Function to set RGB LED color
void set_color(uint8_t color) {
    // Turn off all colors first
    P2->OUT &= ~(BIT0 | BIT1 | BIT2);
    
    // Set the requested color
    switch(color) {
        case COLOR_RED:
            P2->OUT |= BIT0;    // Red ON
            break;
        case COLOR_GREEN:
            P2->OUT |= BIT1;    // Green ON
            break;
        case COLOR_BLUE:
            P2->OUT |= BIT2;    // Blue ON
            break;
        case COLOR_OFF:
        default:
            // All OFF (already done above)
            break;
    }
}

int main(void) {
    // Stop watchdog timer
    WDT_A->CTL = WDT_A_CTL_PW | WDT_A_CTL_HOLD;
    
    // Configure P2.0, P2.1, P2.2 as outputs (RGB LED)
    P2->DIR |= (BIT0 | BIT1 | BIT2);    // Set as outputs
    P2->OUT &= ~(BIT0 | BIT1 | BIT2);   // Initialize all OFF
    
    // Configure P1.1 as input (Button S1)
    P1->DIR &= ~BIT1;       // Set P1.1 as input
    P1->REN |= BIT1;        // Enable pull resistor
    P1->OUT |= BIT1;        // Set as pull-up resistor
    
    uint8_t current_color = COLOR_RED;  // Start with RED
    uint8_t last_button = 1;            // Button state
    uint8_t led_state = 0;              // For blinking
    uint16_t blink_counter = 0;         // Counter for blink timing
    
    while(1) {
        // Read current button state
        uint8_t button = (P1->IN & BIT1) >> 1;
        
        // Detect button press (transition from high to low)
        if (last_button == 1 && button == 0) {
            delay_ms(20);  // Debounce delay
            
            // Cycle to next color
            current_color++;
            if (current_color > COLOR_BLUE) {
                current_color = COLOR_OFF;
            }
            
            // Reset blink state
            led_state = 0;
            blink_counter = 0;
            
            // Wait for button release
            while ((P1->IN & BIT1) == 0) {
                delay_ms(10);
            }
            delay_ms(50);  // Extra debounce after release
        }
        
        last_button = button;
        
        // Blink the current color at different speeds
        blink_counter++;
        
        if (current_color == COLOR_OFF) {
            // All LEDs off, no blinking
            set_color(COLOR_OFF);
            delay_ms(10);
            
        } else {
            // Different blink speeds for each color
            uint16_t blink_speed;
            switch(current_color) {
                case COLOR_RED:
                    blink_speed = 100;  // Fast blink (100ms)
                    break;
                case COLOR_GREEN:
                    blink_speed = 250;  // Medium blink (250ms)
                    break;
                case COLOR_BLUE:
                    blink_speed = 500;  // Slow blink (500ms)
                    break;
                default:
                    blink_speed = 200;
                    break;
            }
            
            // Toggle LED at the specified speed
            if (blink_counter >= blink_speed / 10) {
                led_state = !led_state;
                blink_counter = 0;
                
                if (led_state) {
                    set_color(current_color);
                } else {
                    set_color(COLOR_OFF);
                }
            }
            
            delay_ms(10);  // Small delay for loop timing
        }
    }
}
