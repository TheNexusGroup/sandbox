# Data Consistency and Replication Strategy

## Overview
Ensuring data consistency across OmniSocial's distributed multi-database architecture.

## Consistency Models

### Strong Consistency
**Use Cases**: Financial transactions, authentication, access control
**Databases**: PostgreSQL (primary)
**Implementation**: ACID transactions, synchronous replication

### Eventual Consistency
**Use Cases**: Social feeds, view counts, analytics
**Databases**: MongoDB, Cassandra, Elasticsearch
**Implementation**: Asynchronous replication, conflict resolution

### Causal Consistency
**Use Cases**: Messaging, comments, notifications
**Databases**: MongoDB with causal consistency sessions
**Implementation**: Logical timestamps, vector clocks

## Replication Strategies

### PostgreSQL Replication

#### Streaming Replication
```sql
-- Primary configuration
wal_level = replica
max_wal_senders = 10
wal_keep_segments = 64
synchronous_commit = on
synchronous_standby_names = 'replica1,replica2'

-- Standby configuration
hot_standby = on
max_standby_streaming_delay = 30s
wal_receiver_status_interval = 10s
```

#### Logical Replication
```sql
-- Create publication on primary
CREATE PUBLICATION omnisocial_pub FOR ALL TABLES;

-- Create subscription on replica
CREATE SUBSCRIPTION omnisocial_sub
CONNECTION 'host=primary.db port=5432 dbname=omnisocial'
PUBLICATION omnisocial_pub;
```

### MongoDB Replication

#### Replica Set Configuration
```javascript
rs.initiate({
  _id: "omnisocial-rs",
  members: [
    { _id: 0, host: "mongo1:27017", priority: 2 },
    { _id: 1, host: "mongo2:27017", priority: 1 },
    { _id: 2, host: "mongo3:27017", priority: 1 },
    { _id: 3, host: "mongo4:27017", priority: 0, hidden: true }, // Analytics
    { _id: 4, host: "mongo5:27017", priority: 0, slaveDelay: 3600 } // Delayed backup
  ],
  settings: {
    chainingAllowed: true,
    heartbeatIntervalMillis: 2000,
    electionTimeoutMillis: 10000,
    catchUpTimeoutMillis: 60000
  }
});
```

#### Read Preference Strategy
```javascript
// Application read preferences
const readPreferences = {
  // Critical reads from primary
  authentication: { readPreference: 'primary' },
  
  // Recent data with some staleness tolerance
  userProfile: { 
    readPreference: 'primaryPreferred',
    maxStalenessSeconds: 90
  },
  
  // Historical data from secondaries
  analytics: { 
    readPreference: 'secondary',
    tags: [{ analytics: 'true' }]
  }
};
```

### Cassandra Replication

#### Replication Strategy
```cql
CREATE KEYSPACE omnisocial
WITH replication = {
  'class': 'NetworkTopologyStrategy',
  'us_east': 3,    -- 3 replicas in us-east
  'us_west': 2,    -- 2 replicas in us-west
  'eu_west': 2     -- 2 replicas in eu-west
}
AND durable_writes = true;
```

#### Consistency Levels
```python
from cassandra.cluster import Cluster
from cassandra import ConsistencyLevel

# Different consistency levels for different operations
consistency_levels = {
    'write_critical': ConsistencyLevel.QUORUM,
    'write_normal': ConsistencyLevel.TWO,
    'write_analytics': ConsistencyLevel.ONE,
    'read_critical': ConsistencyLevel.QUORUM,
    'read_normal': ConsistencyLevel.TWO,
    'read_analytics': ConsistencyLevel.ONE
}

# Usage example
def write_user_event(event):
    session.execute(
        """
        INSERT INTO user_events (user_id, event_timestamp, event_data)
        VALUES (?, ?, ?)
        """,
        (event.user_id, event.timestamp, event.data),
        consistency_level=consistency_levels['write_normal']
    )
```

### Neo4j Replication

#### Causal Clustering
```conf
# neo4j.conf for cluster member
dbms.mode=CORE
causal_clustering.initial_discovery_members=neo4j1:5000,neo4j2:5000,neo4j3:5000
causal_clustering.minimum_core_cluster_size_at_formation=3
causal_clustering.minimum_core_cluster_size_at_runtime=3
causal_clustering.discovery_advertised_address=neo4j1:5000
causal_clustering.transaction_advertised_address=neo4j1:6000
causal_clustering.raft_advertised_address=neo4j1:7000
```

### Redis Replication

#### Master-Replica Setup
```conf
# Replica configuration
replicaof master.redis.omnisocial.com 6379
replica-read-only yes
replica-serve-stale-data yes
repl-diskless-sync no
repl-diskless-sync-delay 5
repl-ping-replica-period 10
repl-timeout 60
```

#### Redis Sentinel for HA
```conf
# sentinel.conf
sentinel monitor omnisocial-master master.redis 6379 2
sentinel down-after-milliseconds omnisocial-master 5000
sentinel parallel-syncs omnisocial-master 1
sentinel failover-timeout omnisocial-master 60000
```

