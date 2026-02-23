/* RISC-V C Test Program - Bare Metal
 * No standard library, demonstrates C compilation for processor
 */

// Simple test functions
int add(int a, int b) {
    return a + b;
}

int multiply_by_shift(int x) {
    // Should use Zba SH2ADD: result = 0 + (x << 2) = x * 4
    return x << 2;
}

// Main test function
int main(void) {
    // Test 1: Basic arithmetic
    int x = 10;
    int y = 20;
    int sum = add(x, y);        // sum = 30
    
    // Test 2: Array operations (loads/stores)
    int values[4];
    values[0] = 5;
    values[1] = 10;
    values[2] = 15;
    values[3] = 20;
    
    // Test 3: Array sum (demonstrates loops)
    int total = 0;
    for (int i = 0; i < 4; i++) {
        total += values[i];     // total = 50
    }
    
    // Test 4: Function call with shift operation
    int shifted = multiply_by_shift(8);  // shifted = 32
    
    // Test 5: Conditional execution
    int result;
    if (sum > 25) {
        result = 1;             // Should execute (sum=30 > 25)
    } else {
        result = 0;
    }
    
    // Write results to known data memory address for testbench verification
    // Data memory starts at 0x2000 (see riscv.ld)
    volatile int *results = (volatile int *)0x2000;
    results[0] = sum;       // Expected: 30  (0x1E)
    results[1] = total;     // Expected: 50  (0x32)
    results[2] = shifted;   // Expected: 32  (0x20)
    results[3] = result;    // Expected: 1   (0x01)

    return 0;
}

/* Expected behavior (verified via data_memory[0..15]):
 * - results[0] = 30   (sum = 10 + 20)
 * - results[1] = 50   (total = 5+10+15+20)
 * - results[2] = 32   (shifted = 8 << 2)
 * - results[3] = 1    (result = 30 > 25)
 */
