# OmniSocial Database Architecture

## Overview
Comprehensive database architecture for the OmniSocial platform, designed to handle billions of users with high availability, scalability, and performance.

## Architecture Components

### 1. PostgreSQL (Relational Data)
- **Purpose**: Core transactional data, user accounts, authentication
- **Schema**: [postgresql_schema.sql](./schemas/postgresql_schema.sql)
- **Use Cases**:
  - User management and authentication
  - Professional profiles and work history
  - Job postings and applications
  - Groups and organizations
  - Financial transactions

### 2. MongoDB (Document Store)
- **Purpose**: Flexible content storage, media metadata
- **Schema**: [mongodb_schema.js](./schemas/mongodb_schema.js)
- **Use Cases**:
  - Posts and articles
  - Comments and reactions
  - Messages and conversations
  - Media metadata
  - User preferences

### 3. Cassandra (Time-Series Data)
- **Purpose**: Analytics, events, time-series data
- **Schema**: [cassandra_schema.cql](./schemas/cassandra_schema.cql)
- **Use Cases**:
  - User activity events
  - Analytics and metrics
  - Message history
  - Trending content
  - Audit trails

### 4. Neo4j (Graph Database)
- **Purpose**: Social connections, recommendations
- **Schema**: [neo4j_schema.cypher](./schemas/neo4j_schema.cypher)
- **Use Cases**:
  - Social graph (friends, followers)
  - Content recommendations
  - Professional networks
  - Skill endorsements
  - Path-based queries

### 5. Redis (Cache & Real-time)
- **Purpose**: Caching, sessions, real-time features
- **Schema**: [redis_schema.md](./schemas/redis_schema.md)
- **Use Cases**:
  - Session management
  - Real-time presence
  - Feed caching
  - Rate limiting
  - Pub/Sub messaging

### 6. Elasticsearch (Search)
- **Purpose**: Full-text search, analytics
- **Schema**: [elasticsearch_schema.json](./schemas/elasticsearch_schema.json)
- **Use Cases**:
  - Content search
  - User discovery
  - Job search
  - Log aggregation
  - Analytics dashboards

## Key Features

### Scalability
- **Horizontal Scaling**: All databases support clustering
- **Sharding Strategy**: User-based, time-based, and geographic
- **Load Balancing**: Read replicas and query routing
- **Auto-scaling**: Based on metrics and demand

### High Availability
- **Multi-region Deployment**: Active-active and active-passive
- **Replication**: Master-slave and multi-master
- **Failover**: Automatic with <1 minute RTO
- **Backup**: Continuous with <5 minute RPO

### Performance
- **Caching**: Multi-level (L1: Application, L2: Redis, L3: CDN)
- **Indexing**: Optimized for common query patterns
- **Query Optimization**: Monitored and tuned regularly
- **Connection Pooling**: Efficient resource utilization

### Data Consistency
- **Strong Consistency**: Financial and authentication data
- **Eventual Consistency**: Social feeds and analytics
- **Conflict Resolution**: CRDTs and vector clocks
- **Transaction Support**: Distributed transactions with saga pattern

## Database Selection Matrix

| Use Case | Primary DB | Secondary DB | Cache |
|----------|------------|--------------|-------|
| User Profile | PostgreSQL | MongoDB | Redis |
| Social Feed | MongoDB | Cassandra | Redis |
| Messaging | MongoDB | Cassandra | Redis |
| Search | Elasticsearch | - | Redis |
| Analytics | Cassandra | Elasticsearch | - |
| Recommendations | Neo4j | MongoDB | Redis |
| Real-time | Redis | - | - |

## Data Flow Architecture

```
User Request
     ↓
API Gateway
     ↓
Application Layer
     ↓
Cache Check (Redis)
     ↓ (cache miss)
Database Query
     ├── PostgreSQL (transactional)
     ├── MongoDB (content)
     ├── Cassandra (time-series)
     ├── Neo4j (graph)
     └── Elasticsearch (search)
     ↓
Response Assembly
     ↓
Cache Update
     ↓
User Response
```

## Deployment Configuration

