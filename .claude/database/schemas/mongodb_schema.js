// OmniSocial MongoDB Schema Definitions
// Flexible document storage for content and media

// ==========================================
// POSTS COLLECTION
// ==========================================

const postSchema = {
  _id: "ObjectId",
  user_id: "UUID", // References PostgreSQL users.id
  type: "String", // 'text', 'image', 'video', 'link', 'poll', 'article'
  content: {
    text: "String",
    html: "String", // For rich text content
    mentions: ["UUID"], // User mentions
    hashtags: ["String"],
    links: [{
      url: "String",
      title: "String",
      description: "String",
      image: "String",
      domain: "String"
    }]
  },
  media: [{
    type: "String", // 'image', 'video', 'audio', 'document'
    url: "String",
    thumbnail_url: "String",
    width: "Number",
    height: "Number",
    duration: "Number", // For video/audio in seconds
    size: "Number", // File size in bytes
    mime_type: "String",
    alt_text: "String",
    metadata: "Object"
  }],
  poll: {
    question: "String",
    options: [{
      id: "String",
      text: "String",
      vote_count: "Number"
    }],
    expires_at: "Date",
    allow_multiple: "Boolean"
  },
  visibility: "String", // 'public', 'friends', 'private', 'group'
  group_id: "UUID", // If posted to a group
  server_id: "UUID", // If posted to a server
  channel_id: "UUID", // If posted to a channel
  parent_post_id: "ObjectId", // For reposts/shares
  thread_id: "ObjectId", // For threaded conversations
  location: {
    type: "Point",
    coordinates: ["Number"], // [longitude, latitude]
    place_name: "String",
    city: "String",
    country: "String"
  },
  engagement: {
    likes: "Number",
    comments: "Number",
    shares: "Number",
    views: "Number",
    saves: "Number"
  },
  tags: ["String"], // Content categorization
  language: "String",
  is_edited: "Boolean",
  edited_at: "Date",
  is_deleted: "Boolean",
  deleted_at: "Date",
  created_at: "Date",
  updated_at: "Date",
  metadata: "Object" // Flexible additional data
};

// Indexes for posts
db.posts.createIndex({ user_id: 1, created_at: -1 });
db.posts.createIndex({ created_at: -1 });
db.posts.createIndex({ "content.hashtags": 1 });
db.posts.createIndex({ "content.mentions": 1 });
db.posts.createIndex({ group_id: 1, created_at: -1 });
db.posts.createIndex({ server_id: 1, channel_id: 1, created_at: -1 });
db.posts.createIndex({ "location.coordinates": "2dsphere" });
db.posts.createIndex({ "content.text": "text", "content.html": "text" });

// ==========================================
// COMMENTS COLLECTION
// ==========================================

const commentSchema = {
  _id: "ObjectId",
  post_id: "ObjectId",
  user_id: "UUID",
  parent_comment_id: "ObjectId", // For nested comments
  content: {
    text: "String",
    mentions: ["UUID"],
    hashtags: ["String"]
  },
  media: [{
    type: "String",
    url: "String",
    thumbnail_url: "String"
  }],
  reactions: [{
    user_id: "UUID",
    type: "String", // emoji or reaction type
    created_at: "Date"
  }],
  likes: "Number",
  reply_count: "Number",
  is_edited: "Boolean",
  edited_at: "Date",
  is_deleted: "Boolean",
  deleted_at: "Date",
  created_at: "Date",
  updated_at: "Date"
};

// Indexes for comments
db.comments.createIndex({ post_id: 1, created_at: 1 });
db.comments.createIndex({ user_id: 1 });
db.comments.createIndex({ parent_comment_id: 1 });

// ==========================================
// MESSAGES COLLECTION
// ==========================================

