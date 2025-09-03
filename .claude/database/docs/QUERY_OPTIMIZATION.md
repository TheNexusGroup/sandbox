# Query Optimization Guide

## Overview
Comprehensive query optimization strategies for OmniSocial's multi-database architecture.

## PostgreSQL Optimization

### Index Strategies

#### B-Tree Indexes (Default)
```sql
-- Single column index
CREATE INDEX idx_users_email ON users(email);

-- Multi-column index (column order matters!)
CREATE INDEX idx_posts_user_created ON posts(user_id, created_at DESC);

-- Partial index (filtered)
CREATE INDEX idx_active_users ON users(status) 
WHERE status = 'active';

-- Expression index
CREATE INDEX idx_users_lower_email ON users(LOWER(email));
```

#### GIN Indexes (Arrays & JSONB)
```sql
-- For JSONB columns
CREATE INDEX idx_users_metadata ON users USING GIN(metadata);

-- For array columns
CREATE INDEX idx_posts_tags ON posts USING GIN(tags);

-- For full-text search
CREATE INDEX idx_posts_search ON posts USING GIN(to_tsvector('english', content));
```

#### BRIN Indexes (Large Tables)
```sql
-- For time-series data
CREATE INDEX idx_events_created ON events USING BRIN(created_at);
```

### Query Patterns

#### Efficient Pagination
```sql
-- Bad: OFFSET pagination
SELECT * FROM posts ORDER BY created_at DESC LIMIT 10 OFFSET 1000;

-- Good: Keyset pagination
SELECT * FROM posts 
WHERE created_at < '2024-01-01 00:00:00'
ORDER BY created_at DESC 
LIMIT 10;

-- Better: Cursor-based pagination
SELECT * FROM posts 
WHERE (created_at, id) < ('2024-01-01 00:00:00', 'last-uuid')
ORDER BY created_at DESC, id DESC
LIMIT 10;
```

#### Join Optimization
```sql
-- Use EXISTS instead of IN for large datasets
-- Bad:
SELECT * FROM users 
WHERE id IN (SELECT user_id FROM posts WHERE created_at > NOW() - INTERVAL '1 day');

-- Good:
SELECT * FROM users u
WHERE EXISTS (
    SELECT 1 FROM posts p 
    WHERE p.user_id = u.id 
    AND p.created_at > NOW() - INTERVAL '1 day'
);
```

#### Window Functions
```sql
-- Efficient ranking
WITH ranked_posts AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY created_at DESC) as rn
    FROM posts
)
SELECT * FROM ranked_posts WHERE rn <= 5;
```

### Common Table Expressions (CTEs)
```sql
-- Hierarchical data query
WITH RECURSIVE group_hierarchy AS (
    -- Base case
    SELECT id, name, parent_id, 0 as level
    FROM groups
    WHERE parent_id IS NULL
    
    UNION ALL
    
    -- Recursive case
    SELECT g.id, g.name, g.parent_id, gh.level + 1
    FROM groups g
    JOIN group_hierarchy gh ON g.parent_id = gh.id
)
SELECT * FROM group_hierarchy ORDER BY level, name;
```

### Query Analysis

#### EXPLAIN ANALYZE
```sql
EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) 
SELECT u.*, COUNT(p.id) as post_count
FROM users u
LEFT JOIN posts p ON u.id = p.user_id
WHERE u.created_at > '2024-01-01'
GROUP BY u.id;
```

#### Finding Slow Queries
```sql
-- Enable query logging
ALTER SYSTEM SET log_min_duration_statement = 1000; -- Log queries > 1s

-- Query pg_stat_statements
SELECT 
    query,
    calls,
    mean_exec_time,
    total_exec_time,
    min_exec_time,
    max_exec_time
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;
```

## MongoDB Optimization

### Index Strategies

#### Compound Indexes
```javascript
// Order matters for compound indexes
db.posts.createIndex({ user_id: 1, created_at: -1 });

// Text search index
db.posts.createIndex({ 
    "content.text": "text", 
    "content.html": "text" 
});

// 2dsphere index for geospatial
db.posts.createIndex({ "location.coordinates": "2dsphere" });

// Multikey index for arrays
db.posts.createIndex({ "tags": 1 });
```

