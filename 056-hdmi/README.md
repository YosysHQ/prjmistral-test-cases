Color bars on HDMI, based on https://github.com/goran-mahovlic/GateMate_demos/tree/main/colorBarDVI

Only for DE10-Nano. Board has ADV7513 HDMI transmitter, so FPGA is sending parallel 640x480 video, and configures the
chip over I2C. Configuration code is from MiSTer project, see `lib/mister`.
