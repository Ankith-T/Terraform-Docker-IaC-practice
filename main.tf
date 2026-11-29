terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "app_net" {
  name = "validation-net"
}

resource "docker_image" "alpine" {
  name         = "alpine:3.20"
  keep_locally = true
}

resource "docker_image" "web" {
  name = "validation-web:latest"
  build {
    context = "${path.module}/web"
  }
  triggers = {
    dir_sha1 = sha1(join("", [for f in fileset("${path.module}/web", "*") : filesha1("${path.module}/web/${f}")]))
  }
  keep_locally = true
}

resource "docker_volume" "logs" {
  name = "web-logs"
}

resource "docker_container" "web" {
  name  = "web"
  image = docker_image.web.image_id

  networks_advanced {
    name = docker_network.app_net.name
  }

  mounts {
    type   = "volume"
    source = docker_volume.logs.name
    target = "/var/log/nginx"
  }
}

resource "docker_container" "test_client" {
  name    = "test-client"
  image   = docker_image.alpine.image_id
  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.app_net.name
  }

  depends_on = [docker_container.web]
}