#### Index Intersection
```javascript
// MongoDB can use multiple indexes
db.posts.createIndex({ user_id: 1 });
db.posts.createIndex({ status: 1 });

// Query uses both indexes
db.posts.find({ 
    user_id: "user123", 
    status: "published" 
});
```

### Aggregation Pipeline Optimization

#### Pipeline Order Matters
```javascript
// Bad: Filter after unwind
db.posts.aggregate([
    { $unwind: "$comments" },
    { $match: { "comments.user_id": userId } }
]);

// Good: Filter before unwind
db.posts.aggregate([
    { $match: { "comments.user_id": userId } },
    { $unwind: "$comments" },
    { $match: { "comments.user_id": userId } }
]);
```

#### Use $project Early
```javascript
db.posts.aggregate([
    // Reduce document size early
    { $project: { 
        user_id: 1, 
        title: 1, 
        created_at: 1 
    }},
    { $match: { created_at: { $gte: lastWeek } } },
    { $group: { 
        _id: "$user_id", 
        count: { $sum: 1 } 
    }}
]);
```

#### Leverage Indexes in Aggregation
```javascript
// Ensure $match uses indexes
db.posts.aggregate([
    { $match: { 
        user_id: userId,  // Uses index
        created_at: { $gte: lastMonth }  // Uses index
    }},
    { $sort: { created_at: -1 } },  // Uses index
    { $limit: 100 }
]);
```

### Query Patterns

#### Projection to Reduce Data Transfer
```javascript
// Only fetch needed fields
db.users.find(
    { status: "active" },
    { 
        username: 1, 
        email: 1, 
        avatar_url: 1,
        _id: 0 
    }
);
```

#### Batch Operations
```javascript
// Bulk write for better performance
const bulk = db.posts.initializeUnorderedBulkOp();

posts.forEach(post => {
    bulk.insert(post);
});

bulk.execute();
```

## Cassandra Optimization

### Data Modeling for Queries

#### Design Tables for Queries
```cql
-- Bad: Generic table requiring filtering
CREATE TABLE events (
    id UUID PRIMARY KEY,
    user_id UUID,
    event_type text,
    timestamp timestamp
);

-- Good: Query-specific table
CREATE TABLE user_events_by_day (
    user_id UUID,
    event_date date,
    event_timestamp timestamp,
    event_id UUID,
    event_type text,
    PRIMARY KEY ((user_id, event_date), event_timestamp, event_id)
) WITH CLUSTERING ORDER BY (event_timestamp DESC);
```

#### Denormalization
```cql
-- Denormalize for read performance
CREATE TABLE user_timeline (
    user_id UUID,
    post_timestamp timestamp,
    post_id UUID,
    -- Denormalized post data
    author_username text,
    author_avatar text,
    content_preview text,
    like_count int,
    comment_count int,
    PRIMARY KEY (user_id, post_timestamp, post_id)
) WITH CLUSTERING ORDER BY (post_timestamp DESC);
```

### Query Patterns

#### Efficient Time-Series Queries
```cql
-- Partition by time bucket
SELECT * FROM user_events_by_day
WHERE user_id = ? 
  AND event_date = '2024-01-15'
  AND event_timestamp > '2024-01-15 12:00:00'
LIMIT 100;
```

#### Avoid ALLOW FILTERING
```cql
-- Never do this in production
SELECT * FROM events 
WHERE event_type = 'click' 
ALLOW FILTERING;

-- Instead, create a materialized view or secondary table
CREATE MATERIALIZED VIEW events_by_type AS
    SELECT * FROM events
    WHERE event_type IS NOT NULL
    PRIMARY KEY (event_type, timestamp, id);
```

## Neo4j Optimization

### Cypher Query Optimization

#### Use Parameters
```cypher
// Bad: Inline values
MATCH (u:User {id: '123'}) RETURN u;

// Good: Parameterized
MATCH (u:User {id: $userId}) RETURN u;
```

#### Efficient Path Queries
```cypher
// Limit path length
MATCH path = (u:User {id: $userId})-[:FRIENDS_WITH*1..2]-(friend:User)
WHERE u <> friend
RETURN DISTINCT friend;

// Use relationship hints
MATCH (u:User {id: $userId})-[:FOLLOWS]->(following:User)
USING INDEX u:User(id)
RETURN following;
```

