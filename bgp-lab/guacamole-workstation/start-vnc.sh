#!/bin/bash
set -e

mkdir -p /root/.vnc
mkdir -p /root/Desktop

echo "bgp" | vncpasswd -f > /root/.vnc/passwd
chmod 600 /root/.vnc/passwd

cat > /root/.vnc/xstartup <<'EOF'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export XKL_XMODMAP_DISABLE=1

dbus-launch --exit-with-session startxfce4
EOF

chmod +x /root/.vnc/xstartup

rm -f /tmp/.X1-lock
rm -rf /tmp/.X11-unix/X1

vncserver :1 \
    -geometry 1440x900 \
    -depth 24 \
    -localhost no \
    -SecurityTypes VncAuth \
    -PasswordFile /root/.vnc/passwd

tail -f /root/.vnc/*.log