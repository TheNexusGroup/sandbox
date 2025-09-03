# Real-time Technologies Research for OmniSocial Platform

## Research Overview
Comprehensive analysis of real-time communication technologies for building a social media platform supporting instant messaging, live streaming, WebRTC video calls, presence systems, and real-time notifications for millions of concurrent users.

## Core Requirements Analysis
- **Massive Concurrency**: 10M+ concurrent WebSocket connections
- **Sub-second Latency**: <100ms message delivery globally
- **Multi-Protocol Support**: WebSockets, WebRTC, Server-Sent Events
- **Horizontal Scaling**: Auto-scaling based on connection load
- **Global Distribution**: Multi-region deployment with data consistency
- **High Availability**: 99.99% uptime with automatic failover
- **Rich Features**: Typing indicators, presence, voice/video calls, screen sharing

## 1. WebSocket Technologies

### Node.js + Socket.io ✅ **STRONGLY RECOMMENDED**

#### Production-Ready WebSocket Server:
```javascript
const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const Redis = require('redis');
const cluster = require('cluster');
const numCPUs = require('os').cpus().length;

if (cluster.isMaster) {
    console.log(`Master ${process.pid} is running`);
    
    // Fork workers
    for (let i = 0; i < numCPUs; i++) {
        cluster.fork();
    }
    
    cluster.on('exit', (worker, code, signal) => {
        console.log(`Worker ${worker.process.pid} died`);
        cluster.fork(); // Restart failed workers
    });
} else {
    class ScalableWebSocketServer {
        constructor() {
            this.app = express();
            this.server = http.createServer(this.app);
            this.io = socketIo(this.server, {
                cors: {
                    origin: process.env.ALLOWED_ORIGINS?.split(',') || ["http://localhost:3000"],
                    credentials: true
                },
                transports: ['websocket', 'polling'],
                allowEIO3: true
            });
            
            // Redis clients for pub/sub and data storage
            this.pubClient = Redis.createClient({
                host: process.env.REDIS_HOST,
                port: process.env.REDIS_PORT,
                password: process.env.REDIS_PASSWORD
            });
            
            this.subClient = this.pubClient.duplicate();
            
            // Configure Socket.io with Redis adapter
            const redisAdapter = require('socket.io-redis');
            this.io.adapter(redisAdapter({ 
                pubClient: this.pubClient, 
                subClient: this.subClient 
            }));
            
            this.setupMiddleware();
            this.setupEventHandlers();
            this.setupRoomManagement();
        }
        
        setupMiddleware() {
            // Authentication middleware
            this.io.use(async (socket, next) => {
                try {
                    const token = socket.handshake.auth.token || 
                                socket.handshake.headers.authorization?.replace('Bearer ', '');
                    
                    if (!token) {
                        return next(new Error('Authentication token required'));
                    }
                    
                    const user = await this.verifyToken(token);
                    socket.userId = user.id;
                    socket.userData = user;
                    
                    console.log(`User ${user.id} connected from ${socket.handshake.address}`);
                    next();
                } catch (error) {
                    next(new Error('Authentication failed'));
                }
            });
            
            // Rate limiting middleware
            this.io.use((socket, next) => {
                socket.rateLimitMap = new Map();
                next();
            });
        }
        
        setupEventHandlers() {
            this.io.on('connection', (socket) => {
                this.handleConnection(socket);
            });
        }
        
        handleConnection(socket) {
            const userId = socket.userId;
            
            // Store connection mapping
            this.storeUserConnection(userId, socket.id);
            
            // Join user to their personal room
            socket.join(`user:${userId}`);
            
            // Update user presence
            this.updateUserPresence(userId, 'online', {
                lastSeen: Date.now(),
                socketId: socket.id,
                platform: socket.handshake.headers['user-agent']
            });
            
            // Handle different message types
            socket.on('join_room', (data) => this.handleJoinRoom(socket, data));
            socket.on('leave_room', (data) => this.handleLeaveRoom(socket, data));
            socket.on('send_message', (data) => this.handleSendMessage(socket, data));
            socket.on('typing_start', (data) => this.handleTypingStart(socket, data));
            socket.on('typing_stop', (data) => this.handleTypingStop(socket, data));
            socket.on('voice_call_offer', (data) => this.handleVoiceCallOffer(socket, data));
            socket.on('voice_call_answer', (data) => this.handleVoiceCallAnswer(socket, data));
            socket.on('ice_candidate', (data) => this.handleIceCandidate(socket, data));
            
            // Handle disconnection
            socket.on('disconnect', (reason) => {
                console.log(`User ${userId} disconnected: ${reason}`);
                this.handleDisconnection(socket, reason);
            });
        }
        
        async handleSendMessage(socket, data) {
            try {
                // Rate limiting check
                if (!this.checkRateLimit(socket, 'message', 10, 60000)) { // 10 messages per minute
                    socket.emit('error', { type: 'RATE_LIMIT', message: 'Too many messages' });
                    return;
                }
                
                const { roomId, content, messageType = 'text', replyTo = null } = data;
                
                // Validate input
                if (!roomId || !content || content.length > 2000) {
                    socket.emit('error', { type: 'INVALID_INPUT', message: 'Invalid message data' });
                    return;
                }
                
                // Check if user is in room
                const isMember = await this.isUserInRoom(socket.userId, roomId);
                if (!isMember) {
                    socket.emit('error', { type: 'FORBIDDEN', message: 'Not a room member' });
                    return;
                }
                
                // Create message object
                const message = {
                    id: this.generateMessageId(),
                    roomId,
                    userId: socket.userId,
                    content,
                    messageType,
                    replyTo,
                    timestamp: Date.now(),
                    edited: false,
                    reactions: {}
                };
                
                // Store message in database
                await this.storeMessage(message);
                
                // Broadcast to room members
                socket.to(roomId).emit('new_message', message);
                socket.emit('message_sent', { messageId: message.id, timestamp: message.timestamp });
                
                // Send push notifications to offline users
                await this.sendPushNotifications(roomId, message);
                
            } catch (error) {
                console.error('Error handling message:', error);
                socket.emit('error', { type: 'SERVER_ERROR', message: 'Failed to send message' });
            }
        }
        
        async handleJoinRoom(socket, data) {
            const { roomId } = data;
            
            try {
                // Validate room access
                const canJoin = await this.canUserJoinRoom(socket.userId, roomId);
                if (!canJoin) {
                    socket.emit('error', { type: 'FORBIDDEN', message: 'Cannot join room' });
                    return;
                }
                
                // Join socket room
                socket.join(roomId);
                
                // Update room membership
                await this.addUserToRoom(socket.userId, roomId);
                
                // Load recent messages
                const recentMessages = await this.getRecentMessages(roomId, 50);
                socket.emit('room_joined', {
                    roomId,
                    messages: recentMessages,
                    members: await this.getRoomMembers(roomId)
                });
                
                // Notify other room members
                socket.to(roomId).emit('user_joined_room', {
                    userId: socket.userId,
                    userData: socket.userData,
                    timestamp: Date.now()
                });
                
            } catch (error) {
                console.error('Error joining room:', error);
                socket.emit('error', { type: 'SERVER_ERROR', message: 'Failed to join room' });
            }
        }
        
        handleTypingStart(socket, data) {
            const { roomId } = data;
            
            // Rate limit typing indicators
            if (!this.checkRateLimit(socket, 'typing', 5, 10000)) return;
            
            socket.to(roomId).emit('user_typing', {
                userId: socket.userId,
                roomId,
                isTyping: true
            });
            
            // Auto-stop typing after 3 seconds
            setTimeout(() => {
                socket.to(roomId).emit('user_typing', {
                    userId: socket.userId,
                    roomId,
                    isTyping: false
                });
            }, 3000);
        }
        
        async updateUserPresence(userId, status, metadata = {}) {
            const presenceData = {
                userId,
                status, // online, away, busy, offline
                lastSeen: Date.now(),
                ...metadata
            };
            
            // Store in Redis with TTL
            await this.pubClient.setex(
                `presence:${userId}`,
                300, // 5 minutes TTL
                JSON.stringify(presenceData)
            );
            
            // Broadcast presence update to user's friends
            const friends = await this.getUserFriends(userId);
            for (const friendId of friends) {
                this.io.to(`user:${friendId}`).emit('presence_update', {
                    userId,
                    status,
                    lastSeen: presenceData.lastSeen
                });
            }
        }
        
        checkRateLimit(socket, action, limit, windowMs) {
            const key = `${socket.userId}:${action}`;
            const now = Date.now();
            
            if (!socket.rateLimitMap.has(key)) {
                socket.rateLimitMap.set(key, { count: 1, resetTime: now + windowMs });
                return true;
            }
            
            const rateLimitData = socket.rateLimitMap.get(key);
            
            if (now > rateLimitData.resetTime) {
                rateLimitData.count = 1;
                rateLimitData.resetTime = now + windowMs;
                return true;
            }
            
            if (rateLimitData.count >= limit) {
                return false;
            }
            
            rateLimitData.count++;
            return true;
        }
        
        start() {
            const port = process.env.PORT || 3001;
            this.server.listen(port, () => {
                console.log(`Worker ${process.pid} listening on port ${port}`);
            });
        }
    }
    
    const server = new ScalableWebSocketServer();
    server.start();
}
```

