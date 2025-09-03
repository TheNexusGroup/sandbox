# Database Migration Strategy

## Overview
Comprehensive migration strategy for OmniSocial platform database evolution.

## Migration Principles
1. **Zero Downtime**: All migrations must support rolling deployments
2. **Reversibility**: Every migration must have a rollback plan
3. **Data Integrity**: Maintain consistency during migration
4. **Performance**: Minimize impact on production systems
5. **Auditability**: Track all changes and migrations

## Migration Tools

### PostgreSQL Migrations
Using Flyway for version control:
```sql
-- V1__Initial_schema.sql
-- V2__Add_user_preferences.sql
-- V3__Create_indexes.sql
```

### MongoDB Migrations
Using migrate-mongo:
```javascript
module.exports = {
  async up(db, client) {
    // Migration logic
  },
  async down(db, client) {
    // Rollback logic
  }
};
```

## Migration Patterns

### 1. Expand and Contract Pattern
For schema changes without downtime:

```sql
-- Phase 1: Expand (Add new column)
ALTER TABLE users ADD COLUMN display_name VARCHAR(100);

-- Phase 2: Migrate data
UPDATE users SET display_name = COALESCE(first_name || ' ' || last_name, username);

-- Phase 3: Contract (Remove old columns after code deployment)
ALTER TABLE users DROP COLUMN first_name, DROP COLUMN last_name;
```

### 2. Dual Write Pattern
For migrating between databases:

```python
def save_user(user_data):
    # Write to old system
    old_db.save(user_data)
    
    # Write to new system
    try:
        new_db.save(transform(user_data))
    except Exception as e:
        log_error(e)
        # Continue with old system
```

### 3. Blue-Green Deployment
For major schema changes:

1. Create new schema (Green)
2. Migrate data to new schema
3. Switch traffic to new schema
4. Keep old schema (Blue) as fallback
5. Remove old schema after validation

### 4. Shadow Reading
For validating new data model:

```python
def get_user(user_id):
    # Primary read from old system
    user = old_db.get_user(user_id)
    
    # Shadow read from new system
    async_validate(new_db.get_user(user_id), user)
    
    return user
```

## Data Migration Strategies

### 1. Batch Migration
For large datasets:

```python
def migrate_users_batch():
    batch_size = 1000
    last_id = None
    
    while True:
        users = fetch_batch(last_id, batch_size)
        if not users:
            break
            
        for user in users:
            migrate_user(user)
            
        last_id = users[-1].id
        time.sleep(0.1)  # Rate limiting
```

### 2. Stream Migration
For real-time data:

```python
def stream_migrate():
    # Set up change data capture
    stream = database.watch_changes()
    
    for change in stream:
        if change.operation == 'insert':
            replicate_to_new_db(change.document)
        elif change.operation == 'update':
            update_in_new_db(change.document)
```

### 3. Lazy Migration
Migrate on access:

```python
def get_user_profile(user_id):
    profile = new_db.get_profile(user_id)
    
    if not profile:
        # Migrate from old system
        old_profile = old_db.get_profile(user_id)
        profile = migrate_profile(old_profile)
        new_db.save_profile(profile)
    
    return profile
```

## Cross-Database Migration

### PostgreSQL to MongoDB
For flexible content:

```python
def migrate_posts_to_mongodb():
    """Migrate posts from PostgreSQL to MongoDB"""
    
    query = """
        SELECT p.*, 
               array_agg(DISTINCT t.tag) as tags,
               array_agg(DISTINCT m.user_id) as mentions
        FROM posts p
        LEFT JOIN post_tags t ON p.id = t.post_id
        LEFT JOIN post_mentions m ON p.id = m.post_id
        GROUP BY p.id
    """
    
    for row in postgres.execute(query):
        document = {
            '_id': str(row['id']),
            'user_id': str(row['user_id']),
            'content': {
                'text': row['content'],
                'hashtags': extract_hashtags(row['content']),
                'mentions': row['mentions'] or []
            },
            'tags': row['tags'] or [],
            'created_at': row['created_at'],
            'engagement': {
                'likes': row['like_count'],
                'comments': row['comment_count'],
                'shares': row['share_count']
            }
        }
        mongodb.posts.insert_one(document)
```

### MongoDB to Cassandra
For time-series data:

```python
def migrate_analytics_to_cassandra():
    """Migrate analytics from MongoDB to Cassandra"""
    
    pipeline = [
        {'$match': {'type': 'page_view'}},
        {'$sort': {'timestamp': 1}}
    ]
    
    for event in mongodb.events.aggregate(pipeline):
        cassandra.execute("""
            INSERT INTO user_events 
            (user_id, event_date, event_timestamp, event_id, event_type, page_url)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (
            event['user_id'],
            event['timestamp'].date(),
            event['timestamp'],
            event['_id'],
            event['type'],
            event['page']
        ))
```

