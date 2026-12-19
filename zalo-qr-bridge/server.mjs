import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Zalo, LoginQRCallbackEventType, ThreadType } from 'zca-js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const PORT = Number(process.env.ZALO_BRIDGE_PORT || 8787);
const HOST = process.env.ZALO_BRIDGE_HOST || '127.0.0.1';
const BACKEND_EVENT_URL = process.env.BACKEND_EVENT_URL || 'http://127.0.0.1:8080/api/public/bots/zalo/personal-event';
const BRIDGE_SECRET = process.env.ZALO_BRIDGE_SECRET || 'ares-local-zalo-bridge';
const SESSION_FILE = path.join(__dirname, '.zalo-session.json');
const THREADS_FILE = path.join(__dirname, '.zalo-threads.json');

const threadTypes = new Map();
try {
  if (fs.existsSync(THREADS_FILE)) {
    const raw = JSON.parse(fs.readFileSync(THREADS_FILE, 'utf8'));
    for (const [k, v] of Object.entries(raw || {})) threadTypes.set(k, v);
  }
} catch {}

function saveThreadType(threadId, type) {
  if (!threadId) return;
  const val = Number(type) === ThreadType.Group ? ThreadType.Group : ThreadType.User;
  if (threadTypes.get(String(threadId)) === val) return;
  threadTypes.set(String(threadId), val);
  try {
    fs.writeFileSync(THREADS_FILE, JSON.stringify(Object.fromEntries(threadTypes)), 'utf8');
  } catch {}
}

let api = null;
let state = 'IDLE'; // IDLE | WAITING_QR | QR_READY | SCANNED | EXPIRED | DECLINED | LOGGED_IN | ERROR
let qrImage = '';
let scannedUser = null;
let account = null;
let lastError = '';
let lastActivity = '';
let activeLoginAbort = null;

function createZaloClient() {
  return new Zalo({ selfListen: false, checkUpdate: false, logging: false });
}

async function attachApi(loggedApi) {
  if (api?.listener) {
    try { api.listener.stop(); } catch {}
  }
  api = loggedApi;
  try {
    const ownId = api.getOwnId?.() || '';
    let profile = null;
    try {
      const info = await api.fetchAccountInfo();
      profile = info?.profile || null;
    } catch {}
    account = {
      uid: profile?.userId || ownId || '',
      name: profile?.displayName || profile?.zaloName || 'Tài khoản Zalo',
      avatar: profile?.avatar || ''
    };
  } catch (e) {
    account = { uid: '', name: 'Tài khoản Zalo', avatar: '' };
  }

  state = 'LOGGED_IN';
  qrImage = '';
  scannedUser = null;
  lastError = '';
  lastActivity = new Date().toISOString();

  api.listener.on('message', async (msg) => {
    try {
      if (!msg || msg.isSelf) return;
      const threadId = String(msg.threadId || '');
      if (!threadId) return;
      const isGroup = msg.type === ThreadType.Group;
      saveThreadType(threadId, msg.type);

      const content = msg.data?.content;
      const text = typeof content === 'string' ? content.trim() : '';
      if (!text) return;

      // In group chats, only respond when explicitly addressed via command or order code
      if (isGroup) {
        const lower = text.toLowerCase();
        const addressed = lower.startsWith('/') || lower.startsWith('!') || /\b(?:TS|AU|POS)\d{8,}\b/i.test(text);
        if (!addressed) return;
      }

      const externalUserId = String(msg.data?.uidFrom || threadId);
      const senderName = String(msg.data?.dName || externalUserId);
      lastActivity = new Date().toISOString();

      const resp = await fetch(BACKEND_EVENT_URL, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-Bridge-Secret': BRIDGE_SECRET
        },
        body: JSON.stringify({
          chatId: threadId,
          externalUserId,
          senderName,
          text,
          isGroup
        })
      });
      if (!resp.ok) {
        lastError = `Backend HTTP ${resp.status}`;
        return;
      }
      const data = await resp.json();
      if (data?.handled && data?.reply) {
        await sendZaloText(threadId, data.reply, msg.type, data.imageUrl || null);
      }
    } catch (err) {
      lastError = err?.message || String(err);
    }
  });

  api.listener.on('error', (err) => {
    lastError = err?.message || String(err);
  });

  api.listener.on('closed', (code, reason) => {
    if (state === 'LOGGED_IN') {
      lastError = `Zalo listener đóng (${code}): ${reason || ''}`;
    }
  });

  api.listener.start({ retryOnClose: true });
}