## 2. WebRTC Implementation

### Comprehensive WebRTC Signaling Server:
```javascript
class WebRTCSignalingServer {
    constructor(io) {
        this.io = io;
        this.activeCalls = new Map(); // callId -> call data
        this.userCalls = new Map();   // userId -> callId
        this.setupSignalingHandlers();
    }
    
    setupSignalingHandlers() {
        this.io.on('connection', (socket) => {
            // Voice/Video call signaling
            socket.on('call_initiate', (data) => this.handleCallInitiate(socket, data));
            socket.on('call_accept', (data) => this.handleCallAccept(socket, data));
            socket.on('call_reject', (data) => this.handleCallReject(socket, data));
            socket.on('call_end', (data) => this.handleCallEnd(socket, data));
            socket.on('webrtc_offer', (data) => this.handleWebRTCOffer(socket, data));
            socket.on('webrtc_answer', (data) => this.handleWebRTCAnswer(socket, data));
            socket.on('ice_candidate', (data) => this.handleICECandidate(socket, data));
            socket.on('screen_share_start', (data) => this.handleScreenShareStart(socket, data));
            socket.on('screen_share_stop', (data) => this.handleScreenShareStop(socket, data));
        });
    }
    
    async handleCallInitiate(socket, data) {
        try {
            const { targetUserId, callType, roomId = null } = data; // callType: 'audio', 'video', 'group'
            const callId = this.generateCallId();
            
            // Check if target user is available
            if (callType !== 'group' && this.userCalls.has(targetUserId)) {
                socket.emit('call_failed', { reason: 'USER_BUSY', targetUserId });
                return;
            }
            
            // Create call object
            const callData = {
                callId,
                initiatorId: socket.userId,
                targetUserId: callType === 'group' ? null : targetUserId,
                callType,
                roomId,
                status: 'ringing',
                startTime: Date.now(),
                participants: callType === 'group' ? [] : [socket.userId],
                mediaConstraints: {
                    audio: true,
                    video: callType === 'video'
                }
            };
            
            this.activeCalls.set(callId, callData);
            this.userCalls.set(socket.userId, callId);
            
            if (callType === 'group' && roomId) {
                // Group call in room
                socket.to(roomId).emit('group_call_invitation', {
                    callId,
                    initiatorId: socket.userId,
                    callType,
                    roomId
                });
            } else {
                // Direct call
                this.userCalls.set(targetUserId, callId);
                this.io.to(`user:${targetUserId}`).emit('incoming_call', {
                    callId,
                    callerId: socket.userId,
                    callerData: socket.userData,
                    callType
                });
            }
            
            socket.emit('call_initiated', { callId, status: 'ringing' });
            
            // Auto-cancel call after 30 seconds
            setTimeout(() => {
                if (this.activeCalls.has(callId) && 
                    this.activeCalls.get(callId).status === 'ringing') {
                    this.handleCallTimeout(callId);
                }
            }, 30000);
            
        } catch (error) {
            console.error('Error initiating call:', error);
            socket.emit('call_failed', { reason: 'SERVER_ERROR' });
        }
    }
    
    async handleCallAccept(socket, data) {
        const { callId } = data;
        const callData = this.activeCalls.get(callId);
        
        if (!callData || callData.status !== 'ringing') {
            socket.emit('call_error', { message: 'Invalid call' });
            return;
        }
        
        // Update call status
        callData.status = 'connecting';
        callData.participants.push(socket.userId);
        
        // Notify initiator
        this.io.to(`user:${callData.initiatorId}`).emit('call_accepted', {
            callId,
            acceptedBy: socket.userId
        });
        
        socket.emit('call_connecting', { callId });
    }
    
    handleWebRTCOffer(socket, data) {
        const { callId, offer, targetUserId } = data;
        const callData = this.activeCalls.get(callId);
        
        if (!callData) {
            socket.emit('call_error', { message: 'Invalid call' });
            return;
        }
        
        // Forward offer to target user
        this.io.to(`user:${targetUserId}`).emit('webrtc_offer', {
            callId,
            offer,
            fromUserId: socket.userId
        });
    }
    
    handleWebRTCAnswer(socket, data) {
        const { callId, answer, targetUserId } = data;
        const callData = this.activeCalls.get(callId);
        
        if (!callData) {
            socket.emit('call_error', { message: 'Invalid call' });
            return;
        }
        
        // Update call status to active
        callData.status = 'active';
        callData.connectedTime = Date.now();
        
        // Forward answer back to initiator
        this.io.to(`user:${targetUserId}`).emit('webrtc_answer', {
            callId,
            answer,
            fromUserId: socket.userId
        });
        
        // Notify both parties call is connected
        [callData.initiatorId, socket.userId].forEach(userId => {
            this.io.to(`user:${userId}`).emit('call_connected', {
                callId,
                connectedTime: callData.connectedTime
            });
        });
    }
    
    handleICECandidate(socket, data) {
        const { callId, candidate, targetUserId } = data;
        
        // Forward ICE candidate to target peer
        this.io.to(`user:${targetUserId}`).emit('ice_candidate', {
            callId,
            candidate,
            fromUserId: socket.userId
        });
    }
    
    async handleScreenShareStart(socket, data) {
        const { callId, streamId } = data;
        const callData = this.activeCalls.get(callId);
        
        if (!callData) return;
        
        // Notify other participants about screen share
        callData.participants.forEach(userId => {
            if (userId !== socket.userId) {
                this.io.to(`user:${userId}`).emit('screen_share_started', {
                    callId,
                    userId: socket.userId,
                    streamId
                });
            }
        });
        
        // Store screen share info
        callData.screenShare = {
            userId: socket.userId,
            streamId,
            startTime: Date.now()
        };
    }
    
    handleCallEnd(socket, data) {
        const { callId } = data;
        const callData = this.activeCalls.get(callId);
        
        if (!callData) return;
        
        // Calculate call duration
        const duration = callData.connectedTime ? 
            Date.now() - callData.connectedTime : 0;
        
        // Notify all participants
        callData.participants.forEach(userId => {
            this.io.to(`user:${userId}`).emit('call_ended', {
                callId,
                endedBy: socket.userId,
                duration
            });
            
            // Clean up user call mapping
            this.userCalls.delete(userId);
        });
        
        // Store call record for analytics
        this.storeCallRecord(callData, duration);
        
        // Clean up call data
        this.activeCalls.delete(callId);
    }
    
    generateCallId() {
        return `call_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    }
}
```

## 3. Message Queue Systems

### Apache Kafka Implementation for Real-time Events:
```javascript
const { Kafka, logLevel } = require('kafkajs');

