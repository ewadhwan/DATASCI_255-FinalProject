#!/bin/bash
# get the short hash of the latest git commit
IMAGE_PREFIX=ewadhwan

# FQDN = Fully-Qualified Domain Name
IMAGE_NAME=project
ECR_DOMAIN=650251712107.dkr.ecr.us-west-2.amazonaws.com
IMAGE_FQDN="${ECR_DOMAIN}/${IMAGE_PREFIX}/${IMAGE_NAME}"
export TAG=$(git rev-parse --short HEAD)

aws ecr get-login-password --region us-west-2 --profile ucberkeley-student | docker login --username AWS --password-stdin 650251712107.dkr.ecr.us-west-2.amazonaws.com

docker tag project:latest ${IMAGE_FQDN}:${TAG}
docker push ${IMAGE_FQDN}:${TAG}
# The export is important so that is available to a subcommand such as the one called by yq

yq -yi '.images[1].newTag = env.TAG' .k8s/overlays/prod/kustomization.yaml

