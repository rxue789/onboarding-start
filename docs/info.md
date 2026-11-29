## How it works

This project implements an SPI-controlled PWM peripheral operating
at a system clock frequency of 10 MHz.

The SPI peripheral receives 16-bit transactions and configures
five 8-bit registers that control 16 output pins. Each output
can be disabled, set high, or driven by a 3 kHz PWM signal
with a configurable duty cycle.

### Register Map

| Address | Register | Description |
|---------|----------|-------------|
| 0x00 | en_reg_out_7_0 | Enable outputs 0-7 |
| 0x01 | en_reg_out_15_8 | Enable outputs 8-15 |
| 0x02 | en_reg_pwm_7_0 | Enable PWM for outputs 0-7 |
| 0x03 | en_reg_pwm_15_8 | Enable PWM for outputs 8-15 |
| 0x04 | pwm_duty_cycle | Configure PWM duty cycle |

## How to test

Use Cocotb to verify SPI register writes, output enable,
PWM enable, PWM frequency, and duty cycle accuracy.

## External hardware

An external SPI controller is required to configure the
peripheral during hardware operation.