class RealTimeEventProcessor {
    constructor() {
        this.kafka = Kafka({
            clientId: 'omnisocial-realtime',
            brokers: process.env.KAFKA_BROKERS?.split(',') || ['localhost:9092'],
            logLevel: logLevel.INFO,
            retry: {
                initialRetryTime: 100,
                retries: 8
            }
        });
        
        this.producer = this.kafka.producer({
            maxInFlightRequests: 1,
            idempotent: true,
            transactionTimeout: 30000
        });
        
        this.consumer = this.kafka.consumer({
            groupId: 'realtime-processor',
            sessionTimeout: 30000,
            heartbeatInterval: 3000
        });
        
        this.topics = {
            USER_EVENTS: 'user-events',
            MESSAGE_EVENTS: 'message-events', 
            PRESENCE_EVENTS: 'presence-events',
            NOTIFICATION_EVENTS: 'notification-events',
            CALL_EVENTS: 'call-events'
        };
    }
    
    async initialize() {
        await this.producer.connect();
        await this.consumer.connect();
        
        // Subscribe to topics
        await this.consumer.subscribe({
            topics: Object.values(this.topics),
            fromBeginning: false
        });
        
        // Start consuming
        await this.consumer.run({
            eachMessage: async ({ topic, partition, message }) => {
                await this.processMessage(topic, message);
            }
        });
    }
    