const messageSchema = {
  _id: "ObjectId",
  conversation_id: "String", // Unique conversation identifier
  sender_id: "UUID",
  recipient_ids: ["UUID"], // For group messages
  type: "String", // 'text', 'image', 'video', 'voice', 'file', 'system'
  content: {
    text: "String",
    encrypted_text: "String" // For E2E encryption
  },
  media: [{
    type: "String",
    url: "String",
    thumbnail_url: "String",
    size: "Number",
    mime_type: "String",
    encrypted_url: "String"
  }],
  attachments: [{
    name: "String",
    url: "String",
    size: "Number",
    mime_type: "String"
  }],
  reply_to: "ObjectId", // Message being replied to
  forwarded_from: "ObjectId",
  reactions: [{
    user_id: "UUID",
    emoji: "String",
    created_at: "Date"
  }],
  read_by: [{
    user_id: "UUID",
    read_at: "Date"
  }],
  delivered_to: [{
    user_id: "UUID",
    delivered_at: "Date"
  }],
  is_edited: "Boolean",
  edited_at: "Date",
  is_deleted: "Boolean",
  deleted_at: "Date",
  deleted_for: ["UUID"], // Users who deleted this message
  expires_at: "Date", // For disappearing messages
  created_at: "Date",
  metadata: "Object"
};

// Indexes for messages
db.messages.createIndex({ conversation_id: 1, created_at: -1 });
db.messages.createIndex({ sender_id: 1 });
db.messages.createIndex({ recipient_ids: 1 });
db.messages.createIndex({ "read_by.user_id": 1 });

// ==========================================
// CONVERSATIONS COLLECTION
// ==========================================

const conversationSchema = {
  _id: "String", // conversation_id
  type: "String", // 'direct', 'group', 'channel'
  participants: ["UUID"],
  name: "String", // For group conversations
  avatar_url: "String",
  description: "String",
  created_by: "UUID",
  admins: ["UUID"],
  last_message: {
    message_id: "ObjectId",
    text: "String",
    sender_id: "UUID",
    timestamp: "Date"
  },
  message_count: "Number",
  unread_counts: {
    "user_id": "Number" // Dynamic user_id keys
  },
  pinned_messages: ["ObjectId"],
  muted_by: ["UUID"],
  archived_by: ["UUID"],
  settings: {
    disappearing_messages: "Number", // Duration in seconds
    encryption_enabled: "Boolean",
    typing_indicators: "Boolean"
  },
  created_at: "Date",
  updated_at: "Date"
};

// Indexes for conversations
db.conversations.createIndex({ participants: 1 });
db.conversations.createIndex({ "last_message.timestamp": -1 });

// ==========================================
// ARTICLES COLLECTION
// ==========================================

const articleSchema = {
  _id: "ObjectId",
  author_id: "UUID",
  title: "String",
  subtitle: "String",
  slug: "String",
  cover_image: {
    url: "String",
    alt_text: "String",
    caption: "String"
  },
  content: {
    html: "String",
    markdown: "String",
    plain_text: "String",
    reading_time: "Number", // in minutes
    word_count: "Number"
  },
  sections: [{
    id: "String",
    heading: "String",
    content: "String",
    order: "Number"
  }],
  categories: ["String"],
  tags: ["String"],
  series: {
    id: "String",
    name: "String",
    part: "Number"
  },
  seo: {
    meta_title: "String",
    meta_description: "String",
    keywords: ["String"],
    og_image: "String"
  },
  status: "String", // 'draft', 'published', 'archived'
  visibility: "String", // 'public', 'members', 'premium'
  featured: "Boolean",
  allow_comments: "Boolean",
  engagement: {
    views: "Number",
    unique_views: "Number",
    likes: "Number",
    comments: "Number",
    shares: "Number",
    saves: "Number",
    read_completion_rate: "Number"
  },
  related_articles: ["ObjectId"],
  published_at: "Date",
  scheduled_at: "Date",
  created_at: "Date",
  updated_at: "Date",
  metadata: "Object"
};

