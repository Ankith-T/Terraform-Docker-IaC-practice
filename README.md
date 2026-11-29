# Terraform + Docker CI/CD Pipeline

An automated CI/CD pipeline that uses GitHub Actions to build a custom Nginx Docker image, deploy it with Terraform (Docker provider) alongside an Alpine test client, and automatically verify the deployment with an HTTP test.

Built on the earlier Terraform + Docker assignment (Option 4: Automated Infrastructure Validation).

## Architecture

Terraform provisions:

- A user-defined Docker network: `validation-net`
- `web`: an Nginx container running a custom image built from `web/Dockerfile`, with a named volume (`web-logs`) mounted for Nginx logs
- `test-client`: an Alpine Linux container used to test the web server

`test.sh` sends an HTTP request from `test-client` to `web` by container name (not an IP address), checks the response for the expected content, and exits with a nonzero code if the test fails.

## Repository Structure

| Path | Description |
|---|---|
| `.github/workflows/deploy.yml` | GitHub Actions CI/CD workflow |
| `main.tf` | Terraform configuration (network, images, volume, containers) |
| `web/Dockerfile` | Builds the custom Nginx image |
| `web/index.html` | Page baked into the image |
| `test.sh` | Automated HTTP validation script |
| `.gitignore` | Excludes Terraform state, provider downloads, and plans |

## CI/CD Pipeline

The workflow runs automatically on every push or pull request to `main`, and can also be started manually (`workflow_dispatch`). It runs on a GitHub-hosted `ubuntu-latest` runner, which includes Docker.

1. Check out the repository
2. Set up Terraform
3. Build the Docker image from `web/Dockerfile`
4. `terraform init`, `fmt -check`, `validate`, `plan`
5. `terraform apply -auto-approve` to deploy the network, volume, and containers
6. Verify the deployment with `docker ps` and `docker network inspect validation-net`
7. Run `test.sh` to confirm the web server responds correctly
8. Run `terraform plan` again to confirm no changes

No secrets or credentials are required for the local Docker deployment.

## Prerequisites (to run locally)

- Terraform
- Docker (Docker Desktop with WSL integration if on Windows)

Verify:

    terraform version
    docker version
    docker ps

## Deploy Locally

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

After deployment, a second `terraform plan` should report no changes.

## Destroy

    terraform destroy
