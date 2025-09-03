# Backup and Recovery Strategy

## Overview
Comprehensive backup and disaster recovery plan for OmniSocial's multi-database architecture.

## Backup Strategy

### Backup Types

#### Full Backups
- **Frequency**: Weekly (Sundays at 2 AM UTC)
- **Retention**: 4 weeks
- **Storage**: AWS S3 with lifecycle policies

#### Incremental Backups
- **Frequency**: Daily
- **Retention**: 7 days
- **Storage**: AWS S3 Standard

#### Continuous Backups
- **Method**: WAL archiving, Change streams
- **RPO**: < 5 minutes
- **Storage**: AWS S3 Intelligent-Tiering

### Database-Specific Backup Procedures

#### PostgreSQL Backup

##### Physical Backup with pg_basebackup
```bash
#!/bin/bash
# Full physical backup
pg_basebackup \
  -h primary.db.omnisocial.com \
  -D /backup/postgres/base \
  -Ft -z -Xs -P \
  -U backup_user

# Continuous WAL archiving
archive_command = 'test ! -f /archive/%f && cp %p /archive/%f'
archive_mode = on
wal_level = replica
```

##### Logical Backup with pg_dump
```bash
# Database dump with compression
pg_dump \
  --host=primary.db.omnisocial.com \
  --username=backup_user \
  --dbname=omnisocial \
  --format=custom \
  --compress=9 \
  --file=/backup/postgres/omnisocial_$(date +%Y%m%d).dump

# Parallel dump for large databases
pg_dump \
  --jobs=4 \
  --format=directory \
  --file=/backup/postgres/omnisocial_$(date +%Y%m%d)
```

#### MongoDB Backup

##### mongodump Backup
```bash
#!/bin/bash
# Full backup with authentication
mongodump \
  --uri="mongodb://user:pass@mongo.omnisocial.com:27017/omnisocial?authSource=admin" \
  --gzip \
  --archive=/backup/mongodb/omnisocial_$(date +%Y%m%d).gz

# Backup with oplog for point-in-time recovery
mongodump \
  --oplog \
  --out=/backup/mongodb/$(date +%Y%m%d)
```

##### MongoDB Atlas Backup (Cloud)
```javascript
// Automated cloud backup configuration
{
  "clusterName": "omnisocial-prod",
  "snapshotRetentionDays": 7,
  "dailySnapshotRetentionDays": 7,
  "weeklySnapshotRetentionWeeks": 4,
  "monthlySnapshotRetentionMonths": 12,
  "pointInTimeWindowHours": 24
}
```

#### Cassandra Backup

##### Snapshot-based Backup
```bash
#!/bin/bash
# Create snapshot
nodetool snapshot -t backup_$(date +%Y%m%d) omnisocial

# Backup script
for keyspace in $(echo "DESCRIBE KEYSPACES;" | cqlsh | xargs); do
  for table in $(echo "DESCRIBE TABLES;" | cqlsh -k $keyspace | xargs); do
    # Copy snapshots to backup location
    rsync -av /var/lib/cassandra/data/$keyspace/$table*/snapshots/backup_*/ \
      /backup/cassandra/$keyspace/$table/
  done
done
```

##### Incremental Backup
```yaml
# cassandra.yaml configuration
incremental_backups: true
snapshot_before_compaction: true
auto_snapshot: true
```

#### Neo4j Backup

##### Online Backup
```bash
#!/bin/bash
# Full backup
neo4j-admin backup \
  --backup-dir=/backup/neo4j \
  --name=omnisocial_$(date +%Y%m%d) \
  --from=neo4j.omnisocial.com:6362

# Incremental backup
neo4j-admin backup \
  --backup-dir=/backup/neo4j \
  --name=omnisocial_incremental \
  --from=neo4j.omnisocial.com:6362 \
  --incremental
```

#### Redis Backup

##### RDB Snapshots
```bash
#!/bin/bash
# Manual snapshot
redis-cli BGSAVE

# Copy snapshot to backup location
cp /var/lib/redis/dump.rdb /backup/redis/dump_$(date +%Y%m%d_%H%M%S).rdb

# Redis configuration for automatic snapshots
save 900 1
save 300 10
save 60 10000
dbfilename dump.rdb
dir /var/lib/redis/
```

##### AOF (Append Only File)
```bash
# Enable AOF
appendonly yes
appendfsync everysec
no-appendfsync-on-rewrite no
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb
```

