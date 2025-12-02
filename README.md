# Ory Kratos JWKS Proof of Concept (POC)

A proof of concept demonstrating Ory Kratos session token JWT signing using a hosted JWKS (JSON Web Key Set) with custom claims mapping for Hasura integration.

## Overview

This POC showcases:

- **JWKS generation** using the jose library with ES256 (ECDSA using P-256 curve) keys
- **Custom claims mapping** via Jsonnet for Hasura GraphQL Engine integration
- **Dockerized Ory Kratos** with file-based configuration

## Features

- ✅ ES256 key pair generation and JWKS export
- ✅ Session tokens signed with custom private keys
- ✅ Custom JWT claims including Hasura-specific claims (`x-hasura-*`)
- ✅ Email/password authentication flow
- ✅ Session whoami endpoint with JWT tokenizer

## Prerequisites

- Docker and Docker Compose
- Node.js and npm (for key generation)
- jq (for testing scripts)

## Quick Start

### Generate JWKS

```bash
npm install
npx tsx generateKeyset.ts
```

This creates `jwks.json` containing an ES256 key pair.

### Start Ory Kratos

```bash
docker-compose up -d
```

Kratos will be available on:
- Public API: `http://localhost:4433`
- Admin API: `http://localhost:4434`

The JWKS (including private key) will be available on:
- `http://localhot:4075/.well-known/jwks.json`

## Configuration

### JWKS (`jwks.json`)

Contains the ES256 private key used to sign JWTs. Generated via `generateKeyset.ts`.

### Session Claims (`session-claims.jsonnet`)

Maps session data to JWT claims, including:
- Standard claims: `sub`, `iss`, `exp`, `iat`, `jti`, `sid`, `nbf`
- Hasura claims: `x-hasura-user-id`, `x-hasura-allowed-roles`, `x-hasura-default-role`

## Security Notes

⚠️ **This is a POC - not production-ready!**

- Uses in-memory database (`DSN=memory`)
- Insecure cookie/cipher secrets
- Debug logging enabled
- No TLS/HTTPS
- Recovery and verification flows disabled
