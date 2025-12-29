#!/usr/bin/env node

// =====================================================
// JWT Keys Generator for Supabase
// =====================================================
// This script generates ANON_KEY and SERVICE_ROLE_KEY
// Usage: node scripts/generate-jwt-keys.js
// =====================================================

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

// Check if .env exists
const envPath = path.join(__dirname, '..', 'supabase', 'docker', '.env');

if (!fs.existsSync(envPath)) {
  console.error('❌ .env file not found in supabase/docker/');
  console.error('   Run: npm run setup first');
  process.exit(1);
}

// Read .env file
const envContent = fs.readFileSync(envPath, 'utf8');

// Extract JWT_SECRET
const jwtSecretMatch = envContent.match(/JWT_SECRET=(.+)/);

if (!jwtSecretMatch || jwtSecretMatch[1].includes('your-super-secret')) {
  console.error('❌ JWT_SECRET not generated in .env');
  console.error('   Run: npm run setup first');
  process.exit(1);
}

const JWT_SECRET = jwtSecretMatch[1].trim();

console.log('\n🔑 Generating JWT Keys for Supabase...\n');

// Generate tokens
try {
  // Try to use jsonwebtoken if available
  let jwt;
  try {
    jwt = require('jsonwebtoken');
  } catch (e) {
    console.log('📦 Installing jsonwebtoken...');
    require('child_process').execSync('npm install jsonwebtoken', { stdio: 'inherit' });
    jwt = require('jsonwebtoken');
  }

  // ANON_KEY
  const anonKey = jwt.sign({
    iss: 'supabase',
    ref: 'nova-listinha',
    role: 'anon',
    iat: Math.floor(Date.now() / 1000),
    exp: Math.floor(Date.now() / 1000) + (10 * 365 * 24 * 60 * 60) // 10 years
  }, JWT_SECRET);

  // SERVICE_ROLE_KEY
  const serviceKey = jwt.sign({
    iss: 'supabase',
    ref: 'nova-listinha',
    role: 'service_role',
    iat: Math.floor(Date.now() / 1000),
    exp: Math.floor(Date.now() / 1000) + (10 * 365 * 24 * 60 * 60) // 10 years
  }, JWT_SECRET);

  console.log('✅ Keys generated successfully!\n');
  console.log('ANON_KEY:');
  console.log(anonKey);
  console.log('\nSERVICE_ROLE_KEY:');
  console.log(serviceKey);
  console.log('');

  // Ask if user wants to update .env automatically
  console.log('📝 To update .env file automatically:');
  console.log('');
  
  // Update .env file
  let updatedEnv = envContent;
  
  // Replace ANON_KEY
  if (updatedEnv.includes('ANON_KEY=eyJhbGc')) {
    updatedEnv = updatedEnv.replace(/ANON_KEY=.+/, `ANON_KEY=${anonKey}`);
  } else {
    updatedEnv = updatedEnv.replace(/ANON_KEY=.+/, `ANON_KEY=${anonKey}`);
  }
  
  // Replace SERVICE_ROLE_KEY
  if (updatedEnv.includes('SERVICE_ROLE_KEY=eyJhbGc')) {
    updatedEnv = updatedEnv.replace(/SERVICE_ROLE_KEY=.+/, `SERVICE_ROLE_KEY=${serviceKey}`);
  } else {
    updatedEnv = updatedEnv.replace(/SERVICE_ROLE_KEY=.+/, `SERVICE_ROLE_KEY=${serviceKey}`);
  }
  
  // Write back to .env
  fs.writeFileSync(envPath, updatedEnv);
  console.log('✅ .env file updated with generated keys\n');
  
  console.log('🔄 Restart Supabase to apply changes:');
  console.log('   cd supabase/docker');
  console.log('   docker-compose down && docker-compose up -d');
  console.log('   (or: docker compose down && docker compose up -d for v2)\n');

} catch (error) {
  console.error('❌ Error generating keys:', error.message);
  process.exit(1);
}

