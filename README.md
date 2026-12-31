# Home lab

A small lab where I practice DevOps: servers built from code, and an app that tests and deploys itself.

## What it runs on

- HP EliteDesk 800 G5 Mini running Proxmox
- UniFi network with a separate lab VLAN
- Synology NAS for backups

## 1. Network and backups

- Put the lab on its own VLAN and firewall zone. It can't start connections to my home network, except to send backups to the NAS.
- Set up nightly Proxmox backups to the NAS.
- Tested a restore, because a backup only counts if it can be restored.

## 2. Servers as code

- Terraform creates the app server on Proxmox, using a limited account instead of root.
- Ansible installs and configures Docker.
- I deleted the server and rebuilt it from this repo. 

## 3. Automatic deployment

- Every push to the app runs tests, builds a Docker image and deploys it with GitHub Actions.
- A runner inside the lab does the deploy, so no ports are open to the internet.
- Prometheus and Grafana monitor the app and the server.

## Catching a bad change

I broke the home page on purpose to check the pipeline.

- **What happened:** the test failed, so the build and deploy were skipped (commit b5c4243).
- **Impact:** none, the previous version kept running.
- **Fix:** rolled back with git revert (commit 90fb235).

## Problems I solved

| Problem | Cause | Fix |
| --- | --- | --- |
| Terraform failed with a certificate error | The Proxmox node name is case sensitive and mine didn't match | Found the real name in the server logs |
| Two machines had the same IP address | I reused an address that was already assigned | Changed it in code and rebuilt the server |
| The first image upload was denied | The registry refused the first push of a new image | Read the job log and re-ran the job |
| Monitoring setup couldn't find its password | A missing quote in my secrets file | Rebuilt the file and checked it before use |

## Kubernetes

The app runs on a three-node k3s cluster. Terraform creates the VMs, Ansible
installs k3s, and GitHub Actions deploys each push that passes its tests.

- The pipeline uses an account limited to one namespace.
- Every downloaded program is checked against its published hash.
- Updates replace one copy at a time, so visitors don't notice.

### What I tested

| Test | Result |
| --- | --- |
| Drained a worker | failed requests |
| Powered off a worker | All copies running again |
| Deployed a version that doesn't exist | The old version kept running |
| Pushed a failing test | The pipeline stopped before deploying |

### Known limits

There is one control server and one physical host, so losing either one takes
the app down. Next I would add a second host.
