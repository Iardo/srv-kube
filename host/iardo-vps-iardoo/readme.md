# iardo-vps-iardoo

## Beszel

The disk of this VPS reports as `QEMU HARDDISK`, so the S.M.A.R.T. tab stays empty.
`smartctl -i /dev/sda` returns `SMART support is: Unavailable - device lacks SMART capability`.

`beszel-agent` also logs `smartctl failed device=/dev/sda err="exit status 4"` on every poll, same cause.
