#!/bin/bash
# Usage: export DD_API_KEY=your_key && ./scripts/run-datadog-agent.sh
docker run -d \
--name dd-agent \
--cgroupns host \
--pid host \
-e DD_API_KEY=$DD_API_KEY \
-e DD_SITE="us5.datadoghq.com" \
-e DD_LOGS_ENABLED=true \
-e DD_LOGS_CONFIG_CONTAINER_COLLECT_ALL=true \
-e DD_ENV=prod \
-v /var/run/docker.sock:/var/run/docker.sock:ro \
-v /var/lib/docker/containers:/var/lib/docker/containers:ro \
-v /proc/:/host/proc/:ro \
-v /sys/fs/cgroup/:/host/sys/fs/cgroup:ro \
-v /opt/datadog-agent/run:/opt/datadog-agent/run:rw \
registry.datadoghq.com/agent:7
