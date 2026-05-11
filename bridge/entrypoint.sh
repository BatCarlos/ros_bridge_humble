#!/bin/bash
set -e
source /opt/ros/noetic/setup.bash
source /opt/ros/foxy/setup.bash

# Inicia o roscore em background se não estiver rodando
if ! rostopic list > /dev/null 2>&1; then
  roscore &
  sleep 3
fi

# Inicia o bridge dinâmico
ros2 run ros1_bridge dynamic_bridge --bridge-all-topics &

exec "$@"