    async publishEvent(topic, event) {
        try {
            const message = {
                key: event.userId || event.id,
                value: JSON.stringify({
                    ...event,
                    timestamp: Date.now(),
                    source: 'realtime-service'
                }),
                headers: {
                    eventType: event.type,
                    version: '1.0'
                }
            };
            
            await this.producer.send({
                topic,
                messages: [message]
            });
            
        } catch (error) {
            console.error('Error publishing event:', error);
        }
    }
    
    async processMessage(topic, message) {
        try {
            const event = JSON.parse(message.value.toString());
            
            switch (topic) {
                case this.topics.USER_EVENTS:
                    await this.handleUserEvent(event);
                    break;
                case this.topics.MESSAGE_EVENTS:
                    await this.handleMessageEvent(event);
                    break;
                case this.topics.PRESENCE_EVENTS:
                    await this.handlePresenceEvent(event);
                    break;
                case this.topics.NOTIFICATION_EVENTS:
                    await this.handleNotificationEvent(event);
                    break;
                case this.topics.CALL_EVENTS:
                    await this.handleCallEvent(event);
                    break;
            }
            
        } catch (error) {
            console.error('Error processing message:', error);
        }
    }
    
    async handleUserEvent(event) {
        switch (event.type) {
            case 'USER_ONLINE':
                await this.updateUserPresence(event.userId, 'online', event.metadata);
                break;
            case 'USER_OFFLINE':
                await this.updateUserPresence(event.userId, 'offline', event.metadata);
                break;
            case 'USER_TYPING':
                await this.broadcastTypingIndicator(event);
                break;
        }
    }
    
