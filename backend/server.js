const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const app = express();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'vatsalya-local-dev-secret-change-in-prod';
const DATA_DIR = path.join(__dirname, 'data');
const USERS_FILE = path.join(DATA_DIR, 'users.json');

app.use(cors());
app.use(express.json());

function ensureDataFile() {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
  }
  if (!fs.existsSync(USERS_FILE)) {
    fs.writeFileSync(USERS_FILE, JSON.stringify([], null, 2), 'utf8');
  }
}

function readUsers() {
  ensureDataFile();
  try {
    const raw = fs.readFileSync(USERS_FILE, 'utf8');
    return JSON.parse(raw);
  } catch {
    return [];
  }
}

function writeUsers(users) {
  ensureDataFile();
  fs.writeFileSync(USERS_FILE, JSON.stringify(users, null, 2), 'utf8');
}

function sanitizeUser(user) {
  return {
    id: user.id,
    email: user.email,
    userMetadata: user.userMetadata || {},
    createdAt: user.createdAt,
  };
}

function signToken(user) {
  return jwt.sign({ sub: user.id, email: user.email }, JWT_SECRET, {
    expiresIn: '30d',
  });
}

function authenticate(req, res, next) {
  const authHeader = req.headers.authorization || '';
  const token = authHeader.startsWith('Bearer ') ? authHeader.slice(7) : null;
  if (!token) {
    return res.status(401).json({ message: 'Missing authorization token' });
  }
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.userId = payload.sub;
    next();
  } catch {
    return res.status(401).json({ message: 'Invalid or expired token' });
  }
}

app.get('/health', (_req, res) => {
  res.json({ ok: true, service: 'vatsalya-backend' });
});

app.post('/auth/signup', async (req, res) => {
  const { email, password, data } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  const normalizedEmail = String(email).trim().toLowerCase();
  if (String(password).length < 6) {
    return res.status(400).json({ message: 'Password must be at least 6 characters' });
  }

  const users = readUsers();
  if (users.some((u) => u.email === normalizedEmail)) {
    return res.status(409).json({ message: 'An account with this email already exists' });
  }

  const passwordHash = await bcrypt.hash(String(password), 10);
  const newUser = {
    id: crypto.randomUUID(),
    email: normalizedEmail,
    passwordHash,
    userMetadata: data && typeof data === 'object' ? data : {},
    createdAt: new Date().toISOString(),
  };

  users.push(newUser);
  writeUsers(users);

  const token = signToken(newUser);
  return res.status(201).json({
    token,
    user: sanitizeUser(newUser),
  });
});

app.post('/auth/login', async (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  const normalizedEmail = String(email).trim().toLowerCase();
  const users = readUsers();
  const user = users.find((u) => u.email === normalizedEmail);
  if (!user) {
    return res.status(401).json({ message: 'Invalid login credentials' });
  }

  const valid = await bcrypt.compare(String(password), user.passwordHash);
  if (!valid) {
    return res.status(401).json({ message: 'Invalid login credentials' });
  }

  const token = signToken(user);
  return res.json({
    token,
    user: sanitizeUser(user),
  });
});

app.get('/auth/me', authenticate, (req, res) => {
  const users = readUsers();
  const user = users.find((u) => u.id === req.userId);
  if (!user) {
    return res.status(401).json({ message: 'User not found' });
  }
  return res.json({ user: sanitizeUser(user) });
});

app.patch('/auth/user', authenticate, async (req, res) => {
  const { data, password } = req.body || {};
  const users = readUsers();
  const idx = users.findIndex((u) => u.id === req.userId);
  if (idx === -1) {
    return res.status(404).json({ message: 'User not found' });
  }

  if (data && typeof data === 'object') {
    users[idx].userMetadata = {
      ...(users[idx].userMetadata || {}),
      ...data,
    };
  }

  if (password) {
    if (String(password).length < 6) {
      return res.status(400).json({ message: 'Password must be at least 6 characters' });
    }
    users[idx].passwordHash = await bcrypt.hash(String(password), 10);
  }

  writeUsers(users);
  return res.json({ user: sanitizeUser(users[idx]) });
});

app.post('/auth/logout', (_req, res) => {
  res.json({ ok: true });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Vatsalya local backend listening on http://0.0.0.0:${PORT}`);
});
