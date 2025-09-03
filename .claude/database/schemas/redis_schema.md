# Redis Schema Design

## Overview
Redis configuration for caching, real-time features, and session management.

## Key Naming Conventions
- Namespace: `omnisocial:`
- Separator: `:`
- Format: `omnisocial:{entity}:{id}:{attribute}`

## Data Structures

### 1. User Sessions
```redis
# Session data (Hash)
omnisocial:session:{session_id}
  user_id: UUID
  ip_address: String
  user_agent: String
  created_at: Timestamp
  last_activity: Timestamp
  expires_at: Timestamp

# Active sessions per user (Set)
omnisocial:user:{user_id}:sessions -> Set of session_ids

# TTL: 24 hours for session data
```

### 2. User Cache
```redis
# User profile cache (Hash)
omnisocial:user:{user_id}:profile
  id: UUID
  username: String
  email: String
  display_name: String
  avatar_url: String
  bio: String
  follower_count: Number
  following_count: Number
  is_verified: Boolean
  cached_at: Timestamp

# User settings cache (Hash)
omnisocial:user:{user_id}:settings
  theme: String
  language: String
  timezone: String
  privacy_level: String
  notification_settings: JSON

# TTL: 1 hour for profile, 6 hours for settings
```

### 3. Authentication Tokens
```redis
# Auth token storage (String)
omnisocial:auth:token:{token_hash} -> user_id

# Refresh tokens (Hash)
omnisocial:auth:refresh:{refresh_token}
  user_id: UUID
  created_at: Timestamp
  expires_at: Timestamp
  ip_address: String

# Password reset tokens (String)
omnisocial:auth:reset:{token} -> user_id

# TTL: Based on token type (15min - 30days)
```

### 4. Real-time Presence
```redis
# User online status (Sorted Set)
omnisocial:presence:online -> {user_id: last_seen_timestamp}

# User activity status (Hash)
omnisocial:user:{user_id}:status
  status: String (online/away/busy/offline)
  last_seen: Timestamp
  current_page: String
  device: String

# Typing indicators (Set with TTL)
omnisocial:conversation:{conversation_id}:typing -> Set of user_ids

# TTL: 5 minutes for presence, 10 seconds for typing
```

### 5. Feed Cache
```redis
# User's home feed (List)
omnisocial:user:{user_id}:feed:home -> List of post_ids

# Trending feed (Sorted Set)
omnisocial:feed:trending -> {post_id: score}

# Feed metadata (Hash)
omnisocial:user:{user_id}:feed:meta
  last_refresh: Timestamp
  next_page_token: String
  total_items: Number

# TTL: 30 minutes for home feed, 5 minutes for trending
```

### 6. Notification Queue
```redis
# Unread notifications (List)
omnisocial:user:{user_id}:notifications:unread -> List of notification_ids

# Notification data (Hash)
omnisocial:notification:{notification_id}
  type: String
  title: String
  message: String
  entity_type: String
  entity_id: UUID
  sender_id: UUID
  created_at: Timestamp
  priority: Number

# Notification count (String)
omnisocial:user:{user_id}:notifications:count -> Number

# TTL: 7 days for notification data
```

### 7. Real-time Messaging
```redis
# Message queue (List)
omnisocial:messages:queue:{user_id} -> List of message_ids

# Unread message counts (Hash)
omnisocial:user:{user_id}:unread
  total: Number
  {conversation_id}: Number per conversation

# Recent conversations (Sorted Set)
omnisocial:user:{user_id}:conversations:recent -> {conversation_id: last_message_timestamp}

# Message cache (Hash)
omnisocial:message:{message_id}
  sender_id: UUID
  conversation_id: String
  content: String
  type: String
  created_at: Timestamp

# TTL: 1 hour for message cache
```

### 8. Rate Limiting
```redis
# API rate limiting (Sorted Set with sliding window)
omnisocial:ratelimit:api:{user_id}:{endpoint} -> {request_id: timestamp}

# Action rate limiting (String with increment)
omnisocial:ratelimit:action:{user_id}:{action} -> count

# Login attempts (String)
omnisocial:ratelimit:login:{ip_address} -> attempt_count

# TTL: Based on window size (1min - 1hour)
```

