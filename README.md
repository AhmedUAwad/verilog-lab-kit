# Verilog lab kit

Six short Verilog labs, from a full adder to a sequence detector. Each one has a self-checking testbench, so students see `PASS` or the exact input that broke their design.

[![tests](https://github.com/AhmedUAwad/verilog-lab-kit/actions/workflows/tests.yml/badge.svg)](https://github.com/AhmedUAwad/verilog-lab-kit/actions/workflows/tests.yml)

<img src="docs/counter.svg" alt="Waveform of a decade counter: q counts 0 to 9 and tick goes high at 9" width="100%">

## Run it

Install [Icarus Verilog](https://steveicarus.github.io/iverilog/) and Python 3, then:

```console
$ python run.py
ok   full_adder      PASS 8 checks
ok   ripple_adder    PASS 512 checks
ok   alu             PASS 2032 checks
ok   counter         PASS 60 checks
ok   shift_register  PASS 300 checks
ok   seq_detector    PASS 500 checks, 34 matches
```

On Windows, `run.py` also looks in `C:\iverilog\bin`.

## The labs

| Lab | Design | Main idea | How it is checked |
| --- | --- | --- | --- |
| 1 | [`full_adder`](rtl/full_adder.v) | Combinational logic with `assign` | Every input |
| 2 | [`ripple_adder`](rtl/ripple_adder.v) | Building from modules with `generate` | Every input |
| 3 | [`alu`](rtl/alu.v) | `case` without inferring a latch | Corner cases, then 2,000 random inputs |
| 4 | [`counter`](rtl/counter.v) | Clock, enable, synchronous reset | Against a model, cycle by cycle |
| 5 | [`shift_register`](rtl/shift_register.v) | Priority between load and shift | Against a model, 300 cycles |
| 6 | [`seq_detector`](rtl/seq_detector.v) | A Mealy state machine for `1011` | Against a four-bit memory |

## Use it in a section

1. Pick a lab and delete the body of its module in `rtl/`. Keep the ports.
2. Students write the design and run `python run.py counter`.
3. The testbench prints the first inputs that fail, so they can trace the bug themselves.

## Draw a waveform

`wave.py` turns a VCD file into an SVG you can put in a report. It needs no extra packages.

```console
$ python wave.py build/seq_detector.vcd clk din state found --end 180 -o seq_detector.svg
```

<img src="docs/seq_detector.svg" alt="Waveform of the 1011 detector: found goes high each time the pattern completes" width="100%">

`found` depends on the input as well as the state, so it changes as soon as `din` does. That is what makes it a Mealy machine.

## License

[MIT](LICENSE)
