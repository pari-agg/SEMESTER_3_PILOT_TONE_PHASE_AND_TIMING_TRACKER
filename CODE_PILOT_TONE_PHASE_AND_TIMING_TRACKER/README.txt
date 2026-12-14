FPGA source appendix pack
=========================

IMPORTANT:
These are reconstructed reference sources based on the interfaces,
parameters, exact error_corrector code, board wrapper, and test sequences
available in the conversation. They are not guaranteed to be byte-for-byte
copies of the original Vivado project files.

Before using this pack:
1. Compare each file with the final Vivado project.
2. Run all original testbenches again.
3. Verify the phase_error_tracker's lock-count convention against your
   original simulation waveforms.
4. Verify the XDC pin assignments against the official PYNQ-Z2 master XDC.
5. Re-run synthesis, implementation, timing analysis, and hardware tests.

The board wrapper uses the final synchronization-demo pattern:
pilot indices 0, 16, 32, 48, 65, 81, 97, 113.