### 9. Content Cache
```redis
# Post cache (Hash)
omnisocial:post:{post_id}
  user_id: UUID
  content: String
  media_urls: JSON
  likes: Number
  comments: Number
  shares: Number
  created_at: Timestamp

# Hot posts (Sorted Set)
omnisocial:posts:hot -> {post_id: engagement_score}

# Post engagement (Hash)
omnisocial:post:{post_id}:engagement
  likes: Number
  comments: Number
  shares: Number
  views: Number

# TTL: 2 hours for post cache, 30 minutes for hot posts
```

### 10. Search Cache
```redis
# Search results cache (List)
omnisocial:search:{query_hash} -> List of result_ids

# Popular searches (Sorted Set)
omnisocial:search:popular -> {query: count}

# User search history (List)
omnisocial:user:{user_id}:search:history -> List of queries

# TTL: 1 hour for results, 24 hours for popular
```

### 11. Analytics & Metrics
```redis
# Real-time counters (HyperLogLog)
omnisocial:metrics:unique:daily:{date} -> HLL of user_ids

# Page views (String)
omnisocial:metrics:pageviews:{page}:{date} -> count

# Active users (Bitmap)
omnisocial:metrics:active:{date} -> Bitmap of user_ids

# Event stream (Stream)
omnisocial:events:stream -> Stream of events

# TTL: 7 days for daily metrics
```

### 12. Distributed Locks
```redis
# Distributed lock for critical operations
omnisocial:lock:{resource} -> lock_holder_id

# Lock with timeout (SET NX EX)
SET omnisocial:lock:user:{user_id}:update {request_id} NX EX 30
```

### 13. Pub/Sub Channels
```redis
# Real-time notifications
omnisocial:pubsub:notifications:{user_id}

# Chat messages
omnisocial:pubsub:chat:{conversation_id}

# System events
omnisocial:pubsub:system:events

# User status updates
omnisocial:pubsub:presence:{user_id}
```

### 14. Geospatial Data
```redis
# Nearby users (Geo Set)
omnisocial:geo:users:{city} -> {user_id: coordinates}

# Nearby posts (Geo Set)
omnisocial:geo:posts:{region} -> {post_id: coordinates}

# Location-based events (Geo Set)
omnisocial:geo:events -> {event_id: coordinates}
```

### 15. Temporary Data
```redis
# Email verification codes (String)
omnisocial:verify:email:{code} -> user_email

# Phone verification codes (String)
omnisocial:verify:phone:{code} -> phone_number

# Upload sessions (Hash)
omnisocial:upload:{session_id}
  user_id: UUID
  file_count: Number
  total_size: Number
  expires_at: Timestamp

# TTL: 15 minutes for verification codes, 1 hour for uploads
```

## Redis Cluster Configuration

### Sharding Strategy
- User data: Sharded by user_id
- Content: Sharded by content_id
- Sessions: Sharded by session_id
- Use consistent hashing for distribution

### Replication
- Master-Slave configuration
- 2 replicas per master
- Automatic failover with Redis Sentinel

### Memory Management
```redis
# Max memory policy
maxmemory-policy allkeys-lru

# Memory limits
maxmemory 8gb

# Eviction settings
lazyfree-lazy-eviction yes
lazyfree-lazy-expire yes
```

### Persistence
```redis
# RDB snapshots
save 900 1     # After 900 sec if at least 1 key changed
save 300 10    # After 300 sec if at least 10 keys changed
save 60 10000  # After 60 sec if at least 10000 keys changed

# AOF (Append Only File)
appendonly yes
appendfsync everysec
```

## Performance Optimization

### Pipeline Operations
```python
# Batch operations example
pipe = redis.pipeline()
for user_id in user_ids:
    pipe.hgetall(f"omnisocial:user:{user_id}:profile")
results = pipe.execute()
```

### Lua Scripts
```lua
-- Atomic increment with limit
local current = redis.call('GET', KEYS[1])
if not current or tonumber(current) < tonumber(ARGV[1]) then
    return redis.call('INCR', KEYS[1])
else
    return nil
end
```

### Connection Pooling
```python
# Connection pool configuration
pool = redis.ConnectionPool(
    host='localhost',
    port=6379,
    max_connections=100,
    socket_keepalive=True,
    socket_keepalive_options={
        1: 1,  # TCP_KEEPIDLE
        2: 2,  # TCP_KEEPINTVL
        3: 3,  # TCP_KEEPCNT
    }
)
```

## Monitoring Keys
- Memory usage: `INFO memory`
- Slow queries: `SLOWLOG GET`
- Client connections: `CLIENT LIST`
- Key patterns: `SCAN with MATCH`
- Hit rate: `INFO stats`