#### Profile Queries
```cypher
PROFILE
MATCH (u:User)-[:CREATED]->(p:Post)
WHERE p.created_at > datetime() - duration('P7D')
RETURN u.username, COUNT(p) as post_count
ORDER BY post_count DESC
LIMIT 10;
```

## Redis Optimization

### Key Design
```redis
# Use consistent naming patterns
omnisocial:user:{user_id}:profile
omnisocial:post:{post_id}:cache

# Avoid large keys
# Bad: omnisocial:user:verylonguseridhash:profile:settings:preferences
# Good: om:u:{id}:prof
```

### Pipeline Commands
```python
# Bad: Individual commands
for user_id in user_ids:
    redis.hgetall(f"user:{user_id}:profile")

# Good: Pipeline
pipe = redis.pipeline()
for user_id in user_ids:
    pipe.hgetall(f"user:{user_id}:profile")
results = pipe.execute()
```

### Lua Scripts for Atomicity
```lua
-- Atomic rate limiting
local key = KEYS[1]
local limit = tonumber(ARGV[1])
local window = tonumber(ARGV[2])
local current = redis.call('GET', key)

if current and tonumber(current) >= limit then
    return 0
else
    redis.call('INCR', key)
    if current == false then
        redis.call('EXPIRE', key, window)
    end
    return 1
end
```

## Elasticsearch Optimization

### Query Optimization

#### Filter vs Query Context
```json
{
  "query": {
    "bool": {
      "must": [
        { "match": { "content": "search terms" } }
      ],
      "filter": [
        { "term": { "status": "published" } },
        { "range": { "created_at": { "gte": "2024-01-01" } } }
      ]
    }
  }
}
```

#### Source Filtering
```json
{
  "query": { "match_all": {} },
  "_source": ["title", "author", "created_at"],
  "size": 100
}
```

#### Scroll API for Large Results
```python
# Initial request
response = es.search(
    index="posts",
    scroll="2m",
    size=1000,
    body={"query": {"match_all": {}}}
)

scroll_id = response['_scroll_id']
hits = response['hits']['hits']

# Subsequent requests
while hits:
    response = es.scroll(scroll_id=scroll_id, scroll="2m")
    hits = response['hits']['hits']
    # Process hits
```

## Cross-Database Query Optimization

### Federated Queries
```python
async def get_user_feed(user_id):
    # Parallel queries to different databases
    tasks = [
        get_user_profile(user_id),  # PostgreSQL
        get_recent_posts(user_id),  # MongoDB
        get_timeline_events(user_id),  # Cassandra
        get_recommendations(user_id)  # Neo4j
    ]
    
    results = await asyncio.gather(*tasks)
    return merge_results(results)
```

### Caching Strategy
```python
def get_user_data(user_id):
    # Check L1 cache (Redis)
    cached = redis.get(f"user:{user_id}")
    if cached:
        return json.loads(cached)
    
    # Check L2 cache (Application cache)
    if user_id in app_cache:
        return app_cache[user_id]
    
    # Fetch from database
    user = postgres.get_user(user_id)
    
    # Update caches
    redis.setex(f"user:{user_id}", 3600, json.dumps(user))
    app_cache[user_id] = user
    
    return user
```

## Query Performance Monitoring

### Key Metrics
- Query response time (p50, p95, p99)
- Query throughput (QPS)
- Cache hit ratio
- Index usage rate
- Slow query count

### Tools
- PostgreSQL: pg_stat_statements, pgBadger
- MongoDB: MongoDB Profiler, MongoDB Compass
- Cassandra: nodetool, DataStax OpsCenter
- Neo4j: Neo4j Browser, Neo4j Monitoring
- Redis: Redis Monitor, RedisInsight
- Elasticsearch: Kibana, Elasticsearch Profiler

### Performance Testing
```python
def benchmark_query():
    import timeit
    
    def test_query():
        return db.execute("""
            SELECT u.*, COUNT(p.id) as post_count
            FROM users u
            LEFT JOIN posts p ON u.id = p.user_id
            GROUP BY u.id
            LIMIT 100
        """)
    
    times = timeit.repeat(test_query, repeat=100, number=1)
    print(f"Average: {sum(times)/len(times):.3f}s")
    print(f"Min: {min(times):.3f}s")
    print(f"Max: {max(times):.3f}s")
```