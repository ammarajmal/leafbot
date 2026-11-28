# LeafBot session shell. Usage: source /mnt/space/adev/projects/active/leafbot/env.sh
export LEAFBOT_ROOT=/mnt/space/adev/projects/active/leafbot
export LEAFBOT_DATA=/mnt/space/adev/datasets/leafbot
export LEAFBOT_MODELS=/mnt/space/adev/models/leafbot
# Hardware IDs (from the home rig, 16 Nov)
export LEAFBOT_FOLLOWER_PORT=/dev/serial/by-id/usb-1a86_USB_Single_Serial_5B8E114465-if00
export LEAFBOT_LEADER_PORT=/dev/serial/by-id/usb-1a86_USB_Single_Serial_5B8E114443-if00
export LEAFBOT_L515_SERIAL=f1150157
source "$LEAFBOT_ROOT/.venv/bin/activate"
# ROS 2 only when asked: `source env.sh ros`
if [ "$1" = "ros" ]; then source /opt/ros/lyrical/setup.bash; export ROS_DOMAIN_ID=43; export ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST; fi
alias lbcheck='uv run ruff check . && uv run ruff format --check . && uv run pytest -q'
echo "leafbot env | python $(python -c 'import sys;print(sys.version.split()[0])') | arm $( [ -e "$LEAFBOT_FOLLOWER_PORT" ] && echo connected || echo NOT connected ) | L515 $(python -c 'import pyrealsense2 as rs;print(len(rs.context().query_devices()))' 2>/dev/null || echo ?) device(s)"