    async handleMessageEvent(event) {
        switch (event.type) {
            case 'MESSAGE_SENT':
                await this.processNewMessage(event);
                break;
            case 'MESSAGE_EDITED':
                await this.processMessageEdit(event);
                break;
            case 'MESSAGE_DELETED':
                await this.processMessageDeletion(event);
                break;
            case 'MESSAGE_REACTION':
                await this.processMessageReaction(event);
                break;
        }
    }
}
```

### Redis Pub/Sub for Immediate Delivery:
```javascript
class RedisPubSubHandler {
    constructor() {
        this.publisher = Redis.createClient({
            host: process.env.REDIS_HOST,
            port: process.env.REDIS_PORT
        });
        
        this.subscriber = this.publisher.duplicate();
        
        this.channels = {
            GLOBAL_MESSAGES: 'global:messages',
            USER_NOTIFICATIONS: 'user:notifications',
            ROOM_EVENTS: 'room:events',
            PRESENCE_UPDATES: 'presence:updates'
        };
        
        this.setupSubscriptions();
    }
    
    setupSubscriptions() {
        // Subscribe to all channels
        Object.values(this.channels).forEach(channel => {
            this.subscriber.subscribe(channel);
        });
        
        this.subscriber.on('message', (channel, message) => {
            this.handleChannelMessage(channel, message);
        });
    }
    
    async publishToChannel(channel, data) {
        const message = JSON.stringify({
            ...data,
            timestamp: Date.now(),
            id: this.generateMessageId()
        });
        
        await this.publisher.publish(channel, message);
    }
    
    async publishUserNotification(userId, notification) {
        const channel = `${this.channels.USER_NOTIFICATIONS}:${userId}`;
        await this.publishToChannel(channel, notification);
    }
    
    async publishRoomEvent(roomId, event) {
        const channel = `${this.channels.ROOM_EVENTS}:${roomId}`;
        await this.publishToChannel(channel, event);
    }
    
    async publishPresenceUpdate(userId, presence) {
        await this.publishToChannel(this.channels.PRESENCE_UPDATES, {
            userId,
            ...presence
        });
    }
    
