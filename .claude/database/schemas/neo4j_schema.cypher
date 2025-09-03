// OmniSocial Neo4j Graph Database Schema
// Social connections and recommendations

// ==========================================
// NODE DEFINITIONS
// ==========================================

// User Node
CREATE CONSTRAINT user_id_unique IF NOT EXISTS
ON (u:User) ASSERT u.id IS UNIQUE;

CREATE INDEX user_username IF NOT EXISTS
FOR (u:User) ON (u.username);

CREATE INDEX user_email IF NOT EXISTS
FOR (u:User) ON (u.email);

// User properties
// (:User {
//   id: UUID,
//   username: String,
//   email: String,
//   display_name: String,
//   created_at: DateTime,
//   is_verified: Boolean,
//   follower_count: Integer,
//   following_count: Integer,
//   post_count: Integer,
//   engagement_score: Float
// })

// Content Node
CREATE CONSTRAINT content_id_unique IF NOT EXISTS
ON (c:Content) ASSERT c.id IS UNIQUE;

CREATE INDEX content_type IF NOT EXISTS
FOR (c:Content) ON (c.type);

CREATE INDEX content_created_at IF NOT EXISTS
FOR (c:Content) ON (c.created_at);

// Content properties
// (:Content {
//   id: UUID,
//   type: String, // 'post', 'article', 'video'
//   title: String,
//   created_at: DateTime,
//   engagement_score: Float,
//   view_count: Integer,
//   like_count: Integer
// })

// Group Node
CREATE CONSTRAINT group_id_unique IF NOT EXISTS
ON (g:Group) ASSERT g.id IS UNIQUE;

CREATE INDEX group_category IF NOT EXISTS
FOR (g:Group) ON (g.category);

// Group properties
// (:Group {
//   id: UUID,
//   name: String,
//   category: String,
//   member_count: Integer,
//   created_at: DateTime,
//   is_private: Boolean
// })

// Company Node
CREATE CONSTRAINT company_id_unique IF NOT EXISTS
ON (c:Company) ASSERT c.id IS UNIQUE;

CREATE INDEX company_industry IF NOT EXISTS
FOR (c:Company) ON (c.industry);

// Company properties
// (:Company {
//   id: UUID,
//   name: String,
//   industry: String,
//   size: String,
//   location: String,
//   is_verified: Boolean
// })

// Skill Node
CREATE CONSTRAINT skill_name_unique IF NOT EXISTS
ON (s:Skill) ASSERT s.name IS UNIQUE;

// Skill properties
// (:Skill {
//   name: String,
//   category: String,
//   demand_level: String
// })

// Interest Node
CREATE CONSTRAINT interest_name_unique IF NOT EXISTS
ON (i:Interest) ASSERT i.name IS UNIQUE;

// Interest properties
// (:Interest {
//   name: String,
//   category: String,
//   popularity: Float
// })

// Location Node
CREATE CONSTRAINT location_id_unique IF NOT EXISTS
ON (l:Location) ASSERT l.id IS UNIQUE;

CREATE INDEX location_city IF NOT EXISTS
FOR (l:Location) ON (l.city);

// Location properties
// (:Location {
//   id: String,
//   city: String,
//   state: String,
//   country: String,
//   coordinates: Point
// })

// Hashtag Node
CREATE CONSTRAINT hashtag_name_unique IF NOT EXISTS
ON (h:Hashtag) ASSERT h.name IS UNIQUE;

// Hashtag properties
// (:Hashtag {
//   name: String,
//   usage_count: Integer,
//   trending_score: Float
// })

// Job Node
CREATE CONSTRAINT job_id_unique IF NOT EXISTS
ON (j:Job) ASSERT j.id IS UNIQUE;

CREATE INDEX job_title IF NOT EXISTS
FOR (j:Job) ON (j.title);

// Job properties
// (:Job {
//   id: UUID,
//   title: String,
//   experience_level: String,
//   employment_type: String,
//   created_at: DateTime,
//   is_active: Boolean
// })

// ==========================================
// RELATIONSHIP DEFINITIONS
// ==========================================

// Social Relationships
// User follows another user
// (:User)-[:FOLLOWS {since: DateTime, notifications: Boolean}]->(:User)

// User is friends with another user (bidirectional)
// (:User)-[:FRIENDS_WITH {since: DateTime, closeness: Float}]->(:User)

