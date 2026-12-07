# Docker Container Monitoring Using Datadog on AWS EC2

A beginner-friendly DevOps project that deploys an Nginx web server in Docker on an AWS EC2 Ubuntu instance and monitors the host and containers with Datadog (metrics, logs, dashboard and alerts).

## Architecture

<img width="1326" height="768" alt="image" src="https://github.com/user-attachments/assets/0716a447-3be0-4fdb-bb55-cf0ebf25af8b" />

## Tools Used

| Tool | Purpose |
|------|---------|
| AWS EC2 | Hosts the application |
| Ubuntu | Operating system |
| Docker | Runs the containers |
| Nginx | Web server |
| Datadog Agent | Collects metrics and logs |
| Datadog Dashboard | Visualizes metrics and logs |
| Datadog Monitor | Sends alerts |

## What Is Monitored

- Host CPU usage
- Host memory usage
- Docker container status, CPU and memory
- Nginx application logs

## Project Structure

```
datadog-docker-monitoring/
|-- README.md
|-- .gitignore
|-- scripts/
|   |-- run-nginx.sh
|   |-- run-datadog-agent.sh
|-- screenshots/
```

## Setup Steps

### 1. Launch EC2
- Ubuntu 22.04/24.04, t3.small, at least 20 GB disk
- Security group: port 22 (SSH) and port 80 (HTTP)

### 2. Install Docker
```bash
sudo apt update
sudo apt install docker.io -y
sudo systemctl enable --now docker
```

### 3. Deploy Nginx
```bash
./scripts/run-nginx.sh
```
Open `http://<EC2_PUBLIC_IP>` to see the Nginx welcome page.

### 4. Run the Datadog Agent
Create an **API key** in Datadog (Organization Settings -> API Keys), then:
```bash
export DD_API_KEY=your_api_key_here
./scripts/run-datadog-agent.sh
```
Verify:
```bash
docker ps
docker exec -it dd-agent agent status
```

### 5. Generate traffic and logs
```bash
for i in $(seq 1 100); do curl -s http://localhost > /dev/null; done
curl http://localhost/does-not-exist
```
In Datadog, open **Logs -> Explorer** and search `container_name:nginx-app`.

### 6. Build the dashboard
Dashboard name: **Docker Monitoring**

| Widget | Metric |
|--------|--------|
| Host CPU Usage | `system.cpu.user` |
| Host Memory Used | `system.mem.used` |
| Running Containers | `docker.containers.running` |
| Container CPU | `docker.cpu.usage` by `container_name` |
| Container Memory | `docker.mem.rss` by `container_name` |

### 7. Create the alert
- Monitor type: Metric (Threshold Alert)
- Query: `avg(last_5m):avg:system.cpu.user{*} > 80`
- Message:
  ```
  High CPU on {{host.name}}
  @your-email@example.com
  ```

### 8. Test the alert
```bash
sudo apt install stress -y
stress --cpu 2 --timeout 400
```
The monitor changes to **Alert** and sends an email.

## Screenshots

### Dashboard
<img width="833" height="429" alt="data8" src="https://github.com/user-attachments/assets/c36fe009-17b6-4018-9fdc-5e0b3f58189e" />


### Monitor in Alert state
<img width="840" height="257" alt="data7" src="https://github.com/user-attachments/assets/6957c904-da35-4d19-b399-16a1d82a19a8" />


### Alert email
<img width="837" height="407" alt="data5" src="https://github.com/user-attachments/assets/dddeb57e-774f-4637-a540-a3c5388a0c81" />


### Nginx logs in Log Explorer
<img width="853" height="429" alt="data3" src="https://github.com/user-attachments/assets/5a13baf1-3da5-4125-be3e-5d1566569cc8" />
<img width="576" height="422" alt="data4" src="https://github.com/user-attachments/assets/38f5b98f-a219-48a9-9173-5556000bd8bf" />



## Issues Faced and Fixes

| Issue | Fix |
|-------|-----|
| `No space left on device` during Docker install | Resized the EBS volume and grew the partition |
| Container name conflict (`dd-agent` already in use) | Removed the old container with `docker rm -f dd-agent` |
| Confused API key with Application key | The agent only needs an API key |
| Agent was collecting its own logs | Excluded with `DD_CONTAINER_EXCLUDE_LOGS="name:dd-agent"` |
| Alert showed "No recipients" | Used the `@email` mention format in the monitor message |

## Cleanup

```bash
docker rm -f dd-agent nginx-app
```
Then terminate the EC2 instance, delete the monitor, and revoke the API key to avoid charges.

## Security Notes

- API keys are passed with the `DD_API_KEY` environment variable and are never stored in this repo.
- `.gitignore` excludes `.env`, `*.pem` and `*.key` files.

## What I Learned

- Running and monitoring containers with Docker on EC2
- Collecting host, container and log data with the Datadog Agent
- Building dashboards and threshold-based alerts
- Troubleshooting disk, container and alert configuration problems

## Author

Ashwini ([@Ashwini2424](https://github.com/Ashwini2424))
