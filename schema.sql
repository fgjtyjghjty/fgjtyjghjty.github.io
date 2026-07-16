-- 在 Supabase SQL Editor 里一次性执行以下全部 SQL

-- 1. 用户表
CREATE TABLE profiles (
  id BIGINT PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  email TEXT,
  is_admin BOOLEAN DEFAULT false,
  is_banned BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 2. 管理员账号（ID=1000，密码 admin123，请登录后立即修改）
--    密码是 admin123 的 SHA-256 值
INSERT INTO profiles (id, username, password_hash, email, is_admin, is_banned)
VALUES (1000, 'admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'admin@chat.com', true, false)
ON CONFLICT (id) DO NOTHING;

-- 3. 待审核注册表
CREATE TABLE pending_registrations (
  id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  email TEXT NOT NULL,
  verification_code TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 4. 好友关系表
CREATE TABLE friends (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  friend_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, friend_id)
);

-- 5. 私聊消息表
CREATE TABLE messages_private (
  id BIGSERIAL PRIMARY KEY,
  sender_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  receiver_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 6. 公共大厅消息表
CREATE TABLE messages_public (
  id BIGSERIAL PRIMARY KEY,
  sender_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 7. 群聊表
CREATE TABLE groups (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  creator_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  password_hash TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 8. 群成员表
CREATE TABLE group_members (
  id BIGSERIAL PRIMARY KEY,
  group_id BIGINT REFERENCES groups(id) ON DELETE CASCADE,
  user_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  joined_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(group_id, user_id)
);

-- 9. 群聊消息表
CREATE TABLE group_messages (
  id BIGSERIAL PRIMARY KEY,
  group_id BIGINT REFERENCES groups(id) ON DELETE CASCADE,
  sender_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 10. 公告表
CREATE TABLE announcements (
  id BIGSERIAL PRIMARY KEY,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 11. 在线会话表（用于强制下线）
CREATE TABLE sessions (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES profiles(id) ON DELETE CASCADE UNIQUE,
  token TEXT NOT NULL,
  last_active TIMESTAMPTZ DEFAULT now()
);

-- 12. 开启实时订阅（聊天消息实时推送必须）
ALTER PUBLICATION supabase_realtime ADD TABLE messages_public;
ALTER PUBLICATION supabase_realtime ADD TABLE messages_private;
ALTER PUBLICATION supabase_realtime ADD TABLE group_messages;
ALTER PUBLICATION supabase_realtime ADD TABLE announcements;