// User blocks another user
// (:User)-[:BLOCKS {since: DateTime}]->(:User)

// Content Relationships
// User creates content
// (:User)-[:CREATED {at: DateTime}]->(:Content)

// User likes content
// (:User)-[:LIKES {at: DateTime, reaction_type: String}]->(:Content)

// User comments on content
// (:User)-[:COMMENTED_ON {at: DateTime, comment_id: UUID}]->(:Content)

// User shares content
// (:User)-[:SHARED {at: DateTime, platform: String}]->(:Content)

// User views content
// (:User)-[:VIEWED {at: DateTime, duration: Integer, completion: Float}]->(:Content)

// User saves content
// (:User)-[:SAVED {at: DateTime, collection: String}]->(:Content)

// Content mentions user
// (:Content)-[:MENTIONS]->(:User)

// Content uses hashtag
// (:Content)-[:TAGGED_WITH]->(:Hashtag)

// Group Relationships
// User is member of group
// (:User)-[:MEMBER_OF {since: DateTime, role: String}]->(:Group)

// User manages group
// (:User)-[:MANAGES {since: DateTime}]->(:Group)

// Content posted in group
// (:Content)-[:POSTED_IN]->(:Group)

// Professional Relationships
// User works at company
// (:User)-[:WORKS_AT {since: DateTime, position: String, is_current: Boolean}]->(:Company)

// User worked at company
// (:User)-[:WORKED_AT {from: DateTime, to: DateTime, position: String}]->(:Company)

// User has skill
// (:User)-[:HAS_SKILL {level: String, years: Integer, endorsed_count: Integer}]->(:Skill)

// User endorses another user's skill
// (:User)-[:ENDORSES {at: DateTime}]->(:User)-[:HAS_SKILL]->(:Skill)

// User interested in topic
// (:User)-[:INTERESTED_IN {level: Float, since: DateTime}]->(:Interest)

// Job Relationships
// Company posts job
// (:Company)-[:POSTED {at: DateTime}]->(:Job)

// Job requires skill
// (:Job)-[:REQUIRES {level: String, is_mandatory: Boolean}]->(:Skill)

// User applies to job
// (:User)-[:APPLIED_TO {at: DateTime, status: String}]->(:Job)

// User refers another user to job
// (:User)-[:REFERRED {at: DateTime}]->(:User)-[:TO]->(:Job)

// Location Relationships
// User lives in location
// (:User)-[:LIVES_IN {since: DateTime}]->(:Location)

// Company located in
// (:Company)-[:LOCATED_IN]->(:Location)

// Job located in
// (:Job)-[:LOCATED_IN {remote_allowed: Boolean}]->(:Location)

// Content created in location
// (:Content)-[:CREATED_IN]->(:Location)

// ==========================================
// RECOMMENDATION QUERIES
// ==========================================

// Friend suggestions based on mutual friends
MATCH (user:User {id: $userId})-[:FRIENDS_WITH]->(friend:User)-[:FRIENDS_WITH]->(suggested:User)
WHERE NOT (user)-[:FRIENDS_WITH]-(suggested) 
  AND NOT (user)-[:BLOCKS]-(suggested)
  AND user <> suggested
WITH suggested, COUNT(DISTINCT friend) as mutual_friends
ORDER BY mutual_friends DESC
LIMIT 10
RETURN suggested, mutual_friends;

// Content recommendations based on interests
MATCH (user:User {id: $userId})-[:INTERESTED_IN]->(interest:Interest)<-[:TAGGED_WITH]-(content:Content)
WHERE NOT (user)-[:VIEWED]->(content)
  AND content.created_at > datetime() - duration('P7D')
WITH content, COUNT(DISTINCT interest) as relevance_score
ORDER BY relevance_score DESC, content.engagement_score DESC
LIMIT 20
RETURN content, relevance_score;

// Job recommendations based on skills
MATCH (user:User {id: $userId})-[:HAS_SKILL]->(skill:Skill)<-[:REQUIRES]-(job:Job)
WHERE job.is_active = true
  AND NOT (user)-[:APPLIED_TO]->(job)
WITH job, COUNT(DISTINCT skill) as skill_match
MATCH (job)-[:REQUIRES]->(required:Skill)
WITH job, skill_match, COUNT(required) as total_required
WHERE skill_match >= total_required * 0.5
ORDER BY skill_match DESC, job.created_at DESC
LIMIT 15
RETURN job, skill_match, total_required;

