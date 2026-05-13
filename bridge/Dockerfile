FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

# Dependências base
RUN apt-get update && apt-get install -y \
    curl gnupg2 lsb-release python3-pip \
    && rm -rf /var/lib/apt/lists/*

# --- ROS 1 Noetic ---
RUN sh -c 'echo "deb http://packages.ros.org/ros/ubuntu $(lsb_release -sc) main" \
    > /etc/apt/sources.list.d/ros-latest.list' \
    && curl -s https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    | apt-key add - \
    && apt-get update \
    && apt-get install -y \
        ros-noetic-desktop \
        python3-rosdep \
        python3-rosinstall \
    && rm -rf /var/lib/apt/lists/*

# --- ROS 1 rosserial-python
RUN apt-get update \
    && apt-get install ros-noetic-rosserial-python

# --- ROS 2 Foxy ---
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    -o /usr/share/keyrings/ros-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) \
    signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] \
    http://packages.ros.org/ros2/ubuntu $(lsb_release -cs) main" \
    > /etc/apt/sources.list.d/ros2.list \
    && apt-get update \
    && apt-get install -y ros-foxy-desktop \
    && rm -rf /var/lib/apt/lists/*

# --- ros1_bridge + CycloneDDS (for Foxy<->Humble DDS compatibility) ---
RUN apt-get update \
    && apt-get install -y \
        ros-foxy-ros1-bridge \
        ros-foxy-rmw-cyclonedds-cpp \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
