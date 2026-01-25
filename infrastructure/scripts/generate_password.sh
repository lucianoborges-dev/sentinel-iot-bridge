#!/bin/bash

docker run --rm -it \
  -v $(pwd)/mosquitto:/mosquitto eclipse-mosquitto \
  mosquitto_passwd -c /mosquitto/config/passwordfile sentinel
