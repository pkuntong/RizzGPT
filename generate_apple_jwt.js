#!/usr/bin/env node

/**
 * Generate Apple Sign-In JWT for Supabase
 *
 * Do NOT commit real keys. Set environment variables:
 *   APPLE_KEY_ID      - Key ID from Apple Developer (e.g. UJD92T64RK)
 *   APPLE_PRIVATE_KEY - Full PEM string (-----BEGIN PRIVATE KEY----- ... -----END PRIVATE KEY-----)
 *   APPLE_CLIENT_ID   - App bundle ID (e.g. paukuntong.RizzGPT1)
 *
 * Usage:
 *   APPLE_KEY_ID=xxx APPLE_PRIVATE_KEY="-----BEGIN..." APPLE_CLIENT_ID=your.bundle.id node generate_apple_jwt.js YOUR_TEAM_ID
 *
 * Or use a .env file (add to .gitignore) and run with dotenv.
 */

const crypto = require('crypto');

const KEY_ID = process.env.APPLE_KEY_ID;
const PRIVATE_KEY = process.env.APPLE_PRIVATE_KEY;
const CLIENT_ID = process.env.APPLE_CLIENT_ID;
const TEAM_ID = process.argv[2];

function fail(msg) {
    console.error('❌ ' + msg);
    process.exit(1);
}

if (!TEAM_ID) {
    console.error('Usage: node generate_apple_jwt.js YOUR_TEAM_ID');
    console.error('Team ID: 10 characters from https://developer.apple.com/account');
    fail('Team ID is required.');
}

if (!KEY_ID || !PRIVATE_KEY || !CLIENT_ID) {
    console.error('Set environment variables: APPLE_KEY_ID, APPLE_PRIVATE_KEY, APPLE_CLIENT_ID');
    console.error('Never commit real keys to the repository.');
    fail('Missing APPLE_KEY_ID, APPLE_PRIVATE_KEY, or APPLE_CLIENT_ID.');
}

function base64url(data) {
    return Buffer.from(data)
        .toString('base64')
        .replace(/\+/g, '-')
        .replace(/\//g, '_')
        .replace(/=/g, '');
}

const now = Math.floor(Date.now() / 1000);
const expiresAt = now + 86400 * 180;

const header = { alg: 'ES256', kid: KEY_ID };
const payload = {
    iss: TEAM_ID,
    iat: now,
    exp: expiresAt,
    aud: 'https://appleid.apple.com',
    sub: CLIENT_ID
};

const encodedHeader = base64url(JSON.stringify(header));
const encodedPayload = base64url(JSON.stringify(payload));
const signingInput = `${encodedHeader}.${encodedPayload}`;

const sign = crypto.createSign('SHA256');
sign.update(signingInput);
sign.end();

let signature;
try {
    signature = sign.sign(PRIVATE_KEY);
} catch (e) {
    fail('Invalid APPLE_PRIVATE_KEY: ' + e.message);
}

const jwt = `${signingInput}.${base64url(signature)}`;

console.log('');
console.log('JWT (paste into Supabase Apple Sign-In Secret Key):');
console.log(jwt);
console.log('');
console.log('Expires: ' + new Date(expiresAt * 1000).toISOString());
console.log('');
