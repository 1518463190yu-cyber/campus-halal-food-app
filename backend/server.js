import express from 'express';
import cors from 'cors';
import jwt from 'jsonwebtoken';
import bcrypt from 'bcryptjs';
import db, { initDatabase, dbAll, dbGet, dbRun } from './database.js';

const app = express();
const PORT = 3000;
const JWT_SECRET = 'campus-food-secret-key-2026';

/* ============================================================
 *  Global middleware
 * ============================================================ */

app.use(cors());
app.use(express.json());

/* ============================================================
 *  Auth helpers
 * ============================================================ */

function generateToken(user) {
  return jwt.sign(
    { id: user.id, username: user.username, role: user.role },
    JWT_SECRET,
    { expiresIn: '24h' },
  );
}

function authenticate(req, res, next) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Authentication required. Provide a Bearer token.' });
  }
  const token = header.split(' ')[1];
  try {
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid or expired token.' });
  }
}

/* ============================================================
 *  Response helpers
 * ============================================================ */

function formatOrder(order) {
  if (!order) return null;
  return {
    id: order.id,
    pickup_code: order.pickup_code,
    customer_name: order.customer_name,
    customer_phone: order.customer_phone,
    stall_id: order.stall_id,
    items: order.items_json ? JSON.parse(order.items_json) : [],
    total: order.total,
    status: order.status,
    payment_method: order.payment_method,
    points_earned: order.points_earned,
    user_id: order.user_id,
    created_at: order.created_at,
  };
}

/* ============================================================
 *  Static data
 * ============================================================ */

const CATEGORIES = [
  { id: 'all',     name: 'All',     emoji: '🍽️' },
  { id: 'rice',    name: 'Rice',    emoji: '🍚' },
  { id: 'noodle',  name: 'Noodle',  emoji: '🍜' },
  { id: 'snack',   name: 'Snack',   emoji: '🥞' },
  { id: 'drink',   name: 'Drink',   emoji: '☕' },
  { id: 'dessert', name: 'Dessert', emoji: '🍧' },
];

const REWARD_ITEMS = [
  { id: 1, name: 'Free Roti Canai',        points: 30,  emoji: '🥞' },
  { id: 2, name: 'Free Teh Tarik',         points: 40,  emoji: '🍵' },
  { id: 3, name: 'Free Kopi O Ais',        points: 50,  emoji: '🥤' },
  { id: 4, name: 'Free Nasi Lemak Special', points: 80, emoji: '🍚' },
  { id: 5, name: 'RM5 OFF Coupon',         points: 100, emoji: '🎟️' },
];

/* ============================================================
 *  AUTH ROUTES
 * ============================================================ */

