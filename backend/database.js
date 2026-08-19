import sqlite3 from 'sqlite3';
import bcrypt from 'bcryptjs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const DB_PATH = path.join(__dirname, 'campus_food.db');

const db = new sqlite3.Database(DB_PATH);

/* ============================================================
 *  Promise-based helper wrappers around sqlite3
 * ============================================================ */

export function dbAll(sql, params = []) {
  return new Promise((resolve, reject) => {
    db.all(sql, params, (err, rows) => {
      if (err) reject(err);
      else resolve(rows);
    });
  });
}

export function dbGet(sql, params = []) {
  return new Promise((resolve, reject) => {
    db.get(sql, params, (err, row) => {
      if (err) reject(err);
      else resolve(row);
    });
  });
}

export function dbRun(sql, params = []) {
  return new Promise((resolve, reject) => {
    db.run(sql, params, function (err) {
      if (err) reject(err);
      else resolve({ lastID: this.lastID, changes: this.changes });
    });
  });
}

/* ============================================================
 *  Database initialisation — creates tables and seed data
 * ============================================================ */

export async function initDatabase() {
  /* ---------- Create tables ---------- */

  await dbRun(`
    CREATE TABLE IF NOT EXISTS users (
      id            INTEGER PRIMARY KEY AUTOINCREMENT,
      username      TEXT UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      name          TEXT NOT NULL,
      email         TEXT,
      phone         TEXT,
      role          TEXT DEFAULT 'student',
      points        INTEGER DEFAULT 0,
      created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `);

  await dbRun(`
    CREATE TABLE IF NOT EXISTS stalls (
      id           INTEGER PRIMARY KEY AUTOINCREMENT,
      name         TEXT NOT NULL,
      emoji        TEXT,
      banner_color TEXT,
      rating       REAL,
      reviews      INTEGER,
      prep_time    TEXT,
      distance     TEXT,
      tags         TEXT,
      category     TEXT
    )
  `);

  await dbRun(`
    CREATE TABLE IF NOT EXISTS foods (
      id          INTEGER PRIMARY KEY AUTOINCREMENT,
      stall_id    INTEGER,
      name        TEXT NOT NULL,
      description TEXT,
      price       REAL,
      old_price   REAL,
      emoji       TEXT,
      category    TEXT,
      is_popular  INTEGER DEFAULT 0,
      FOREIGN KEY (stall_id) REFERENCES stalls(id)
    )
  `);

  await dbRun(`
    CREATE TABLE IF NOT EXISTS coupons (
      id           INTEGER PRIMARY KEY AUTOINCREMENT,
      amount       TEXT,
      unit         TEXT,
      title        TEXT,
      description  TEXT,
      expiry       TEXT,
      min_spend    REAL,
      valid_period TEXT
    )
  `);

  await dbRun(`
    CREATE TABLE IF NOT EXISTS orders (
      id            INTEGER PRIMARY KEY AUTOINCREMENT,
      pickup_code   TEXT,
      customer_name TEXT,
      customer_phone TEXT,
      stall_id      INTEGER,
      items_json    TEXT,
      total         REAL,
      status        TEXT DEFAULT 'new',
      payment_method TEXT,
      points_earned INTEGER DEFAULT 0,
      user_id       INTEGER,
      created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (stall_id) REFERENCES stalls(id)
    )
  `);

  await dbRun(`
    CREATE TABLE IF NOT EXISTS sales_daily (
      id      INTEGER PRIMARY KEY AUTOINCREMENT,
      day     TEXT,
      revenue REAL
    )
  `);

  await dbRun(`
    CREATE TABLE IF NOT EXISTS top_selling (
      id          INTEGER PRIMARY KEY AUTOINCREMENT,
      name        TEXT,
      order_count INTEGER,
      revenue     REAL
    )
  `);

  /* ---------- Check whether seed data already exists ---------- */

  const row = await dbGet('SELECT COUNT(*) AS count FROM users');
  if (row.count > 0) {
    console.log('[DB] Database already initialised — skipping seed data.');
    return;
  }

  console.log('[DB] Initialising database with seed data ...');

  /* ---------- Users ---------- */

  const pwdHash = bcrypt.hashSync('123456', 10);

  const users = [
    ['student',  pwdHash, 'Student User',  'student@campus.edu',  '0123456789', 'student',  150],
    ['merchant', pwdHash, 'Merchant User', 'merchant@campus.edu', '0123456788', 'merchant', 0],
    ['ahmad',    pwdHash, 'Ahmad Zaki',    'ahmad@campus.edu',    '01112345678', 'student', 85],
    ['nurul',    pwdHash, 'Nurul Ain',     'nurul@campus.edu',    '01112345679', 'student', 60],
  ];

  for (const u of users) {
    await dbRun(
      `INSERT INTO users (username, password_hash, name, email, phone, role, points)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      u,
    );
  }

  /* ---------- Stalls ---------- */

  const stalls = [
    [1, 'Nasi Lemak Corner', '🍚', '#FF6B6B', 4.8, 234, '10-15 min', '150m', 'Halal/Malay/Popular', 'rice'],
    [2, 'Mee Goreng House',  '🍜', '#4ECDC4', 4.6, 189, '10-15 min', '200m', 'Halal/Chinese',       'noodle'],
    [3, 'Kopi Express',      '☕', '#FFD93D', 4.7, 321, '5-10 min',  '100m', 'Halal/Beverage',      'drink'],
    [4, 'Roti Canai Stall',  '🥞', '#6BCB77', 4.9, 412, '5-10 min',  '120m', 'Halal/Indian/Popular','snack'],
    [5, 'Satay Senayan',     '🍢', '#FF9F43', 4.5, 156, '15-20 min', '300m', 'Halal/Grill',         'snack'],
    [6, 'Cendol House',      '🍧', '#A29BFE', 4.4,  98, '5-10 min',  '250m', 'Halal/Dessert',       'dessert'],
  ];

  for (const s of stalls) {
    await dbRun(
      `INSERT INTO stalls (id, name, emoji, banner_color, rating, reviews, prep_time, distance, tags, category)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      s,
    );
  }

  /* ---------- Foods ---------- */

  const foods = [
    [1,  1, 'Nasi Lemak Special',        'Coconut rice with sambal, fried chicken, egg, and anchovies', 8.50, 10.00, '🍚', 'rice',    1],
    [2,  1, 'Nasi Lemak Ayam',           'Coconut rice with fried chicken and sambal',                 7.50, null,  '🍗', 'rice',    0],
    [3,  1, 'Rendang Rice',              'Rice with beef rendang and side dishes',                     9.00, null,  '🍛', 'rice',    0],
    [4,  2, 'Mee Goreng Mamak',          'Stir-fried noodles with vegetables and egg',                 7.00, null,  '🍜', 'noodle',  1],
    [5,  2, 'Mee Sup',                   'Noodle soup with chicken and vegetables',                    8.00, null,  '🍲', 'noodle',  0],
    [6,  2, 'Kuey Teow Goreng',          'Stir-fried flat rice noodles with prawns',                   7.50, null,  '🍝', 'noodle',  0],
    [7,  3, 'Kopi O Ais',                'Iced black coffee with sugar',                               3.50, null,  '🥤', 'drink',   1],
    [8,  3, 'Teh Tarik',                 'Hot pulled milk tea',                                        3.00, null,  '🍵', 'drink',   0],
    [9,  3, 'Milo Ais',                  'Iced chocolate malt drink',                                  4.00, null,  '🥤', 'drink',   0],
    [10, 4, 'Roti Canai',                'Flaky flatbread served with curry',                          2.50, null,  '🥞', 'snack',   1],
    [11, 4, 'Roti Telur',                'Flatbread with egg filling',                                 3.50, null,  '🍳', 'snack',   0],
    [12, 4, 'Roti Tisu',                 'Crispy paper-thin flatbread',                                3.00, null,  '🥖', 'snack',   0],
    [13, 5, 'Chicken Satay (10 sticks)', 'Grilled chicken skewers with peanut sauce',                 12.00, null,  '🍢', 'snack',   0],
    [14, 5, 'Beef Satay (10 sticks)',    'Grilled beef skewers with peanut sauce',                    14.00, null,  '🍢', 'snack',   0],
    [15, 6, 'Cendol',                    'Iced dessert with green jelly and coconut milk',             4.50, null,  '🍧', 'dessert', 1],
    [16, 6, 'Ais Kacang',                'Shaved ice with sweet beans and syrup',                      5.00, null,  '🍨', 'dessert', 0],
  ];

  for (const f of foods) {
    await dbRun(
      `INSERT INTO foods (id, stall_id, name, description, price, old_price, emoji, category, is_popular)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      f,
    );
  }

  /* ---------- Coupons ---------- */

  const coupons = [
    [1, '15', '%',    'Student Discount', '10% off for all students',           'Dec 31',     0,  ''],
    [2, '3',  'RM',   'First Order',      'Min spend RM 15',                    'Dec 31',    15,  ''],
    [3, '5',  'RM',   'Lunch Combo',      'Min spend RM 20 11AM-2PM',           'This week', 20,  '11AM-2PM'],
    [4, '1',  'BOGO', 'Roti Canai',       'Buy 1 get 1 free',                   'Today only', 0,  ''],
  ];

  for (const c of coupons) {
    await dbRun(
      `INSERT INTO coupons (id, amount, unit, title, description, expiry, min_spend, valid_period)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      c,
    );
  }

  /* ---------- Orders (merchant seed data) ---------- */

  const now = Date.now();
  const minutes = (m) => new Date(now - m * 60 * 1000).toISOString();

  const orders = [
    {
      pickup_code: 'A0247', customer_name: 'Ahmad Zaki', customer_phone: '01112345678',
      stall_id: 1, total: 12.00, status: 'new', payment_method: 'cash', points_earned: 12,
      user_id: 3, created_at: minutes(2),
      items: [
        { food_id: 1, name: 'Nasi Lemak Special', price: 8.50, quantity: 1 },
        { food_id: 7, name: 'Kopi O Ais',         price: 3.50, quantity: 1 },
      ],
    },
    {
      pickup_code: 'A0246', customer_name: 'Nurul Ain', customer_phone: '01112345679',
      stall_id: 2, total: 17.00, status: 'preparing', payment_method: 'ewallet', points_earned: 17,
      user_id: 4, created_at: minutes(5),
      items: [
        { food_id: 4, name: 'Mee Goreng Mamak', price: 7.00, quantity: 2 },
        { food_id: 8, name: 'Teh Tarik',        price: 3.00, quantity: 1 },
      ],
    },
    {
      pickup_code: 'A0245', customer_name: 'Lim Wei', customer_phone: '01298765432',
      stall_id: 4, total: 11.00, status: 'ready', payment_method: 'cash', points_earned: 11,
      user_id: null, created_at: minutes(8),
      items: [
        { food_id: 10, name: 'Roti Canai',  price: 2.50, quantity: 3 },
        { food_id: 11, name: 'Roti Telur',  price: 3.50, quantity: 1 },
      ],
    },
    {
      pickup_code: 'A0244', customer_name: 'Fatimah', customer_phone: '01345678901',
      stall_id: 6, total: 14.00, status: 'done', payment_method: 'ewallet', points_earned: 14,
      user_id: null, created_at: minutes(15),
      items: [
        { food_id: 15, name: 'Cendol',     price: 4.50, quantity: 2 },
        { food_id: 16, name: 'Ais Kacang', price: 5.00, quantity: 1 },
      ],
    },
    {
      pickup_code: 'A0243', customer_name: 'Mohd Farid', customer_phone: '01456789012',
      stall_id: 5, total: 32.00, status: 'done', payment_method: 'card', points_earned: 32,
      user_id: null, created_at: minutes(22),
      items: [
        { food_id: 13, name: 'Chicken Satay (10 sticks)', price: 12.00, quantity: 2 },
        { food_id: 9,  name: 'Milo Ais',                   price: 4.00,  quantity: 2 },
      ],
    },
  ];

  for (const o of orders) {
    await dbRun(
      `INSERT INTO orders
         (pickup_code, customer_name, customer_phone, stall_id, items_json, total, status, payment_method, points_earned, user_id, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        o.pickup_code, o.customer_name, o.customer_phone, o.stall_id,
        JSON.stringify(o.items), o.total, o.status, o.payment_method,
        o.points_earned, o.user_id, o.created_at,
      ],
    );
  }

  /* ---------- Daily sales (7 days) ---------- */

  const sales = [
    [1, 'Mon', 185],
    [2, 'Tue', 220],
    [3, 'Wed', 198],
    [4, 'Thu', 310],
    [5, 'Fri', 342],
    [6, 'Sat', 168],
    [7, 'Sun', 145],
  ];

  for (const s of sales) {
    await dbRun('INSERT INTO sales_daily (id, day, revenue) VALUES (?, ?, ?)', s);
  }

  /* ---------- Top-selling items ---------- */

  const topSelling = [
    [1, 'Nasi Lemak Special', 48, 408],
    [2, 'Roti Canai',         42, 105],
    [3, 'Mee Goreng Mamak',   35, 245],
    [4, 'Teh Tarik',          30,  90],
    [5, 'Kopi O Ais',         28,  98],
  ];

  for (const t of topSelling) {
    await dbRun('INSERT INTO top_selling (id, name, order_count, revenue) VALUES (?, ?, ?, ?)', t);
  }

  console.log('[DB] Seed data inserted successfully.');
}

export default db;