    handleChannelMessage(channel, message) {
        try {
            const data = JSON.parse(message);
            
            if (channel.startsWith(this.channels.USER_NOTIFICATIONS)) {
                this.handleUserNotification(data);
            } else if (channel.startsWith(this.channels.ROOM_EVENTS)) {
                this.handleRoomEvent(data);
            } else if (channel === this.channels.PRESENCE_UPDATES) {
                this.handlePresenceUpdate(data);
            }
            
        } catch (error) {
            console.error('Error handling channel message:', error);
        }
    }
}
```

## 4. Presence and Status Management

### Advanced Presence System:
```javascript
class PresenceManager {
    constructor() {
        this.redis = Redis.createClient();
        this.presenceHeartbeatInterval = 30000; // 30 seconds
        this.presenceTimeouts = new Map();
        this.setupPresenceTracking();
    }
    
    setupPresenceTracking() {
        // Periodic cleanup of stale presence data
        setInterval(() => {
            this.cleanupStalePresence();
        }, 60000); // Every minute
    }
    
    async updateUserPresence(userId, status, metadata = {}) {
        const presenceData = {
            userId,
            status, // online, away, busy, offline, invisible
            lastSeen: Date.now(),
            platform: metadata.platform || 'web',
            location: metadata.location,
            customStatus: metadata.customStatus,
            activity: metadata.activity // what they're doing
        };
        
        // Store in Redis with TTL
        const key = `presence:${userId}`;
        await this.redis.setex(key, 300, JSON.stringify(presenceData));
        
        // Track active status separately for quick lookups
        if (status === 'online') {
            await this.redis.sadd('active_users', userId);
            await this.redis.expire('active_users', 300);
        } else {
            await this.redis.srem('active_users', userId);
        }
        
        // Broadcast to interested parties
        await this.broadcastPresenceUpdate(userId, presenceData);
        
        // Schedule auto-away after inactivity
        this.scheduleAutoAway(userId);
    }
    
    async getUserPresence(userId) {
        const key = `presence:${userId}`;
        const presenceStr = await this.redis.get(key);
        
        if (presenceStr) {
            return JSON.parse(presenceStr);
        }
        
        // Default to offline if no presence data
        return {
            userId,
            status: 'offline',
            lastSeen: 0,
            platform: 'unknown'
        };
    }
    
    async getMultipleUserPresence(userIds) {
        const pipeline = this.redis.pipeline();
        
        userIds.forEach(userId => {
            pipeline.get(`presence:${userId}`);
        });
        
        const results = await pipeline.exec();
        const presenceData = {};
        
        userIds.forEach((userId, index) => {
            const [error, result] = results[index];
            if (!error && result) {
                presenceData[userId] = JSON.parse(result);
            } else {
                presenceData[userId] = {
                    userId,
                    status: 'offline',
                    lastSeen: 0
                };
            }
        });
        
        return presenceData;
    }
    
    async broadcastPresenceUpdate(userId, presenceData) {
        // Get user's friends/contacts who should receive updates
        const interestedUsers = await this.getInterestedUsers(userId);
        
        const updateMessage = {
            type: 'PRESENCE_UPDATE',
            userId,
            status: presenceData.status,
            lastSeen: presenceData.lastSeen,
            customStatus: presenceData.customStatus,
            activity: presenceData.activity
        };
        
        // Use Redis pub/sub for immediate delivery
        await this.redis.publish('presence:updates', JSON.stringify(updateMessage));
        
        // Also send via WebSocket to connected users
        interestedUsers.forEach(interestedUserId => {
            this.io.to(`user:${interestedUserId}`).emit('presence_update', updateMessage);
        });
    }
    
    scheduleAutoAway(userId) {
        // Clear existing timeout
        if (this.presenceTimeouts.has(userId)) {
            clearTimeout(this.presenceTimeouts.get(userId));
        }
        
        // Set auto-away after 5 minutes of inactivity
        const timeout = setTimeout(async () => {
            const currentPresence = await this.getUserPresence(userId);
            if (currentPresence.status === 'online') {
                await this.updateUserPresence(userId, 'away', {
                    autoSet: true,
                    reason: 'inactivity'
                });
            }
            this.presenceTimeouts.delete(userId);
        }, 300000); // 5 minutes
        
        this.presenceTimeouts.set(userId, timeout);
    }
    
