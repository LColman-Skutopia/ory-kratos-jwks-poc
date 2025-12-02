import { generateKeyPair, exportJWK } from 'jose';
import { writeFileSync } from 'node:fs';

async function generateJWKS(outputPath: string): Promise<void> {
  // Generate ES256 key pair (P-256 curve)
  const { publicKey, privateKey } = await generateKeyPair('ES256', {
    extractable: true,
  });

  // Export both keys to JWK format
  const publicJWK = await exportJWK(publicKey);
  const privateJWK = await exportJWK(privateKey);

  // Add required JWKS fields
  const kid = crypto.randomUUID();
  const jwk = {
    ...privateJWK,
    use: 'sig',
    alg: 'ES256',
    kid,
  };

  // Create JWKS structure
  const jwks = {
    keys: [jwk],
  };

  // Write to file
  writeFileSync(outputPath, JSON.stringify(jwks, null, 2));
  console.log(`JWKS written to ${outputPath}`);
  console.log(`Key ID: ${kid}`);
}

// Usage
const outputPath = process.argv[2] || './jwks.json';
generateJWKS(outputPath).catch(console.error);