### Development Environment
```yaml
PostgreSQL: 1 instance (2 CPU, 4GB RAM)
MongoDB: 1 replica set (3 nodes)
Cassandra: 1 node
Neo4j: 1 instance
Redis: 1 instance
Elasticsearch: 1 node
```

### Production Environment
```yaml
PostgreSQL: 
  - Primary: 1 (16 CPU, 64GB RAM)
  - Replicas: 2 per region
  
MongoDB:
  - Replica Sets: 5 nodes per region
  - Shards: 3 shards
  
Cassandra:
  - Nodes: 9 (3 per datacenter)
  - Replication Factor: 3
  
Neo4j:
  - Core Servers: 3
  - Read Replicas: 2
  
Redis:
  - Cluster: 6 nodes (3 masters, 3 slaves)
  
Elasticsearch:
  - Master Nodes: 3
  - Data Nodes: 5
  - Coordinating Nodes: 2
```

## Monitoring and Observability

### Key Metrics
- Query latency (p50, p95, p99)
- Throughput (queries/second)
- Connection pool utilization
- Replication lag
- Cache hit ratio
- Storage utilization

### Monitoring Stack
- **Metrics**: Prometheus + Grafana
- **Logs**: ELK Stack (Elasticsearch, Logstash, Kibana)
- **Traces**: Jaeger
- **Alerts**: PagerDuty

## Security Measures

### Encryption
- **At Rest**: AES-256 for all databases
- **In Transit**: TLS 1.3 for all connections
- **Key Management**: AWS KMS / HashiCorp Vault

### Access Control
- **Authentication**: Certificate-based for services
- **Authorization**: Role-based access control (RBAC)
- **Network**: VPC isolation, security groups
- **Audit**: All access logged and monitored

### Compliance
- **GDPR**: Data privacy and right to deletion
- **SOC 2**: Security controls and procedures
- **HIPAA**: Healthcare data protection (if applicable)
- **PCI DSS**: Payment card data security

## Documentation

### Core Documents
- [Database Architecture](./DATABASE_ARCHITECTURE.md) - Overall design and strategy
- [Migration Strategy](./docs/MIGRATION_STRATEGY.md) - Schema evolution and data migration
- [Query Optimization](./docs/QUERY_OPTIMIZATION.md) - Performance tuning guide
- [Backup & Recovery](./docs/BACKUP_RECOVERY.md) - Disaster recovery procedures
- [Data Consistency](./docs/DATA_CONSISTENCY.md) - Replication and consistency patterns

### Schema Files
- [PostgreSQL Schema](./schemas/postgresql_schema.sql)
- [MongoDB Schema](./schemas/mongodb_schema.js)
- [Cassandra Schema](./schemas/cassandra_schema.cql)
- [Neo4j Schema](./schemas/neo4j_schema.cypher)
- [Redis Schema](./schemas/redis_schema.md)
- [Elasticsearch Schema](./schemas/elasticsearch_schema.json)

## Quick Start

### Prerequisites
```bash
# Install Docker and Docker Compose
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
```

### Local Development Setup
```bash
# Clone repository
git clone https://github.com/omnisocial/platform.git
cd platform

# Start databases
docker-compose -f docker/databases.yml up -d

# Run migrations
./scripts/migrate-all.sh

# Seed test data
./scripts/seed-data.sh
```

### Connection Examples

#### PostgreSQL
```python
import psycopg2

conn = psycopg2.connect(
    host="localhost",
    database="omnisocial",
    user="postgres",
    password="password"
)
```

#### MongoDB
```python
from pymongo import MongoClient

client = MongoClient('mongodb://localhost:27017/')
db = client.omnisocial
```

#### Redis
```python
import redis

r = redis.Redis(
    host='localhost',
    port=6379,
    decode_responses=True
)
```

## Team Contacts

### Database Team
- **Lead**: Database Architect
- **On-call**: database-oncall@omnisocial.com
- **Slack**: #database-team

### Infrastructure Team
- **Lead**: DevOps Lead
- **On-call**: infra-oncall@omnisocial.com
- **Slack**: #infrastructure

## Contributing

1. Create feature branch
2. Make changes with tests
3. Update documentation
4. Submit pull request
5. Get review from database team
6. Merge after approval

## License

Copyright © 2024 OmniSocial. All rights reserved.