    async getActiveUsersCount() {
        return await this.redis.scard('active_users');
    }
    
    async cleanupStalePresence() {
        // Get all presence keys
        const keys = await this.redis.keys('presence:*');
        const pipeline = this.redis.pipeline();
        
        keys.forEach(key => {
            pipeline.ttl(key);
        });
        
        const ttlResults = await pipeline.exec();
        
        // Remove keys that have expired or are about to expire
        const keysToDelete = [];
        keys.forEach((key, index) => {
            const [error, ttl] = ttlResults[index];
            if (ttl <= 0) {
                keysToDelete.push(key);
            }
        });
        
        if (keysToDelete.length > 0) {
            await this.redis.del(...keysToDelete);
            console.log(`Cleaned up ${keysToDelete.length} stale presence entries`);
        }
    }
}
```

## 5. Push Notifications

### Multi-Platform Push Notification Service:
```javascript
const admin = require('firebase-admin');
const apn = require('apn');
const webpush = require('web-push');

class PushNotificationService {
    constructor() {
        this.setupFirebase();
        this.setupAPNs();
        this.setupWebPush();
    }
    
    setupFirebase() {
        // Initialize Firebase Admin SDK
        admin.initializeApp({
            credential: admin.credential.cert({
                projectId: process.env.FIREBASE_PROJECT_ID,
                clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
                privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n')
            })
        });
        
        this.fcm = admin.messaging();
    }
    
    setupAPNs() {
        // Apple Push Notification setup
        this.apnProvider = new apn.Provider({
            token: {
                key: process.env.APNS_KEY_PATH,
                keyId: process.env.APNS_KEY_ID,
                teamId: process.env.APNS_TEAM_ID
            },
            production: process.env.NODE_ENV === 'production'
        });
    }
    
    setupWebPush() {
        // Web Push setup
        webpush.setVapidDetails(
            process.env.VAPID_SUBJECT,
            process.env.VAPID_PUBLIC_KEY,
            process.env.VAPID_PRIVATE_KEY
        );
    }
    
    async sendNotification(userId, notification) {
        try {
            // Get user's device tokens
            const deviceTokens = await this.getUserDeviceTokens(userId);
            
            const promises = [];
            
            for (const device of deviceTokens) {
                switch (device.platform) {
                    case 'android':
                        promises.push(this.sendAndroidNotification(device.token, notification));
                        break;
                    case 'ios':
                        promises.push(this.sendIOSNotification(device.token, notification));
                        break;
                    case 'web':
                        promises.push(this.sendWebNotification(device.token, notification));
                        break;
                }
            }
            
            const results = await Promise.allSettled(promises);
            
            // Log results and clean up invalid tokens
            await this.processNotificationResults(userId, results, deviceTokens);
            
        } catch (error) {
            console.error('Error sending notification:', error);
        }
    }
    
    async sendAndroidNotification(token, notification) {
        const message = {
            token,
            notification: {
                title: notification.title,
                body: notification.body,
                imageUrl: notification.imageUrl
            },
            data: {
                type: notification.type,
                payload: JSON.stringify(notification.payload || {})
            },
            android: {
                priority: 'high',
                notification: {
                    icon: 'ic_notification',
                    color: '#1DA1F2',
                    sound: 'default',
                    clickAction: notification.clickAction || 'FLUTTER_NOTIFICATION_CLICK'
                }
            }
        };
        
        return await this.fcm.send(message);
    }
    
    async sendIOSNotification(token, notification) {
        const apnNotification = new apn.Notification({
            alert: {
                title: notification.title,
                body: notification.body
            },
            sound: 'default',
            badge: notification.badge || 1,
            payload: {
                type: notification.type,
                data: notification.payload || {}
            },
            topic: process.env.IOS_BUNDLE_ID
        });
        
        return await this.apnProvider.send(apnNotification, token);
    }
    
    async sendWebNotification(subscription, notification) {
        const payload = JSON.stringify({
            title: notification.title,
            body: notification.body,
            icon: notification.icon || '/icon-192x192.png',
            badge: '/badge-72x72.png',
            tag: notification.type,
            data: notification.payload || {},
            actions: notification.actions || []
        });
        
        return await webpush.sendNotification(subscription, payload);
    }
    
