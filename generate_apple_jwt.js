#!/usr/bin/env node

/**
 * Generate Apple Sign-In JWT for Supabase
 * 
 * Usage:
 * node generate_apple_jwt.js YOUR_TEAM_ID
 * 
 * Example:
 * node generate_apple_jwt.js ABCD123456
 */

const crypto = require('crypto');

// Your credentials
const KEY_ID = 'UJD92T64RK';
const PRIVATE_KEY = `-----BEGIN PRIVATE KEY-----
MIGTAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBHkwdwIBAQQgcm4lZYGB0VwWbHpB
CSCh49gPyk/Uf37MafQ/5xJLEyGgCgYIKoZIzj0DAQehRANCAARE2OwrqUClWjP1
O0OhmsnsiC2p/fhp2uCayQt7l8S40p68IsLgkmdkexrofI6zipYfOuN0TF0zFPSF
HFZT5MHu
-----END PRIVATE KEY-----`;
const CLIENT_ID = 'paukuntong.RizzGPT1';

// Get Team ID from command line argument
const TEAM_ID = process.argv[2];

if (!TEAM_ID) {
    console.error('❌ Error: Team ID is required!');
    console.error('');
    console.error('Usage:');
    console.error('  node generate_apple_jwt.js YOUR_TEAM_ID');
    console.error('');
    console.error('Find your Team ID at:');
    console.error('  https://developer.apple.com/account');
    console.error('  (Top right corner, 10 characters like ABCD123456)');
    console.error('');
    process.exit(1);
}

// Create JWT
const now = Math.floor(Date.now() / 1000);
const expiresAt = now + (86400 * 180); // 180 days (max allowed)

const header = {
    alg: 'ES256',
    kid: KEY_ID
};

const payload = {
    iss: TEAM_ID,
    iat: now,
    exp: expiresAt,
    aud: 'https://appleid.apple.com',
    sub: CLIENT_ID
};

// Base64URL encode
function base64url(data) {
    return Buffer.from(data)
        .toString('base64')
        .replace(/\+/g, '-')
        .replace(/\//g, '_')
        .replace(/=/g, '');
}

// Encode header and payload
const encodedHeader = base64url(JSON.stringify(header));
const encodedPayload = base64url(JSON.stringify(payload));
const signingInput = `${encodedHeader}.${encodedPayload}`;

// Sign with ES256
const sign = crypto.createSign('SHA256');
sign.update(signingInput);
sign.end();

const signature = sign.sign(PRIVATE_KEY);
const encodedSignature = base64url(signature);

// Generate JWT
const jwt = `${signingInput}.${encodedSignature}`;

console.log('');
console.log('✅ Apple Sign-In JWT Generated Successfully!');
console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
console.log('');
console.log('📋 Copy this ENTIRE JWT and paste into Supabase "Secret Key" field:');
console.log('');
console.log(jwt);
console.log('');
console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
console.log('');
console.log('⏱️  Token expires: ' + new Date(expiresAt * 1000).toISOString());
console.log('');
console.log('📝 Supabase Configuration:');
console.log('   Client ID: paukuntong.RizzGPT1');
console.log('   Secret Key: [JWT above]');
console.log('   Redirect URI: paukuntong.rizzgpt://auth/callback');
console.log('');
console.log('✅ After pasting into Supabase, click Save and test!');
console.log('');

