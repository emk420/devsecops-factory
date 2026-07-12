#!/bin/bash
# DevSecOps Factory Deployment Script

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN} DevSecOps Factory Deployment Script${NC}"
echo "=========================================="

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED} AWS CLI not found. Please install it first.${NC}"
    exit 1
fi

# Check Terraform
if ! command -v terraform &> /dev/null; then
    echo -e "${RED} Terraform not found. Please install it first.${NC}"
    exit 1
fi

# Check Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED} Docker not found. Please install it first.${NC}"
    exit 1
fi

# Get GitHub token
echo -e "${YELLOW} Enter your GitHub Personal Access Token:${NC}"
read -s GITHUB_TOKEN
echo ""

# Get GitHub username
echo -e "${YELLOW} Enter your GitHub username:${NC}"
read GITHUB_USER

# Deploy infrastructure with Terraform
echo -e "${GREEN}Deploying infrastructure with Terraform...${NC}"
cd ~/devsecops-factory/terraform
terraform init
terraform plan
terraform apply -auto-approve

# Get VPC ID and Subnet IDs
VPC_ID=$(terraform output -raw vpc_id)
PUBLIC_SUBNET_IDS=$(terraform output -json public_subnet_ids | jq -r 'join(",")')
PRIVATE_SUBNET_IDS=$(terraform output -json private_subnet_ids | jq -r 'join(",")')

echo -e "${GREEN} Infrastructure deployed!${NC}"
echo "VPC ID: $VPC_ID"
echo "Public Subnets: $PUBLIC_SUBNET_IDS"
echo "Private Subnets: $PRIVATE_SUBNET_IDS"

# Deploy the pipeline
echo -e "${GREEN} Deploying CI/CD pipeline...${NC}"
cd ~/devsecops-factory/pipeline

aws cloudformation deploy \
  --template-file pipeline.yml \
  --stack-name devsecops-pipeline \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    GitHubOwner=$GITHUB_USER \
    GitHubRepo=devsecops-factory \
    GitHubBranch=main \
    GitHubToken=$GITHUB_TOKEN

# Get pipeline URL
PIPELINE_URL=$(aws cloudformation describe-stacks \
  --stack-name devsecops-pipeline \
  --query 'Stacks[0].Outputs[?OutputKey==`PipelineUrl`].OutputValue' \
  --output text)

echo -e "${GREEN} Pipeline deployed!${NC}"
echo -e " Pipeline URL: $PIPELINE_URL"

echo -e "${GREEN} DevSecOps Factory deployment complete!${NC}"