// POST /api/auth/login  —  user login
app.post('/api/auth/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) {
      return res.status(400).json({ error: 'Username and password are required.' });
    }

    const user = await dbGet('SELECT * FROM users WHERE username = ?', [username]);
    if (!user) {
      return res.status(401).json({ error: 'Invalid username or password.' });
    }

    const match = bcrypt.compareSync(password, user.password_hash);
    if (!match) {
      return res.status(401).json({ error: 'Invalid username or password.' });
    }

    const token = generateToken(user);
    res.json({
      token,
      user: {
        id: user.id,
        username: user.username,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        points: user.points,
      },
    });
  } catch (err) {
    console.error('[Login]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// POST /api/auth/register  —  user registration
app.post('/api/auth/register', async (req, res) => {
  try {
    const { username, password, name, email, phone } = req.body;
    if (!username || !password || !name) {
      return res.status(400).json({ error: 'Username, password and name are required.' });
    }

    const existing = await dbGet('SELECT id FROM users WHERE username = ?', [username]);
    if (existing) {
      return res.status(409).json({ error: 'Username already exists.' });
    }

    const hash = bcrypt.hashSync(password, 10);
    const result = await dbRun(
      `INSERT INTO users (username, password_hash, name, email, phone, role, points)
       VALUES (?, ?, ?, ?, ?, 'student', 0)`,
      [username, hash, name, email || null, phone || null],
    );

    const user = await dbGet('SELECT * FROM users WHERE id = ?', [result.lastID]);
    const token = generateToken(user);

    res.status(201).json({
      token,
      user: {
        id: user.id,
        username: user.username,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        points: user.points,
      },
    });
  } catch (err) {
    console.error('[Register]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/auth/profile  —  current user info (requires token)
app.get('/api/auth/profile', authenticate, async (req, res) => {
  try {
    const user = await dbGet('SELECT * FROM users WHERE id = ?', [req.user.id]);
    if (!user) {
      return res.status(404).json({ error: 'User not found.' });
    }
    res.json({
      id: user.id,
      username: user.username,
      name: user.name,
      email: user.email,
      phone: user.phone,
      role: user.role,
      points: user.points,
      created_at: user.created_at,
    });
  } catch (err) {
    console.error('[Profile]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

/* ============================================================
 *  STUDENT ROUTES
 * ============================================================ */

// GET /api/categories  —  all categories
app.get('/api/categories', (_req, res) => {
  res.json(CATEGORIES);
});

// GET /api/stalls  —  all stalls (optional ?category=)
app.get('/api/stalls', async (req, res) => {
  try {
    const { category } = req.query;
    let rows;
    if (category && category !== 'all') {
      rows = await dbAll('SELECT * FROM stalls WHERE category = ? ORDER BY id', [category]);
    } else {
      rows = await dbAll('SELECT * FROM stalls ORDER BY id');
    }
    res.json(rows);
  } catch (err) {
    console.error('[Stalls]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/stalls/:id  —  single stall
app.get('/api/stalls/:id', async (req, res) => {
  try {
    const stall = await dbGet('SELECT * FROM stalls WHERE id = ?', [req.params.id]);
    if (!stall) {
      return res.status(404).json({ error: 'Stall not found.' });
    }
    res.json(stall);
  } catch (err) {
    console.error('[Stall detail]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/stalls/:id/foods  —  foods for a stall
app.get('/api/stalls/:id/foods', async (req, res) => {
  try {
    const stall = await dbGet('SELECT id FROM stalls WHERE id = ?', [req.params.id]);
    if (!stall) {
      return res.status(404).json({ error: 'Stall not found.' });
    }
    const foods = await dbAll('SELECT * FROM foods WHERE stall_id = ? ORDER BY is_popular DESC, id', [req.params.id]);
    res.json(foods);
  } catch (err) {
    console.error('[Stall foods]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/foods  —  all foods (optional ?category= ?search= ?popular=)
app.get('/api/foods', async (req, res) => {
  try {
    const { category, search, popular } = req.query;
    let sql = 'SELECT * FROM foods WHERE 1=1';
    const params = [];

    if (category && category !== 'all') {
      sql += ' AND category = ?';
      params.push(category);
    }
    if (search) {
      sql += ' AND name LIKE ?';
      params.push(`%${search}%`);
    }
    if (popular === 'true') {
      sql += ' AND is_popular = 1';
    }

    sql += ' ORDER BY is_popular DESC, id';
    const rows = await dbAll(sql, params);
    res.json(rows);
  } catch (err) {
    console.error('[Foods]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/foods/:id  —  single food
app.get('/api/foods/:id', async (req, res) => {
  try {
    const food = await dbGet('SELECT * FROM foods WHERE id = ?', [req.params.id]);
    if (!food) {
      return res.status(404).json({ error: 'Food not found.' });
    }
    res.json(food);
  } catch (err) {
    console.error('[Food detail]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/coupons  —  all coupons
app.get('/api/coupons', async (_req, res) => {
  try {
    const rows = await dbAll('SELECT * FROM coupons ORDER BY id');
    res.json(rows);
  } catch (err) {
    console.error('[Coupons]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// POST /api/orders  —  create order (requires token)
app.post('/api/orders', authenticate, async (req, res) => {
  try {
    const { items, stall_id, payment_method, pickup_code, total, customer_name, customer_phone } = req.body;

    if (!items || !Array.isArray(items) || items.length === 0) {
      return res.status(400).json({ error: 'items array is required and must not be empty.' });
    }
    if (!pickup_code || total == null) {
      return res.status(400).json({ error: 'pickup_code and total are required.' });
    }

    const pointsEarned = Math.floor(Number(total) || 0);
    const itemsJson = JSON.stringify(items);

    const result = await dbRun(
      `INSERT INTO orders
         (pickup_code, customer_name, customer_phone, stall_id, items_json, total, status, payment_method, points_earned, user_id)
       VALUES (?, ?, ?, ?, ?, ?, 'new', ?, ?, ?)`,
      [
        pickup_code,
        customer_name || null,
        customer_phone || null,
        stall_id || null,
        itemsJson,
        total,
        payment_method || 'cash',
        pointsEarned,
        req.user.id,
      ],
    );

    // Add points to the user
    if (pointsEarned > 0) {
      await dbRun('UPDATE users SET points = points + ? WHERE id = ?', [pointsEarned, req.user.id]);
    }

    const order = await dbGet('SELECT * FROM orders WHERE id = ?', [result.lastID]);
    res.status(201).json(formatOrder(order));
  } catch (err) {
    console.error('[Create order]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/orders  —  all orders for current user (requires token)
app.get('/api/orders', authenticate, async (req, res) => {
  try {
    const rows = await dbAll(
      'SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC',
      [req.user.id],
    );
    res.json(rows.map(formatOrder));
  } catch (err) {
    console.error('[User orders]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/orders/:id  —  single order detail
app.get('/api/orders/:id', async (req, res) => {
  try {
    const order = await dbGet('SELECT * FROM orders WHERE id = ?', [req.params.id]);
    if (!order) {
      return res.status(404).json({ error: 'Order not found.' });
    }
    res.json(formatOrder(order));
  } catch (err) {
    console.error('[Order detail]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// PATCH /api/orders/:id/status  —  update order status
app.patch('/api/orders/:id/status', async (req, res) => {
  try {
    const { status } = req.body;
    const validStatuses = ['new', 'preparing', 'ready', 'done', 'cancelled'];
    if (!status || !validStatuses.includes(status)) {
      return res.status(400).json({
        error: `Invalid status. Must be one of: ${validStatuses.join(', ')}.`,
      });
    }

    const existing = await dbGet('SELECT * FROM orders WHERE id = ?', [req.params.id]);
    if (!existing) {
      return res.status(404).json({ error: 'Order not found.' });
    }

    await dbRun('UPDATE orders SET status = ? WHERE id = ?', [status, req.params.id]);
    const order = await dbGet('SELECT * FROM orders WHERE id = ?', [req.params.id]);
    res.json(formatOrder(order));
  } catch (err) {
    console.error('[Update order status]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/rewards  —  user points + redeemable items (requires token)
app.get('/api/rewards', authenticate, async (req, res) => {
  try {
    const user = await dbGet('SELECT points FROM users WHERE id = ?', [req.user.id]);
    res.json({
      points: user ? user.points : 0,
      rewards: REWARD_ITEMS,
    });
  } catch (err) {
    console.error('[Rewards]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

/* ============================================================
 *  MERCHANT ROUTES
 * ============================================================ */

// GET /api/merchant/orders  —  all orders (optional ?status=)
app.get('/api/merchant/orders', async (req, res) => {
  try {
    const { status } = req.query;
    let rows;
    if (status) {
      rows = await dbAll(
        'SELECT * FROM orders WHERE status = ? ORDER BY created_at DESC',
        [status],
      );
    } else {
      rows = await dbAll('SELECT * FROM orders ORDER BY created_at DESC');
    }
    res.json(rows.map(formatOrder));
  } catch (err) {
    console.error('[Merchant orders]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/merchant/dashboard  —  dashboard statistics
app.get('/api/merchant/dashboard', async (_req, res) => {
  try {
    const todayOrders = await dbGet(
      `SELECT COUNT(*) AS count, COALESCE(SUM(total), 0) AS revenue
       FROM orders WHERE DATE(created_at) = DATE('now')`,
    );
    const pending = await dbGet(
      `SELECT COUNT(*) AS count FROM orders WHERE status IN ('new', 'preparing')`,
    );
    const completed = await dbGet(
      `SELECT COUNT(*) AS count FROM orders WHERE status = 'done'`,
    );

    res.json({
      today_orders: todayOrders.count || 0,
      today_revenue: todayOrders.revenue || 0,
      pending_count: pending.count || 0,
      completed_count: completed.count || 0,
    });
  } catch (err) {
    console.error('[Dashboard]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/merchant/sales  —  7-day sales data
app.get('/api/merchant/sales', async (_req, res) => {
  try {
    const rows = await dbAll('SELECT day, revenue FROM sales_daily ORDER BY id');
    res.json(rows);
  } catch (err) {
    console.error('[Sales]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// GET /api/merchant/top-selling  —  top-selling items
app.get('/api/merchant/top-selling', async (_req, res) => {
  try {
    const rows = await dbAll('SELECT name, order_count, revenue FROM top_selling ORDER BY order_count DESC');
    res.json(rows);
  } catch (err) {
    console.error('[Top selling]', err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

/* ============================================================
 *  Fallback & error handlers
 * ============================================================ */

app.use((req, res) => {
  res.status(404).json({ error: `Route not found: ${req.method} ${req.path}` });
});

app.use((err, _req, res, _next) => {
  console.error('[Unhandled error]', err);
  res.status(500).json({ error: 'Internal server error.' });
});

/* ============================================================
 *  Start server
 * ============================================================ */

app.listen(PORT, async () => {
  await initDatabase();
  console.log(`\n  Campus Food API running at http://localhost:${PORT}`);
  console.log(`  Default users: student / 123456 , merchant / 123456\n`);
});