## Cross-Database Consistency

### Distributed Transactions

#### Two-Phase Commit (2PC)
```python
class DistributedTransactionManager:
    def execute_transaction(self, operations):
        transaction_id = generate_transaction_id()
        
        # Phase 1: Prepare
        prepared = []
        try:
            for db, operation in operations:
                if db.prepare(transaction_id, operation):
                    prepared.append(db)
                else:
                    raise TransactionError(f"Failed to prepare on {db}")
        
        except Exception as e:
            # Rollback prepared transactions
            for db in prepared:
                db.rollback(transaction_id)
            raise e
        
        # Phase 2: Commit
        try:
            for db in prepared:
                db.commit(transaction_id)
        except Exception as e:
            # Handle partial commits - requires manual intervention
            log_critical(f"Partial commit for transaction {transaction_id}")
            raise e
```

#### Saga Pattern
```python
class SagaOrchestrator:
    def create_user_with_profile(self, user_data, profile_data):
        saga = Saga()
        
        # Step 1: Create user in PostgreSQL
        saga.add_step(
            action=lambda: postgres.create_user(user_data),
            compensation=lambda: postgres.delete_user(user_data['id'])
        )
        
        # Step 2: Create profile in MongoDB
        saga.add_step(
            action=lambda: mongodb.create_profile(profile_data),
            compensation=lambda: mongodb.delete_profile(profile_data['id'])
        )
        
        # Step 3: Create graph node in Neo4j
        saga.add_step(
            action=lambda: neo4j.create_user_node(user_data),
            compensation=lambda: neo4j.delete_user_node(user_data['id'])
        )
        
        # Execute saga
        try:
            saga.execute()
        except SagaError as e:
            saga.compensate()  # Run compensation transactions
            raise e
```

### Event Sourcing

#### Event Store Design
```python
class EventStore:
    def __init__(self):
        self.events = []  # Would be Cassandra in production
        
    def append_event(self, event):
        event_data = {
            'id': generate_uuid(),
            'aggregate_id': event.aggregate_id,
            'event_type': event.type,
            'event_data': event.data,
            'timestamp': datetime.utcnow(),
            'version': self.get_version(event.aggregate_id) + 1
        }
        
        # Store in Cassandra for durability
        cassandra.execute("""
            INSERT INTO events (id, aggregate_id, version, event_type, event_data, timestamp)
            VALUES (?, ?, ?, ?, ?, ?)
        """, event_data.values())
        
        # Publish to Kafka for processing
        kafka.publish('events', event_data)
        
        return event_data['id']
```

#### CQRS Implementation
```python
class CommandHandler:
    """Write side - handles commands"""
    
    def create_post(self, command):
        # Validate command
        self.validate(command)
        
        # Create event
        event = PostCreatedEvent(
            post_id=command.post_id,
            user_id=command.user_id,
            content=command.content
        )
        
        # Store event
        event_store.append_event(event)
        
        # Update write model (PostgreSQL)
        postgres.insert_post(command.to_dict())
        
        # Publish for read model update
        event_bus.publish(event)

class QueryHandler:
    """Read side - handles queries"""
    
    def get_user_feed(self, user_id):
        # Query optimized read model (MongoDB)
        return mongodb.feeds.find_one({'user_id': user_id})
```

## Conflict Resolution

### Last Write Wins (LWW)
```python
def resolve_lww(conflicts):
    """Resolve conflicts using timestamp"""
    return max(conflicts, key=lambda x: x['timestamp'])
```

### Vector Clocks
```python
class VectorClock:
    def __init__(self):
        self.clock = {}
    
    def increment(self, node_id):
        self.clock[node_id] = self.clock.get(node_id, 0) + 1
    
    def merge(self, other):
        for node_id, timestamp in other.clock.items():
            self.clock[node_id] = max(
                self.clock.get(node_id, 0),
                timestamp
            )
    
    def happens_before(self, other):
        for node_id, timestamp in self.clock.items():
            if timestamp > other.clock.get(node_id, 0):
                return False
        return True
```

### CRDTs (Conflict-free Replicated Data Types)
```python
class GCounter:
    """Grow-only counter CRDT"""
    
    def __init__(self, node_id):
        self.node_id = node_id
        self.counts = {node_id: 0}
    
    def increment(self):
        self.counts[self.node_id] += 1
    
    def merge(self, other):
        for node_id, count in other.counts.items():
            self.counts[node_id] = max(
                self.counts.get(node_id, 0),
                count
            )
    
    def value(self):
        return sum(self.counts.values())
```

## Data Synchronization

### Change Data Capture (CDC)

#### PostgreSQL CDC with Debezium
```json
{
  "name": "omnisocial-connector",
  "config": {
    "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
    "database.hostname": "postgres.omnisocial.com",
    "database.port": "5432",
    "database.user": "debezium",
    "database.password": "password",
    "database.dbname": "omnisocial",
    "database.server.name": "omnisocial",
    "table.include.list": "public.users,public.posts",
    "plugin.name": "pgoutput"
  }
}
```

