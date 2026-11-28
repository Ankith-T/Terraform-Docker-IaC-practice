# Terraform + Docker: Automated Infrastructure Validation

**Selected option:** Option 4, Automated Infrastructure Validation (Nginx + Alpine test client)

## Purpose

This project uses Terraform with the Docker provider to deploy a small two-container environment and automatically validate it, a common Infrastructure as Code (IaC) testing pattern.

Terraform provisions:

- A user-defined Docker network: `validation-net`
- `web`: an Nginx container serving a custom `index.html` that is bind-mounted from `./html`
- `test-client`: an Alpine Linux container used to test the web server

`test.sh` runs an HTTP request from `test-client` to `web` using the container name (not an IP address). It checks that the response contains the expected content and returns a nonzero exit code if the test fails.

## Files

| File | Description |
|---|---|
| `main.tf` | Terraform configuration (network, images, containers, bind mount) |
| `html/index.html` | Custom page bind-mounted into Nginx |
| `test.sh` | Automated HTTP validation script |
| `.gitignore` | Excludes Terraform state, provider downloads, and plans |

## Prerequisites

- Terraform
- Docker (Docker Desktop with WSL integration if on Windows)

Verify:

    terraform version
    docker version
    docker ps

## Deploy

    terraform init
    terraform fmt
    terraform validate
    terraform plan
    terraform apply

## Test

    docker ps
    docker network inspect validation-net
    docker exec test-client wget -qO- http://web
    ./test.sh; echo "Exit code: $?"

Expected: `test.sh` prints `PASS` and the exit code is `0`.

To confirm the test detects failure:

    docker stop web
    ./test.sh; echo "Exit code: $?"    # prints FAIL, nonzero exit code
    docker start web

After deployment, a second `terraform plan` should report no changes:

    terraform plan

## Destroy

    terraform destroy
