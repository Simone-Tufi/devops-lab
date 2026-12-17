#!/bin/bash
# Installa un servizio che ogni 30s verifica DNS e uscita internet
# e scrive il risultato sulla console seriale (leggibile con get-console-output).

cat > /usr/local/bin/lab-probe.sh <<'EOF'
#!/bin/bash
while true; do
  ts=$(date -u +%H:%M:%S)
  if getent hosts checkip.amazonaws.com >/dev/null; then dns=OK; else dns=FAIL; fi
  if curl -s -o /dev/null -m 5 https://checkip.amazonaws.com; then net=OK; else net=FAIL; fi
  echo "LAB_PROBE ${ts} dns=${dns} internet=${net}" > /dev/console
  sleep 30
done
EOF
chmod +x /usr/local/bin/lab-probe.sh

cat > /etc/systemd/system/lab-probe.service <<'EOF'
[Unit]
Description=DevOps Lab connectivity probe
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=/usr/local/bin/lab-probe.sh
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now lab-probe.service