#### Elasticsearch Backup

##### Snapshot Repository Setup
```bash
# Register S3 repository
curl -X PUT "localhost:9200/_snapshot/s3_backup" -H 'Content-Type: application/json' -d'
{
  "type": "s3",
  "settings": {
    "bucket": "omnisocial-es-backups",
    "region": "us-east-1",
    "base_path": "elasticsearch"
  }
}'
```

##### Create Snapshots
```bash
# Create snapshot
curl -X PUT "localhost:9200/_snapshot/s3_backup/snapshot_$(date +%Y%m%d)?wait_for_completion=true" -H 'Content-Type: application/json' -d'
{
  "indices": "*",
  "include_global_state": true,
  "metadata": {
    "taken_by": "automated_backup",
    "taken_because": "daily backup"
  }
}'
```

## Recovery Procedures

### Recovery Time Objectives (RTO)
- **Critical Services**: < 1 hour
- **Non-critical Services**: < 4 hours
- **Full Platform**: < 8 hours

### Recovery Point Objectives (RPO)
- **Transactional Data**: < 5 minutes
- **User Content**: < 15 minutes
- **Analytics Data**: < 1 hour

### Database-Specific Recovery

#### PostgreSQL Recovery

##### Point-in-Time Recovery (PITR)
```bash
#!/bin/bash
# Restore base backup
pg_basebackup -D /var/lib/postgresql/data_restore

# Configure recovery
cat > /var/lib/postgresql/data_restore/recovery.conf << EOF
restore_command = 'cp /archive/%f %p'
recovery_target_time = '2024-01-15 14:30:00'
recovery_target_inclusive = true
EOF

# Start PostgreSQL
pg_ctl -D /var/lib/postgresql/data_restore start
```

##### Logical Restore
```bash
# Restore from dump
pg_restore \
  --host=localhost \
  --dbname=omnisocial_restore \
  --jobs=4 \
  --verbose \
  /backup/postgres/omnisocial_20240115.dump
```

#### MongoDB Recovery

##### Restore from mongodump
```bash
# Full restore
mongorestore \
  --uri="mongodb://localhost:27017" \
  --gzip \
  --archive=/backup/mongodb/omnisocial_20240115.gz

# Point-in-time restore with oplog
mongorestore \
  --oplogReplay \
  --oplogLimit="1641913200:1" \
  --dir=/backup/mongodb/20240115
```

#### Cassandra Recovery

##### Restore from Snapshot
```bash
#!/bin/bash
# Stop Cassandra
systemctl stop cassandra

# Clear commitlog
rm -rf /var/lib/cassandra/commitlog/*

# Restore snapshot files
for keyspace in /backup/cassandra/*; do
  for table in $keyspace/*; do
    cp -r $table/* /var/lib/cassandra/data/$(basename $keyspace)/$(basename $table)/
  done
done

# Start Cassandra
systemctl start cassandra

# Repair after restore
nodetool repair -pr
```

#### Neo4j Recovery

##### Restore from Backup
```bash
#!/bin/bash
# Stop Neo4j
systemctl stop neo4j

# Restore database
neo4j-admin restore \
  --from=/backup/neo4j/omnisocial_20240115 \
  --database=neo4j \
  --force

# Start Neo4j
systemctl start neo4j
```

#### Redis Recovery

##### Restore from RDB
```bash
#!/bin/bash
# Stop Redis
systemctl stop redis

# Copy backup file
cp /backup/redis/dump_20240115_143000.rdb /var/lib/redis/dump.rdb

# Set correct permissions
chown redis:redis /var/lib/redis/dump.rdb

# Start Redis
systemctl start redis
```

#### Elasticsearch Recovery

##### Restore from Snapshot
```bash
# Close indices before restore
curl -X POST "localhost:9200/_all/_close"

# Restore snapshot
curl -X POST "localhost:9200/_snapshot/s3_backup/snapshot_20240115/_restore" -H 'Content-Type: application/json' -d'
{
  "indices": "*",
  "include_global_state": true,
  "rename_pattern": "(.+)",
  "rename_replacement": "restored_$1"
}'

# Monitor restore progress
curl -X GET "localhost:9200/_recovery?pretty"
```

## Disaster Recovery Plan

### DR Architecture

