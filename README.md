# ROS1 - ROS2 Bridge com Docker

Projeto para comunicação entre ROS1 (Noetic) e ROS2 (Humble) usando `ros1_bridge` em containers Docker separados.

---

## Arquitetura

```
ros_bridge_test/
├── docker-compose.yml
├── bridge/
│   ├── Dockerfile       # ROS1 Noetic + ROS2 Foxy + ros1_bridge + CycloneDDS
│   └── entrypoint.sh
└── ros2_node/
    ├── Dockerfile       # ROS2 Humble + CycloneDDS
    └── entrypoint.sh
```

> **Por que o bridge usa Foxy e não Humble?**
> O `ros1_bridge` exige ROS1 e ROS2 no mesmo SO. Noetic é oficial apenas no Ubuntu 20.04 e Humble no Ubuntu 22.04, então não coexistem limpo em uma imagem. A solução é manter o bridge em Ubuntu 20.04 (Noetic + Foxy) e o nó ROS2 em Ubuntu 22.04 (Humble). Usando CycloneDDS como RMW em ambos os lados, Foxy e Humble se comunicam via RTPS sem problemas para os tipos padrão de mensagens.

---

## Pré-requisitos

- Docker
- Docker Compose

---

## Como executar

### 1. Build e subida dos containers

```bash
cd ~/ros_bridge_test
docker compose up --build -d
```

---

### Terminal 1 — Roscore (dentro do container `ros_bridge`)

```bash
docker exec -it ros_bridge bash
source /opt/ros/noetic/setup.bash
roscore
```

---

### Terminal 2 — Talker ROS1 (dentro do container `ros_bridge`)

> O talker deve ser iniciado **antes** do dynamic_bridge para que o tópico `/chatter` seja detectado automaticamente.

```bash
docker exec -it ros_bridge bash
source /opt/ros/noetic/setup.bash
rosrun rospy_tutorials talker
```

---

### Terminal 3 — Dynamic Bridge (dentro do container `ros_bridge`)

```bash
docker exec -it ros_bridge bash
source /opt/ros/noetic/setup.bash && source /opt/ros/foxy/setup.bash
ros2 run ros1_bridge dynamic_bridge --bridge-all-topics
```

Você deve ver:

```
created 1to2 bridge for topic '/chatter' with ROS 1 type 'std_msgs/String' and ROS 2 type 'std_msgs/msg/String'
```

---

### Terminal 4 — Listener ROS2 Humble (dentro do container `ros2_node`)

```bash
docker exec -it ros2_node bash
source /opt/ros/humble/setup.bash
ros2 topic list           # /chatter deve aparecer
ros2 run demo_nodes_py listener
```

---

## Ordem correta de inicialização

```
1. docker compose up -d
2. Terminal 1 -> roscore
3. Terminal 2 -> talker ROS1
4. Terminal 3 -> dynamic_bridge
5. Terminal 4 -> listener ROS2 Humble
```
