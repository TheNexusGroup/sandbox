-- OmniSocial Cassandra Schema
-- Time-series data and analytics

-- Create keyspace
CREATE KEYSPACE IF NOT EXISTS omnisocial
WITH REPLICATION = {
  'class': 'NetworkTopologyStrategy',
  'datacenter1': 3,
  'datacenter2': 3
}
AND DURABLE_WRITES = true;

USE omnisocial;

-- ==========================================
-- USER ACTIVITY EVENTS
-- ==========================================

CREATE TABLE IF NOT EXISTS user_events (
    user_id UUID,
    event_date date,
    event_timestamp timestamp,
    event_id UUID,
    event_type text, -- 'page_view', 'click', 'scroll', 'interaction'
    session_id UUID,
    page_url text,
    referrer_url text,
    element_id text,
    element_type text,
    action text,
    duration_ms int,
    device_type text,
    browser text,
    os text,
    ip_address inet,
    location_country text,
    location_city text,
    metadata map<text, text>,
    PRIMARY KEY ((user_id, event_date), event_timestamp, event_id)
) WITH CLUSTERING ORDER BY (event_timestamp DESC, event_id ASC)
  AND default_time_to_live = 7776000 -- 90 days
  AND gc_grace_seconds = 864000
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'DAYS',
                    'compaction_window_size': 1};

-- Index for querying by session
CREATE INDEX IF NOT EXISTS idx_user_events_session 
ON user_events (session_id);

-- ==========================================
-- CONTENT ANALYTICS
-- ==========================================

CREATE TABLE IF NOT EXISTS content_analytics (
    content_id UUID,
    content_type text, -- 'post', 'article', 'video'
    time_bucket timestamp, -- Hourly buckets
    views counter,
    unique_views counter,
    likes counter,
    comments counter,
    shares counter,
    saves counter,
    avg_view_duration double,
    completion_rate double,
    engagement_rate double,
    PRIMARY KEY ((content_id, content_type), time_bucket)
) WITH CLUSTERING ORDER BY (time_bucket DESC)
  AND default_time_to_live = 15552000 -- 180 days
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'HOURS',
                    'compaction_window_size': 24};

-- ==========================================
-- REAL-TIME METRICS
-- ==========================================

CREATE TABLE IF NOT EXISTS realtime_metrics (
    metric_type text, -- 'active_users', 'posts_created', 'messages_sent'
    time_bucket timestamp, -- Minute buckets
    value counter,
    dimensions map<text, text>,
    PRIMARY KEY (metric_type, time_bucket)
) WITH CLUSTERING ORDER BY (time_bucket DESC)
  AND default_time_to_live = 86400 -- 1 day
  AND gc_grace_seconds = 3600;

-- ==========================================
-- USER TIMELINE
-- ==========================================

CREATE TABLE IF NOT EXISTS user_timeline (
    user_id UUID,
    timeline_date date,
    post_timestamp timestamp,
    post_id UUID,
    author_id UUID,
    post_type text,
    content_preview text,
    media_urls list<text>,
    engagement_score double,
    is_repost boolean,
    original_post_id UUID,
    metadata map<text, text>,
    PRIMARY KEY ((user_id, timeline_date), post_timestamp, post_id)
) WITH CLUSTERING ORDER BY (post_timestamp DESC, post_id ASC)
  AND default_time_to_live = 2592000 -- 30 days
  AND caching = {'keys': 'ALL', 'rows_per_partition': 100};

-- ==========================================
-- MESSAGE HISTORY
-- ==========================================

CREATE TABLE IF NOT EXISTS message_history (
    conversation_id text,
    message_date date,
    message_timestamp timestamp,
    message_id UUID,
    sender_id UUID,
    message_type text,
    content text,
    media_urls list<text>,
    is_deleted boolean,
    is_edited boolean,
    reactions map<UUID, text>, -- user_id -> reaction
    PRIMARY KEY ((conversation_id, message_date), message_timestamp, message_id)
) WITH CLUSTERING ORDER BY (message_timestamp DESC, message_id ASC)
  AND default_time_to_live = 7776000 -- 90 days
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'DAYS',
                    'compaction_window_size': 7};

-- ==========================================
-- NOTIFICATION QUEUE
-- ==========================================

CREATE TABLE IF NOT EXISTS notification_queue (
    user_id UUID,
    notification_timestamp timestamp,
    notification_id UUID,
    type text,
    priority int,
    title text,
    message text,
    entity_type text,
    entity_id UUID,
    sender_id UUID,
    is_read boolean,
    is_delivered boolean,
    delivery_channels set<text>,
    metadata map<text, text>,
    PRIMARY KEY (user_id, notification_timestamp, notification_id)
) WITH CLUSTERING ORDER BY (notification_timestamp DESC, notification_id ASC)
  AND default_time_to_live = 604800 -- 7 days
  AND caching = {'keys': 'ALL', 'rows_per_partition': 50};