```yaml
Production:
  Region: us-east-1
  Databases:
    - PostgreSQL (Primary)
    - MongoDB (Replica Set)
    - Cassandra (Cluster)
    - Neo4j (Cluster)
    - Redis (Cluster)
    - Elasticsearch (Cluster)

DR Site:
  Region: us-west-2
  Mode: Warm Standby
  Replication: Asynchronous
  Activation: Manual/Automatic failover
```

### Failover Procedures

#### Automated Failover
```python
def automated_failover():
    """Automated failover orchestration"""
    
    # Check primary health
    if not is_primary_healthy():
        
        # Verify DR site readiness
        if is_dr_site_ready():
            
            # Stop replication
            stop_replication()
            
            # Promote DR databases
            promote_dr_databases()
            
            # Update DNS
            update_dns_to_dr()
            
            # Verify services
            verify_dr_services()
            
            # Notify team
            send_alert("Failover completed to DR site")
        else:
            send_alert("DR site not ready - manual intervention required")
```

#### Manual Failover Steps
1. **Assess Situation**
   - Determine scope of failure
   - Estimate recovery time
   - Decision: Recover or failover

2. **Pre-Failover Checks**
   - Verify DR site data freshness
   - Check replication lag
   - Ensure DR capacity

3. **Execute Failover**
   ```bash
   # Stop applications
   kubectl scale deployment --all --replicas=0
   
   # Promote DR databases
   ./scripts/promote_dr_databases.sh
   
   # Update configuration
   ./scripts/update_config_dr.sh
   
   # Start applications in DR
   kubectl scale deployment --all --replicas=3
   ```

4. **Post-Failover Validation**
   - Test critical paths
   - Verify data integrity
   - Monitor performance

### Backup Validation

#### Automated Testing
```python
def validate_backups():
    """Weekly backup validation"""
    
    for database in ['postgres', 'mongodb', 'cassandra']:
        # Restore to test environment
        restore_to_test(database)
        
        # Run integrity checks
        if not verify_data_integrity(database):
            alert_team(f"Backup validation failed for {database}")
            
        # Test queries
        if not test_critical_queries(database):
            alert_team(f"Query validation failed for {database}")
            
        # Clean up test environment
        cleanup_test_environment(database)
```

### Monitoring and Alerting

#### Backup Monitoring
```yaml
metrics:
  - backup_success_rate
  - backup_duration
  - backup_size
  - last_successful_backup
  - replication_lag

alerts:
  - name: backup_failed
    condition: backup_success == false
    severity: critical
    
  - name: backup_delayed
    condition: hours_since_last_backup > 25
    severity: warning
    
  - name: replication_lag_high
    condition: replication_lag > 300s
    severity: critical
```

### Documentation

#### Runbooks
1. **Backup Failure Response**
   - Check backup logs
   - Verify disk space
   - Test connectivity
   - Retry backup
   - Escalate if needed

2. **Recovery Procedure**
   - Identify recovery point
   - Prepare recovery environment
   - Execute recovery
   - Validate data
   - Resume operations

3. **DR Activation**
   - Declare disaster
   - Activate DR team
   - Execute failover
   - Communicate status
   - Document timeline

#### Contact Information
```yaml
On-Call:
  Primary: +1-xxx-xxx-xxxx
  Secondary: +1-xxx-xxx-xxxx
  
Escalation:
  L1: Database Team
  L2: Infrastructure Team
  L3: Engineering Manager
  L4: CTO
```

## Testing Schedule

### Monthly Tests
- Restore random backup to test environment
- Verify backup integrity
- Test backup scripts

### Quarterly Tests
- Partial DR failover test
- Recovery time measurement
- Update documentation

### Annual Tests
- Full DR simulation
- Complete platform failover
- All teams participation
- Post-mortem analysis

## Compliance and Audit

### Data Retention Policy
```yaml
User Data:
  Active: Indefinite
  Deleted: 30 days
  Backups: 90 days

Financial Data:
  Active: 7 years
  Backups: 7 years
  Audit Logs: 7 years

Analytics Data:
  Raw: 90 days
  Aggregated: 2 years
  Backups: 30 days
```

### Audit Requirements
- Backup logs retention: 1 year
- Recovery test reports: 3 years
- Access logs: 90 days
- Change logs: 1 year

### Security Measures
- Encryption at rest (AES-256)
- Encryption in transit (TLS 1.3)
- Access control (IAM roles)
- Audit logging (CloudTrail)
- Key rotation (90 days)