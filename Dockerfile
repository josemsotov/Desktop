# Dockerfile para ROS 2 Humble en Raspberry Pi 5 (ARM64) con Network Host
# Basado en Ubuntu 22.04

FROM ubuntu:22.04

# Evitar interacciones durante la instalación
ENV DEBIAN_FRONTEND=noninteractive

# Configurar la localización
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y locales && \
    locale-gen en_US en_US.UTF-8 && \
    update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 && \
    rm -rf /var/lib/apt/lists/*
ENV LANG=en_US.UTF-8

# Instalar dependencias básicas
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update --fix-missing && apt-get install -y \
    curl \
    gnupg2 \
    lsb-release \
    sudo \
    software-properties-common \
    wget \
    build-essential \
    git \
    python3-pip \
    net-tools \
    iputils-ping \
    iproute2 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Configurar el universo de Ubuntu
RUN add-apt-repository universe

# Añadir el repositorio oficial de ROS 2
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | tee /etc/apt/sources.list.d/ros2.list > /dev/null

# Instalar herramientas de desarrollo de ROS 2
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y \
    python3-flake8-docstrings \
    python3-pip \
    python3-pytest-cov \
    ros-dev-tools \
    python3-rosdep \
    python3-colcon-common-extensions \
    python3-vcstool \
    && rm -rf /var/lib/apt/lists/*

# Instalar ROS 2 Humble Desktop Full
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y \
    ros-humble-desktop-full \
    && rm -rf /var/lib/apt/lists/*

# Instalar paquetes ROS básicos
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y \
    ros-humble-rviz2 \
    ros-humble-rviz-common \
    ros-humble-rviz-default-plugins \
    ros-humble-robot-state-publisher \
    ros-humble-joint-state-publisher \
    ros-humble-joint-state-publisher-gui \
    ros-humble-xacro \
    ros-humble-urdf \
    ros-humble-tf2-tools \
    && rm -rf /var/lib/apt/lists/*

# Instalar herramientas RQT
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y \
    ros-humble-rqt \
    ros-humble-rqt-common-plugins \
    && rm -rf /var/lib/apt/lists/*

# Instalar Navigation2 y SLAM
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y \
    ros-humble-navigation2 \
    ros-humble-nav2-bringup \
    ros-humble-slam-toolbox \
    && rm -rf /var/lib/apt/lists/*

# Instalar ROS 2 Control
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && apt-get install -y \
    ros-humble-control-msgs \
    ros-humble-controller-manager \
    ros-humble-hardware-interface \
    ros-humble-ros2-control \
    ros-humble-ros2-controllers \
    && rm -rf /var/lib/apt/lists/*

# Instalar Servidor SSH
RUN apt-get update && apt-get install -y openssh-server && \
    rm -rf /var/lib/apt/lists/*
RUN mkdir -p /var/run/sshd
RUN echo "AllowUsers josemsotov_robot" >> /etc/ssh/sshd_config
RUN echo "PasswordAuthentication no" >> /etc/ssh/sshd_config
RUN echo "PubkeyAuthentication yes" >> /etc/ssh/sshd_config
RUN ssh-keygen -A

# Intentar instalar Gazebo (puede fallar, pero no detener la construcción)
RUN apt-get clean && rm -rf /var/lib/apt/lists/* && \
    apt-get update && \
    (apt-get install -y \
    gazebo \
    libgazebo-dev \
    || echo "Gazebo installation failed, continuing...") && \
    rm -rf /var/lib/apt/lists/*

# Crear usuario josemsotov_robot con sudo
RUN useradd -m -s /bin/bash josemsotov_robot && \
    usermod -aG sudo josemsotov_robot && \
    echo "josemsotov_robot ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Cambiar al usuario josemsotov_robot
USER josemsotov_robot
WORKDIR /home/josemsotov_robot

# Configurar la clave SSH para el login
RUN mkdir -p /home/josemsotov_robot/.ssh
COPY --chown=josemsotov_robot:josemsotov_robot authorized_keys /home/josemsotov_robot/.ssh/authorized_keys
RUN chmod 700 /home/josemsotov_robot/.ssh && \
    chmod 600 /home/josemsotov_robot/.ssh/authorized_keys

# Inicializar rosdep
RUN sudo rosdep init && rosdep update

# Configurar el entorno ROS 2 en bashrc
RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc && \
    echo "export ROS_DOMAIN_ID=0" >> ~/.bashrc && \
    echo "export RMW_IMPLEMENTATION=rmw_fastrtps_cpp" >> ~/.bashrc

# Crear directorio de workspace
RUN mkdir -p ~/robot_ws/src

# Script de entrada
COPY --chown=josemsotov_robot:josemsotov_robot entrypoint.sh /home/josemsotov_robot/entrypoint.sh
RUN chmod +x /home/josemsotov_robot/entrypoint.sh

# Comando por defecto
ENTRYPOINT ["/home/josemsotov_robot/entrypoint.sh"]
EXPOSE 22
CMD ["bash"]