-- ==========================================
-- TRENDING CONTENT
-- ==========================================

CREATE TABLE IF NOT EXISTS trending_content (
    time_window text, -- 'hour', 'day', 'week'
    category text,
    rank int,
    content_id UUID,
    content_type text,
    score double,
    title text,
    author_id UUID,
    thumbnail_url text,
    engagement_metrics map<text, bigint>,
    tags set<text>,
    created_at timestamp,
    PRIMARY KEY ((time_window, category), rank, content_id)
) WITH CLUSTERING ORDER BY (rank ASC, content_id ASC)
  AND default_time_to_live = 259200 -- 3 days
  AND caching = {'keys': 'ALL', 'rows_per_partition': 100};

-- ==========================================
-- USER SESSIONS
-- ==========================================

CREATE TABLE IF NOT EXISTS user_sessions (
    user_id UUID,
    session_id UUID,
    session_start timestamp,
    session_end timestamp,
    duration_seconds int,
    page_views int,
    interactions int,
    device_type text,
    browser text,
    os text,
    ip_address inet,
    location_country text,
    location_city text,
    referrer text,
    exit_page text,
    events list<frozen<tuple<timestamp, text, text>>>, -- timestamp, event_type, details
    PRIMARY KEY (user_id, session_start, session_id)
) WITH CLUSTERING ORDER BY (session_start DESC, session_id ASC)
  AND default_time_to_live = 2592000 -- 30 days
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'DAYS',
                    'compaction_window_size': 1};

-- ==========================================
-- HASHTAG ANALYTICS
-- ==========================================

CREATE TABLE IF NOT EXISTS hashtag_analytics (
    hashtag text,
    time_bucket timestamp, -- Hourly buckets
    usage_count counter,
    unique_users counter,
    reach counter,
    engagement counter,
    top_posts list<UUID>,
    related_hashtags map<text, int>,
    PRIMARY KEY (hashtag, time_bucket)
) WITH CLUSTERING ORDER BY (time_bucket DESC)
  AND default_time_to_live = 604800 -- 7 days
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'HOURS',
                    'compaction_window_size': 6};

-- ==========================================
-- FEED GENERATION CACHE
-- ==========================================

CREATE TABLE IF NOT EXISTS feed_cache (
    user_id UUID,
    feed_type text, -- 'home', 'trending', 'following'
    generated_at timestamp,
    post_ids list<UUID>,
    scores list<double>,
    next_page_token text,
    filters map<text, text>,
    PRIMARY KEY ((user_id, feed_type), generated_at)
) WITH CLUSTERING ORDER BY (generated_at DESC)
  AND default_time_to_live = 3600 -- 1 hour
  AND caching = {'keys': 'ALL', 'rows_per_partition': 10};

-- ==========================================
-- USER ENGAGEMENT SCORES
-- ==========================================

CREATE TABLE IF NOT EXISTS user_engagement (
    user_id UUID,
    period text, -- 'daily', 'weekly', 'monthly'
    period_start date,
    posts_created int,
    posts_liked int,
    posts_shared int,
    comments_made int,
    messages_sent int,
    profile_views int,
    followers_gained int,
    following_added int,
    total_time_spent int, -- seconds
    engagement_score double,
    activity_breakdown map<text, int>,
    PRIMARY KEY ((user_id, period), period_start)
) WITH CLUSTERING ORDER BY (period_start DESC)
  AND default_time_to_live = 7776000 -- 90 days
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'DAYS',
                    'compaction_window_size': 7};

-- ==========================================
-- SYSTEM METRICS
-- ==========================================

CREATE TABLE IF NOT EXISTS system_metrics (
    metric_name text,
    timestamp timestamp,
    value double,
    unit text,
    node text,
    service text,
    tags map<text, text>,
    PRIMARY KEY (metric_name, timestamp)
) WITH CLUSTERING ORDER BY (timestamp DESC)
  AND default_time_to_live = 86400 -- 1 day
  AND gc_grace_seconds = 3600;

-- ==========================================
-- AUDIT TRAIL
-- ==========================================

CREATE TABLE IF NOT EXISTS audit_trail (
    entity_type text,
    entity_id UUID,
    event_timestamp timestamp,
    event_id UUID,
    user_id UUID,
    action text,
    old_values text, -- JSON string
    new_values text, -- JSON string
    ip_address inet,
    user_agent text,
    metadata map<text, text>,
    PRIMARY KEY ((entity_type, entity_id), event_timestamp, event_id)
) WITH CLUSTERING ORDER BY (event_timestamp DESC, event_id ASC)
  AND default_time_to_live = 31536000 -- 365 days
  AND compaction = {'class': 'TimeWindowCompactionStrategy',
                    'compaction_window_unit': 'DAYS',
                    'compaction_window_size': 30};