let sendChain = Promise.resolve();
let lastSendTimestamp = 0;
const MIN_SEND_GAP_MS = 1500;

function enqueueZaloSend(task) {
  const run = sendChain.then(async () => {
    const waitMs = Math.max(0, MIN_SEND_GAP_MS - (Date.now() - lastSendTimestamp));
    if (waitMs > 0) await new Promise((r) => setTimeout(r, waitMs));
    try {
      return await task();
    } finally {
      lastSendTimestamp = Date.now();
    }
  });
  sendChain = run.catch(() => {});
  return run;
}

async function downloadTempImage(imageUrl) {
  if (!imageUrl || !/^https?:\/\//i.test(String(imageUrl))) return null;
  try {
    const resp = await fetch(String(imageUrl), { signal: AbortSignal.timeout(5000) });
    if (!resp.ok) return null;
    const ct = (resp.headers.get('content-type') || '').toLowerCase();
    const ext = ct.includes('png') ? '.png' : ct.includes('webp') ? '.webp' : '.jpg';
    const buf = Buffer.from(await resp.arrayBuffer());
    if (!buf.length || buf.length > 5 * 1024 * 1024) return null;
    const tmpFile = path.join(os.tmpdir(), `ares-zalo-${Date.now()}-${Math.random().toString(36).slice(2)}${ext}`);
    fs.writeFileSync(tmpFile, buf);
    return tmpFile;
  } catch {
    return null;
  }
}

async function sendWithOptionalImage(text, id, type, imageUrl) {
  const tmpFile = await downloadTempImage(imageUrl);
  if (tmpFile) {
    try {
      await api.sendMessage({ msg: String(text), attachments: [tmpFile] }, id, type);
      return;
    } catch {
      // Fall through to text-only send
    } finally {
      try { if (fs.existsSync(tmpFile)) fs.unlinkSync(tmpFile); } catch {}
    }
  }
  await api.sendMessage(String(text), id, type);
}

async function sendZaloText(chatId, text, explicitType = null, imageUrl = null) {
  return enqueueZaloSend(async () => {
    if (!api || state !== 'LOGGED_IN') {
      throw new Error('Zalo cá nhân chưa đăng nhập QR');
    }
    const id = String(chatId).trim();
    const type = explicitType !== null
      ? explicitType
      : (threadTypes.get(id) ?? ThreadType.User);
    try {
      await sendWithOptionalImage(text, id, type, imageUrl);
      lastActivity = new Date().toISOString();
      lastError = '';
      return true;
    } catch (err) {
      // Fallback to Group if User thread failed and type wasn't pinned
      if (explicitType === null && type === ThreadType.User) {
        try {
          await sendWithOptionalImage(text, id, ThreadType.Group, imageUrl);
          saveThreadType(id, ThreadType.Group);
          lastActivity = new Date().toISOString();
          lastError = '';
          return true;
        } catch (err2) {
          throw err2;
        }
      }
      throw err;
    }
  });
}

async function resumeSavedSession() {
  if (!fs.existsSync(SESSION_FILE)) return;
  try {
    const saved = JSON.parse(fs.readFileSync(SESSION_FILE, 'utf8'));
    if (!saved?.cookie || !saved?.imei || !saved?.userAgent) return;
    const zalo = createZaloClient();
    const logged = await zalo.login(saved);
    await attachApi(logged);
    console.log('[zalo-qr-bridge] Resumed saved Zalo session:', account?.name);
  } catch (err) {
    lastError = 'Phiên Zalo cũ hết hạn — vui lòng quét lại QR';
    state = 'IDLE';
    try { fs.unlinkSync(SESSION_FILE); } catch {}
  }
}

function startQrLogin() {
  if (activeLoginAbort) {
    try { activeLoginAbort(); } catch {}
    activeLoginAbort = null;
  }
  if (api?.listener) {
    try { api.listener.stop(); } catch {}
    api = null;
  }
  account = null;
  scannedUser = null;
  qrImage = '';
  lastError = '';
  state = 'WAITING_QR';

  return new Promise((resolve) => {
    let settled = false;
    const done = () => {
      if (!settled) {
        settled = true;
        resolve(snapshot());
      }
    };
    const timer = setTimeout(done, 12000);

    const zalo = createZaloClient();
    zalo.loginQR({}, (event) => {
      if (!event) return;
      if (event.actions?.abort) activeLoginAbort = event.actions.abort;
      switch (event.type) {
        case LoginQRCallbackEventType.QRCodeGenerated: {
          const rawImg = event.data?.image || '';
          qrImage = rawImg.startsWith('data:') ? rawImg : (rawImg ? `data:image/png;base64,${rawImg}` : '');
          state = 'QR_READY';
          clearTimeout(timer);
          done();
          break;
        }
        case LoginQRCallbackEventType.QRCodeScanned: {
          state = 'SCANNED';
          scannedUser = event.data || null;
          break;
        }
        case LoginQRCallbackEventType.QRCodeExpired: {
          state = 'EXPIRED';
          qrImage = '';
          lastError = 'Mã QR đã hết hạn — bấm Tạo lại QR để quét.';
          clearTimeout(timer);
          done();
          break;
        }
        case LoginQRCallbackEventType.QRCodeDeclined: {
          state = 'DECLINED';
          qrImage = '';
          lastError = 'Bạn đã từ chối đăng nhập trên điện thoại.';
          clearTimeout(timer);
          done();
          break;
        }
        case LoginQRCallbackEventType.GotLoginInfo: {
          try {
            fs.writeFileSync(SESSION_FILE, JSON.stringify(event.data), 'utf8');
          } catch {}
          break;
        }
      }
    }).then(async (loggedApi) => {
      activeLoginAbort = null;
      await attachApi(loggedApi);
      clearTimeout(timer);
      done();
    }).catch((err) => {
      activeLoginAbort = null;
      if (state !== 'LOGGED_IN') {
        state = 'ERROR';
        lastError = err?.message || 'Không tạo được phiên QR Zalo';
      }
      clearTimeout(timer);
      done();
    });
  });
}

async function logoutZalo() {
  if (activeLoginAbort) {
    try { activeLoginAbort(); } catch {}
    activeLoginAbort = null;
  }
  try { api?.listener?.stop?.(); } catch {}
  try { await api?.logout?.(); } catch {}
  api = null;
  account = null;
  scannedUser = null;
  qrImage = '';
  lastError = '';
  state = 'IDLE';
  try { if (fs.existsSync(SESSION_FILE)) fs.unlinkSync(SESSION_FILE); } catch {}
  return snapshot();
}

function snapshot() {
  return {
    bridgeOnline: true,
    state,
    loggedIn: state === 'LOGGED_IN',
    account,
    scannedUser,
    qrImage,
    lastError,
    lastActivity
  };
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => { raw += chunk; });
    req.on('end', () => {
      if (!raw) return resolve({});
      try { resolve(JSON.parse(raw)); } catch (e) { reject(e); }
    });
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  const url = (req.url || '/').split('?')[0];

  if (req.method === 'GET' && url === '/status') {
    res.end(JSON.stringify(snapshot()));
    return;
  }

  const sec = req.headers['x-bridge-secret'];
  if (sec !== BRIDGE_SECRET) {
    res.statusCode = 403;
    res.end(JSON.stringify({ ok: false, error: 'Forbidden' }));
    return;
  }

  try {
    if (req.method === 'POST' && url === '/qr/start') {
      const data = await startQrLogin();
      res.end(JSON.stringify(data));
      return;
    }
    if (req.method === 'POST' && url === '/logout') {
      const data = await logoutZalo();
      res.end(JSON.stringify(data));
      return;
    }
    if (req.method === 'POST' && url === '/send') {
      const body = await readJson(req);
      if (!body.chatId || !body.text) {
        res.statusCode = 400;
        res.end(JSON.stringify({ ok: false, error: 'Missing chatId or text' }));
        return;
      }
      await sendZaloText(body.chatId, body.text, null, body.imageUrl || null);
      res.end(JSON.stringify({ ok: true }));
      return;
    }
    res.statusCode = 404;
    res.end(JSON.stringify({ ok: false, error: 'Not found' }));
  } catch (err) {
    res.statusCode = 500;
    res.end(JSON.stringify({ ok: false, error: err?.message || String(err) }));
  }
});

server.listen(PORT, HOST, () => {
  console.log(`[zalo-qr-bridge] Listening on http://${HOST}:${PORT}`);
  resumeSavedSession();
});
