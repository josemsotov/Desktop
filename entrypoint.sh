#!/bin/bash

# Iniciar el servicio SSH como root
sudo service ssh start

# Configurar el entorno ROS 2
source /opt/ros/humble/setup.bash

# Si existe un workspace, también lo configuramos
if [ -f ~/robot_ws/install/setup.bash ]; then
    source ~/robot_ws/install/setup.bash
fi

# Imprimir información del sistema
echo "=== ROS 2 Humble Docker Container COMPLETO ==="
echo "Usuario: $(whoami)"
echo "ROS_DISTRO: $ROS_DISTRO"
echo "ROS_VERSION: $ROS_VERSION"
echo "ROS_DOMAIN_ID: $ROS_DOMAIN_ID"
echo "RMW_IMPLEMENTATION: $RMW_IMPLEMENTATION"
echo "Workspace: ~/robot_ws"
echo ""
echo "Paquetes instalados:"
echo "- ROS 2 Humble Desktop Full"
echo "- Gazebo con plugins ROS"
echo "- RViz2 completo"
echo "- Navigation2"
echo "- SLAM Toolbox"
echo "- MoveIt Motion Planning"
echo "- ROS 2 Control"
echo "- rqt y herramientas de desarrollo"
echo "================================================="
echo "Servidor SSH iniciado. Conéctate con: ssh josemsotov_robot@localhost -p 2222"
echo "================================================="

# Si no se pasa ningún comando, mantener el contenedor ejecutándose
if [ "$#" -eq 0 ]; then
    # Mantener el contenedor corriendo indefinidamente
    while true; do sleep 30; done
else
    # Ejecutar el comando pasado como argumento
    exec "$@"
fi