## Version Management

### Schema Versioning
```sql
CREATE TABLE schema_versions (
    version INTEGER PRIMARY KEY,
    description TEXT,
    script_name VARCHAR(255),
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    applied_by VARCHAR(100),
    execution_time INTEGER,
    success BOOLEAN
);
```

### Compatibility Matrix
| Application Version | PostgreSQL Schema | MongoDB Schema | Redis Schema |
|-------------------|------------------|----------------|--------------|
| v1.0.0            | v1-v5            | v1-v3          | v1           |
| v1.1.0            | v6-v10           | v4-v6          | v2           |
| v2.0.0            | v11+             | v7+            | v3+          |

## Migration Checklist

### Pre-Migration
- [ ] Backup all databases
- [ ] Test migration in staging
- [ ] Prepare rollback scripts
- [ ] Notify stakeholders
- [ ] Set up monitoring
- [ ] Document current state

### During Migration
- [ ] Enable maintenance mode (if needed)
- [ ] Run migration scripts
- [ ] Validate data integrity
- [ ] Monitor performance
- [ ] Check error logs
- [ ] Test critical paths

### Post-Migration
- [ ] Verify all data migrated
- [ ] Update documentation
- [ ] Remove temporary tables
- [ ] Clean up old data
- [ ] Monitor for issues
- [ ] Conduct post-mortem

## Rollback Procedures

### Immediate Rollback
```sql
-- PostgreSQL
BEGIN;
-- Migration changes
SAVEPOINT before_risky_change;
-- Risky operation
-- If error:
ROLLBACK TO SAVEPOINT before_risky_change;
ROLLBACK;
```

### Point-in-Time Recovery
```bash
# PostgreSQL PITR
pg_restore --dbname=omnisocial --create --jobs=4 backup_file.dump

# MongoDB PITR
mongorestore --oplogReplay --oplogLimit "timestamp" dump/
```

## Data Validation

### Checksum Validation
```python
def validate_migration():
    # Count validation
    old_count = old_db.count()
    new_count = new_db.count()
    assert old_count == new_count
    
    # Sample data validation
    sample_ids = random.sample(all_ids, min(1000, len(all_ids)))
    for id in sample_ids:
        old_record = old_db.get(id)
        new_record = new_db.get(id)
        assert records_match(old_record, new_record)
```

### Continuous Validation
```python
def continuous_validation():
    while migration_in_progress:
        # Random sampling
        record = random_record()
        
        # Compare old vs new
        old_data = old_system.get(record.id)
        new_data = new_system.get(record.id)
        
        if not data_matches(old_data, new_data):
            alert_team(record.id, old_data, new_data)
        
        time.sleep(1)
```

## Performance Considerations

### Index Management
```sql
-- Drop indexes before bulk insert
DROP INDEX idx_users_email;

-- Bulk insert data
COPY users FROM '/data/users.csv' CSV;

-- Recreate indexes
CREATE INDEX CONCURRENTLY idx_users_email ON users(email);
```

### Batch Processing
```python
def optimized_migration():
    # Disable auto-commit
    connection.autocommit = False
    
    # Batch inserts
    batch = []
    for record in source_data:
        batch.append(transform(record))
        
        if len(batch) >= 1000:
            bulk_insert(batch)
            connection.commit()
            batch = []
    
    # Final batch
    if batch:
        bulk_insert(batch)
        connection.commit()
```

## Monitoring During Migration

### Key Metrics
- Migration progress (%)
- Records per second
- Error rate
- Database CPU/Memory
- Replication lag
- Query latency

### Alerting Rules
```yaml
alerts:
  - name: migration_slow
    condition: migration_rate < 100 records/sec
    severity: warning
    
  - name: migration_errors
    condition: error_rate > 0.1%
    severity: critical
    
  - name: database_overload
    condition: cpu_usage > 80%
    severity: warning
```

## Common Pitfalls and Solutions

### Problem: Lock Contention
**Solution**: Use online schema changes
```sql
-- PostgreSQL
ALTER TABLE users ADD COLUMN new_field VARCHAR(100);
-- Performed without locking entire table
```

### Problem: Data Type Mismatches
**Solution**: Explicit type casting
```sql
ALTER TABLE users 
ALTER COLUMN age TYPE INTEGER 
USING age::integer;
```

### Problem: Foreign Key Violations
**Solution**: Deferred constraint checking
```sql
SET CONSTRAINTS ALL DEFERRED;
-- Perform migration
COMMIT; -- Constraints checked here
```

### Problem: Out of Disk Space
**Solution**: Incremental migration with cleanup
```python
def migrate_with_cleanup():
    for batch in get_batches():
        migrate_batch(batch)
        cleanup_processed_data(batch)
        vacuum_database()  # Reclaim space
```