// People you may know from same company
MATCH (user:User {id: $userId})-[:WORKS_AT]->(company:Company)<-[:WORKS_AT]-(colleague:User)
WHERE NOT (user)-[:FRIENDS_WITH]-(colleague)
  AND NOT (user)-[:BLOCKS]-(colleague)
  AND user <> colleague
OPTIONAL MATCH (user)-[:FRIENDS_WITH]-(mutual:User)-[:FRIENDS_WITH]-(colleague)
WITH colleague, company, COUNT(DISTINCT mutual) as mutual_connections
ORDER BY mutual_connections DESC, colleague.engagement_score DESC
LIMIT 10
RETURN colleague, company, mutual_connections;

// Similar groups based on membership
MATCH (user:User {id: $userId})-[:MEMBER_OF]->(group:Group)
MATCH (group)<-[:MEMBER_OF]-(other:User)-[:MEMBER_OF]->(suggested:Group)
WHERE NOT (user)-[:MEMBER_OF]->(suggested)
  AND suggested.is_private = false
WITH suggested, COUNT(DISTINCT other) as common_members
ORDER BY common_members DESC
LIMIT 10
RETURN suggested, common_members;

// ==========================================
// ANALYTICS QUERIES
// ==========================================

// Calculate user influence score
MATCH (user:User {id: $userId})
OPTIONAL MATCH (user)<-[:FOLLOWS]-(follower:User)
OPTIONAL MATCH (user)-[:CREATED]->(content:Content)
OPTIONAL MATCH (content)<-[:LIKES]-(liker:User)
OPTIONAL MATCH (content)<-[:SHARED]-(sharer:User)
WITH user,
     COUNT(DISTINCT follower) as followers,
     COUNT(DISTINCT content) as posts,
     COUNT(DISTINCT liker) as total_likes,
     COUNT(DISTINCT sharer) as total_shares
RETURN user.id,
       followers,
       posts,
       total_likes,
       total_shares,
       (followers * 1.0 + total_likes * 0.5 + total_shares * 2.0) / (posts + 1) as influence_score;

// Find trending hashtags in network
MATCH (user:User {id: $userId})-[:FOLLOWS*0..2]->(network:User)
MATCH (network)-[:CREATED]->(content:Content)-[:TAGGED_WITH]->(hashtag:Hashtag)
WHERE content.created_at > datetime() - duration('P1D')
WITH hashtag, COUNT(DISTINCT content) as usage_count
ORDER BY usage_count DESC
LIMIT 10
RETURN hashtag.name, usage_count;

// Identify community clusters
CALL gds.louvain.stream('social-graph', {
  nodeLabels: ['User'],
  relationshipTypes: ['FRIENDS_WITH', 'FOLLOWS'],
  includeIntermediateCommunities: false
})
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS user, communityId
RETURN communityId, 
       COUNT(user) as community_size,
       COLLECT(user.username)[0..5] as sample_users
ORDER BY community_size DESC;

// ==========================================
// MAINTENANCE PROCEDURES
// ==========================================

// Update engagement scores
CALL apoc.periodic.iterate(
  "MATCH (c:Content) WHERE c.updated_at < datetime() - duration('PT1H') RETURN c",
  "MATCH (c)<-[l:LIKES]-(), (c)<-[s:SHARED]-(), (c)<-[v:VIEWED]-()
   WITH c, COUNT(DISTINCT l) as likes, COUNT(DISTINCT s) as shares, COUNT(DISTINCT v) as views
   SET c.engagement_score = (likes * 1.0 + shares * 2.0 + views * 0.1) / (duration.inDays(c.created_at, datetime()) + 1),
       c.like_count = likes,
       c.share_count = shares,
       c.view_count = views,
       c.updated_at = datetime()",
  {batchSize: 1000, parallel: true}
);

// Clean up old view relationships
CALL apoc.periodic.iterate(
  "MATCH ()-[v:VIEWED]->() WHERE v.at < datetime() - duration('P30D') RETURN v",
  "DELETE v",
  {batchSize: 10000, parallel: false}
);

// Update user follower counts
CALL apoc.periodic.iterate(
  "MATCH (u:User) RETURN u",
  "MATCH (u)<-[:FOLLOWS]-(follower)
   WITH u, COUNT(follower) as count
   SET u.follower_count = count",
  {batchSize: 1000, parallel: true}
);