# Campus Food API

Node.js + Express + SQLite 后端服务，为校园美食 App 提供完整的 RESTful API。

## 技术栈

- **Runtime**: Node.js (ES Module)
- **Framework**: Express 4
- **Database**: SQLite3
- **Auth**: JWT (jsonwebtoken) + bcryptjs
- **CORS**: 启用

## 安装与启动

```bash
# 进入后端目录
cd campus-food-app/backend

# 安装依赖
npm install

# 启动服务
npm start          # 或 npm run dev
```

服务启动后监听 `http://localhost:3000`，首次启动会自动创建 `campus_food.db` 并插入全部种子数据。

## 默认账号

| 用户名   | 密码    | 角色     | 积分 |
|----------|---------|----------|------|
| student  | 123456  | student  | 150  |
| merchant | 123456  | merchant | 0    |
| ahmad    | 123456  | student  | 85   |
| nurul    | 123456  | student  | 60   |

## API 列表

### 认证 Auth

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/auth/login` | 用户登录，返回 JWT token | 否 |
| POST | `/api/auth/register` | 用户注册 | 否 |
| GET | `/api/auth/profile` | 获取当前用户信息 | 是 |

### 学生端 Student

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET | `/api/categories` | 获取所有分类 | 否 |
| GET | `/api/stalls` | 获取所有摊位（可选 `?category=`） | 否 |
| GET | `/api/stalls/:id` | 获取单个摊位详情 | 否 |
| GET | `/api/stalls/:id/foods` | 获取摊位的所有食品 | 否 |
| GET | `/api/foods` | 获取所有食品（可选 `?category=` `?search=` `?popular=true`） | 否 |
| GET | `/api/foods/:id` | 获取单个食品详情 | 否 |
| GET | `/api/coupons` | 获取所有优惠券 | 否 |
| POST | `/api/orders` | 创建订单 | 是 |
| GET | `/api/orders` | 获取用户所有订单 | 是 |
| GET | `/api/orders/:id` | 获取单个订单详情 | 否 |
| PATCH | `/api/orders/:id/status` | 更新订单状态 | 否 |
| GET | `/api/rewards` | 获取用户积分和可兑换商品 | 是 |

### 商家端 Merchant

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET | `/api/merchant/orders` | 获取所有订单（可选 `?status=`） | 否 |
| GET | `/api/merchant/dashboard` | 仪表盘统计 | 否 |
| GET | `/api/merchant/sales` | 7天销售数据 | 否 |
| GET | `/api/merchant/top-selling` | 热销商品排行 | 否 |

## 使用示例

```bash
# 登录获取 token
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"student","password":"123456"}'

# 获取所有摊位
curl http://localhost:3000/api/stalls

# 按分类筛选食品
curl http://localhost:3000/api/foods?category=rice

# 创建订单（需 Bearer token）
curl -X POST http://localhost:3000/api/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <your_token>" \
  -d '{
    "items": [{"food_id":1,"name":"Nasi Lemak Special","price":8.50,"quantity":1}],
    "stall_id": 1,
    "payment_method": "cash",
    "pickup_code": "A0248",
    "total": 8.50,
    "customer_name": "John Doe"
  }'

# 商家仪表盘
curl http://localhost:3000/api/merchant/dashboard
```

## 数据库表结构

| 表名 | 说明 |
|------|------|
| `users` | 用户（id, username, password_hash, name, email, phone, role, points, created_at） |
| `stalls` | 摊位（id, name, emoji, banner_color, rating, reviews, prep_time, distance, tags, category） |
| `foods` | 食品（id, stall_id, name, description, price, old_price, emoji, category, is_popular） |
| `coupons` | 优惠券（id, amount, unit, title, description, expiry, min_spend, valid_period） |
| `orders` | 订单（id, pickup_code, customer_name, customer_phone, stall_id, items_json, total, status, payment_method, points_earned, user_id, created_at） |
| `sales_daily` | 日销售（id, day, revenue） |
| `top_selling` | 热销（id, name, order_count, revenue） |
