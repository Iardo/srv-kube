# Zigbee2MQTT

Zigbee bridge, talks to a USB dongle and publishes devices over MQTT.

## Dongle

Find its stable path on the host, never use `/dev/ttyUSB0`, it changes on reboot:
```
ls /dev/serial/by-id/
```
Set it in this host's `.env-secrets.local` as `ZIGBEE2MQTT_DEVICE`,
e.g. `/dev/serial/by-id/usb-Itead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_V2-if00-port0`.

## Frontend login

The frontend asks for `ZIGBEE2MQTT_FRONTEND_AUTH_TOKEN`, generated in this host's `.env-secrets.local`.

## Notes

- `task/data-backup.sh` saves the whole data folder, `configuration.yaml` there holds the Zigbee network key,
  losing it means re-pairing every device.
