# cloud-infra-terraform

# Terraform Stack Orchestrator (Bash Automation)

## Overview
This repository contains a **menu-driven Bash automation script** designed to manage **Terraform-based AWS infrastructure** across multiple independent stacks.  
It simplifies **apply, destroy, backend setup, and configuration propagation**, making it suitable for **production-grade DevOps and platform engineering workflows**.

The script standardizes Terraform execution while maintaining stack isolation, safety, and consistency.

---

## Features

- 🚀 Apply a **single Terraform stack** or **all stacks**
- 🧱 Automated **S3 remote backend creation**
- 🔁 Propagation of shared `provider.tf` and `data.tf` files
- 🔐 Dynamic injection of **S3 backend configuration** from `terraform.tfvars`
- 💣 Safe destruction of **single or all stacks** (reverse order)
- 🎛️ Interactive, menu-driven execution
- 📐 Automatic Terraform formatting (`terraform fmt`)
- ❌ Built-in error handling to stop execution on failures

---

## Managed Terraform Stacks

The script manages the following stacks:

- `main-stack`
- `alb-controller`
- `karpenter`
- `kp-provisioner`
- `external-dns`
- `jenkins`
- `monitoring-stack`
- `s3-backend`

Each stack is isolated but shares centralized configuration.

---

## Repository Structure

```text
.
├── common/
│   ├── terraform.tfvars
│   ├── provider.tf
│   └── data.tf
├── main-stack/
├── alb-controller/
├── karpenter/
├── kp-provisioner/
├── external-dns/
├── jenkins/
├── monitoring-stack/
├── s3-backend/
└── terraform.sh
