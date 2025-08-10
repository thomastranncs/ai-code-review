# Redaction Rules Guide

This document explains the redaction logic and rules used by the AI Code Review solution to protect sensitive information in code and diffs.

## Overview
- Redaction is applied based on the selected security profile (Standard, Strict, Airgap).
- Rules are defined in `config/security-profiles.yaml` and can be customized per deployment.

## Example Rules
- Remove secrets, API keys, passwords
- Mask personally identifiable information (PII)
- Redact proprietary business logic

## Customization
- Edit `config/security-profiles.yaml` to adjust rules for each profile (Standard, Strict, Airgap).
- Test redaction by running the pipeline and reviewing output diffs.

For compliance, see `docs/compliance.md`.