// Indexes for articles
db.articles.createIndex({ author_id: 1, status: 1 });
db.articles.createIndex({ slug: 1 }, { unique: true });
db.articles.createIndex({ published_at: -1 });
db.articles.createIndex({ categories: 1 });
db.articles.createIndex({ tags: 1 });
db.articles.createIndex({ 
  title: "text", 
  subtitle: "text", 
  "content.plain_text": "text" 
});

// ==========================================
// MEDIA COLLECTION
// ==========================================

const mediaSchema = {
  _id: "ObjectId",
  user_id: "UUID",
  type: "String", // 'image', 'video', 'audio', 'document'
  filename: "String",
  original_url: "String",
  cdn_url: "String",
  thumbnails: [{
    size: "String", // 'small', 'medium', 'large'
    url: "String",
    width: "Number",
    height: "Number"
  }],
  mime_type: "String",
  size: "Number", // bytes
  dimensions: {
    width: "Number",
    height: "Number"
  },
  duration: "Number", // For video/audio in seconds
  metadata: {
    exif: "Object", // EXIF data for images
    codec: "String", // For video/audio
    bitrate: "Number",
    framerate: "Number",
    channels: "Number" // Audio channels
  },
  processing_status: "String", // 'pending', 'processing', 'completed', 'failed'
  usage: [{
    entity_type: "String", // 'post', 'message', 'article', 'profile'
    entity_id: "String",
    used_at: "Date"
  }],
  tags: ["String"],
  alt_text: "String",
  caption: "String",
  privacy: "String", // 'public', 'private', 'friends'
  is_deleted: "Boolean",
  deleted_at: "Date",
  created_at: "Date",
  updated_at: "Date"
};

// Indexes for media
db.media.createIndex({ user_id: 1, created_at: -1 });
db.media.createIndex({ type: 1 });
db.media.createIndex({ "usage.entity_type": 1, "usage.entity_id": 1 });

// ==========================================
// ACTIVITY FEED COLLECTION
// ==========================================

const activitySchema = {
  _id: "ObjectId",
  user_id: "UUID", // User whose feed this belongs to
  actor_id: "UUID", // User who performed the action
  type: "String", // 'post', 'like', 'comment', 'share', 'follow', 'mention'
  action: "String", // 'created', 'updated', 'deleted'
  entity_type: "String", // 'post', 'comment', 'user', 'group'
  entity_id: "String",
  entity_data: "Object", // Denormalized entity data for quick access
  relevance_score: "Number", // For feed ranking
  is_read: "Boolean",
  is_seen: "Boolean",
  created_at: "Date",
  expires_at: "Date" // For temporary activities
};

// Indexes for activity feed
db.activities.createIndex({ user_id: 1, created_at: -1 });
db.activities.createIndex({ user_id: 1, is_read: 1 });
db.activities.createIndex({ expires_at: 1 }, { expireAfterSeconds: 0 });

// ==========================================
// USER PREFERENCES COLLECTION
// ==========================================

const userPreferencesSchema = {
  _id: "UUID", // user_id
  content_preferences: {
    interests: ["String"],
    blocked_keywords: ["String"],
    preferred_languages: ["String"],
    content_filters: {
      nsfw: "Boolean",
      violence: "Boolean",
      politics: "Boolean"
    }
  },
  algorithm_settings: {
    show_suggested_posts: "Boolean",
    show_trending: "Boolean",
    personalization_level: "String", // 'low', 'medium', 'high'
  },
  interaction_history: [{
    entity_type: "String",
    entity_id: "String",
    interaction_type: "String", // 'view', 'like', 'comment', 'share'
    duration: "Number", // Time spent in seconds
    timestamp: "Date"
  }],
  saved_searches: [{
    query: "String",
    filters: "Object",
    created_at: "Date"
  }],
  custom_feeds: [{
    name: "String",
    criteria: "Object",
    is_default: "Boolean"
  }],
  updated_at: "Date"
};

// Indexes for user preferences
db.user_preferences.createIndex({ _id: 1 });
db.user_preferences.createIndex({ "interaction_history.timestamp": -1 });