    async sendBulkNotifications(userIds, notification) {
        const batchSize = 100;
        const batches = [];
        
        for (let i = 0; i < userIds.length; i += batchSize) {
            batches.push(userIds.slice(i, i + batchSize));
        }
        
        const results = await Promise.allSettled(
            batches.map(batch => this.processBatch(batch, notification))
        );
        
        return results;
    }
    
    async processBatch(userIds, notification) {
        const promises = userIds.map(userId => 
            this.sendNotification(userId, notification)
        );
        
        return await Promise.allSettled(promises);
    }
}
```

## 6. Performance Monitoring

### Real-time Metrics Collection:
```javascript
const promClient = require('prom-client');

class RealTimeMetrics {
    constructor() {
        this.register = new promClient.Registry();
        this.setupMetrics();
    }
    
    setupMetrics() {
        // WebSocket connection metrics
        this.activeConnections = new promClient.Gauge({
            name: 'websocket_active_connections',
            help: 'Number of active WebSocket connections',
            labelNames: ['server_id']
        });
        
        this.messagesThroughput = new promClient.Counter({
            name: 'messages_total',
            help: 'Total number of messages processed',
            labelNames: ['type', 'status']
        });
        
        this.messageLatency = new promClient.Histogram({
            name: 'message_latency_seconds',
            help: 'Message processing latency',
            buckets: [0.001, 0.005, 0.01, 0.05, 0.1, 0.5, 1, 5],
            labelNames: ['message_type']
        });
        
        this.callDuration = new promClient.Histogram({
            name: 'call_duration_seconds',
            help: 'WebRTC call duration',
            buckets: [10, 30, 60, 300, 600, 1800, 3600],
            labelNames: ['call_type']
        });
        
        this.presenceUpdates = new promClient.Counter({
            name: 'presence_updates_total',
            help: 'Total presence updates processed',
            labelNames: ['status']
        });
        
        // Register all metrics
        this.register.registerMetric(this.activeConnections);
        this.register.registerMetric(this.messagesThroughput);
        this.register.registerMetric(this.messageLatency);
        this.register.registerMetric(this.callDuration);
        this.register.registerMetric(this.presenceUpdates);
        
        // Default metrics (CPU, memory, etc.)
        promClient.collectDefaultMetrics({ register: this.register });
    }
    
    recordMessage(type, status, latency) {
        this.messagesThroughput.labels(type, status).inc();
        if (latency !== undefined) {
            this.messageLatency.labels(type).observe(latency);
        }
    }
    
    recordCallDuration(callType, duration) {
        this.callDuration.labels(callType).observe(duration);
    }
    
    recordPresenceUpdate(status) {
        this.presenceUpdates.labels(status).inc();
    }
    
    updateConnectionCount(count, serverId) {
        this.activeConnections.labels(serverId).set(count);
    }
    
    getMetrics() {
        return this.register.metrics();
    }
}
```

## Implementation Recommendations

### Phase 1: Core Real-time Infrastructure (Months 1-2)
- **WebSocket servers** with Socket.io and clustering
- **Basic messaging** with Redis pub/sub
- **User presence** system with auto-away
- **Push notifications** for offline users

### Phase 2: Advanced Communication (Months 3-4)
- **WebRTC signaling** server for voice/video calls
- **Kafka integration** for event streaming
- **Screen sharing** and group calls
- **Advanced presence** with custom statuses

### Phase 3: Scale Optimization (Months 5-6)
- **Multi-region deployment** with data consistency
- **Connection load balancing** across servers
- **Advanced monitoring** and alerting
- **Performance optimization** and caching strategies

## Technology Stack Summary

**✅ Recommended Real-time Stack:**
- **WebSocket**: Node.js + Socket.io + Redis adapter
- **WebRTC**: Custom signaling server + STUN/TURN servers
- **Message Queue**: Apache Kafka + Redis pub/sub
- **Push Notifications**: Firebase + APNs + Web Push
- **Presence System**: Redis-based with TTL management
- **Monitoring**: Prometheus + Grafana for metrics
- **Load Balancing**: HAProxy + Docker + Kubernetes

This architecture provides Discord-style real-time communication with the scalability to handle millions of concurrent users while maintaining sub-second latency globally.