#### MongoDB Change Streams
```javascript
const changeStream = db.collection('posts').watch([
  { $match: { operationType: { $in: ['insert', 'update', 'delete'] } } }
]);

changeStream.on('change', async (change) => {
  switch(change.operationType) {
    case 'insert':
      await syncToElasticsearch(change.fullDocument);
      break;
    case 'update':
      await updateInElasticsearch(change.documentKey._id, change.updateDescription);
      break;
    case 'delete':
      await deleteFromElasticsearch(change.documentKey._id);
      break;
  }
});
```

### Data Pipeline

#### Apache Kafka Integration
```python
from kafka import KafkaProducer, KafkaConsumer
import json

class DataPipeline:
    def __init__(self):
        self.producer = KafkaProducer(
            bootstrap_servers=['kafka1:9092', 'kafka2:9092'],
            value_serializer=lambda v: json.dumps(v).encode('utf-8'),
            acks='all',
            retries=3
        )
        
    def publish_event(self, topic, event):
        # Add metadata
        event['timestamp'] = datetime.utcnow().isoformat()
        event['version'] = '1.0'
        
        # Send to Kafka
        future = self.producer.send(topic, event)
        
        # Wait for confirmation
        try:
            record_metadata = future.get(timeout=10)
            return record_metadata
        except KafkaError as e:
            log_error(f"Failed to publish event: {e}")
            raise
```

## Monitoring and Validation

### Consistency Monitoring
```python
class ConsistencyMonitor:
    def check_replication_lag(self):
        metrics = {}
        
        # PostgreSQL replication lag
        pg_lag = postgres.execute("""
            SELECT 
                client_addr,
                state,
                sent_lsn,
                write_lsn,
                flush_lsn,
                replay_lsn,
                write_lag,
                flush_lag,
                replay_lag
            FROM pg_stat_replication
        """)
        metrics['postgres'] = pg_lag
        
        # MongoDB replication lag
        mongo_status = mongodb.admin.command('replSetGetStatus')
        metrics['mongodb'] = {
            'lag': mongo_status['members'][0]['optimeDate'] - 
                   mongo_status['members'][1]['optimeDate']
        }
        
        # Alert if lag exceeds threshold
        for db, lag in metrics.items():
            if lag > timedelta(seconds=10):
                alert(f"High replication lag on {db}: {lag}")
        
        return metrics
```

### Data Validation
```python
def validate_cross_database_consistency():
    """Periodic consistency check across databases"""
    
    # Sample user IDs
    sample_users = postgres.execute("""
        SELECT id FROM users 
        ORDER BY RANDOM() 
        LIMIT 100
    """)
    
    inconsistencies = []
    
    for user_id in sample_users:
        # Check PostgreSQL
        pg_user = postgres.get_user(user_id)
        
        # Check MongoDB
        mongo_profile = mongodb.profiles.find_one({'user_id': user_id})
        
        # Check Neo4j
        neo4j_node = neo4j.run(
            "MATCH (u:User {id: $id}) RETURN u",
            id=user_id
        ).single()
        
        # Validate consistency
        if not all([pg_user, mongo_profile, neo4j_node]):
            inconsistencies.append({
                'user_id': user_id,
                'postgres': bool(pg_user),
                'mongodb': bool(mongo_profile),
                'neo4j': bool(neo4j_node)
            })
    
    if inconsistencies:
        alert(f"Found {len(inconsistencies)} data inconsistencies")
        repair_inconsistencies(inconsistencies)
    
    return inconsistencies
```

## Recovery from Inconsistency

### Automated Repair
```python
class ConsistencyRepair:
    def repair_missing_data(self, entity_type, entity_id):
        """Repair missing data across databases"""
        
        # Determine source of truth
        source_data = self.get_source_of_truth(entity_type, entity_id)
        
        if not source_data:
            log_error(f"No source of truth found for {entity_type}:{entity_id}")
            return False
        
        # Repair missing replicas
        repairs = []
        
        if entity_type == 'user':
            # Check and repair PostgreSQL
            if not postgres.user_exists(entity_id):
                postgres.create_user(source_data)
                repairs.append('postgres')
            
            # Check and repair MongoDB
            if not mongodb.profile_exists(entity_id):
                mongodb.create_profile(source_data)
                repairs.append('mongodb')
            
            # Check and repair Neo4j
            if not neo4j.node_exists(entity_id):
                neo4j.create_node(source_data)
                repairs.append('neo4j')
        
        log_info(f"Repaired {entity_type}:{entity_id} in {repairs}")
        return True
```

### Manual Intervention Procedures
1. **Identify Inconsistency**
   - Run consistency check
   - Review error logs
   - Check monitoring alerts

2. **Determine Root Cause**
   - Network partition
   - Replication lag
   - Application bug
   - Hardware failure

3. **Choose Resolution Strategy**
   - Automated repair
   - Manual data correction
   - Rollback to consistent state
   - Accept and document inconsistency

4. **Execute Resolution**
   - Stop writes if necessary
   - Apply fixes
   - Validate corrections
   - Resume normal operations

5. **Post-Resolution**
   - Document incident
   - Update runbooks
   - Implement prevention measures