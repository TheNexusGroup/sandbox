# OmniSocial Wireframes

## Desktop Wireframes

### 1. Home Feed Layout (Desktop)

```
┌─────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    OmniSocial Header                                          │
├─────────────────────────────────────────────────────────────────────────────────────────────┤
│ [🏠] [🎥] [👥] [💼]     [🔍 Search Bar]        [✉️] [🔔] [👤] [⚙️]                        │
├─────────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                               │
│ ┌─────────────────┐  ┌─────────────────────────────────────────────────┐  ┌─────────────────┐ │
│ │ Left Sidebar    │  │                Main Feed                        │  │ Right Sidebar   │ │
│ │                 │  │                                                 │  │                 │ │
│ │ [Personal Mode] │  │ ┌─────────────────────────────────────────────┐ │  │ ┌─────────────┐ │ │
│ │ • Home Feed     │  │ │          Create Post Section                │ │  │ │ Trending    │ │ │
│ │ • Friends       │  │ │ [What's on your mind?] [📷][🎥][📊]      │ │  │ │ • #hashtag1 │ │ │
│ │ • Groups        │  │ └─────────────────────────────────────────────┘ │  │ │ • #hashtag2 │ │ │
│ │ • Events        │  │                                                 │  │ │ • #hashtag3 │ │ │
│ │ • Marketplace   │  │ ┌─────────────────────────────────────────────┐ │  │ └─────────────┘ │ │
│ │                 │  │ │            Post Card                       │ │  │                 │ │
│ │ [Quick Access]  │  │ │ [👤] John Doe • 2h ago • 🌍             │ │  │ ┌─────────────┐ │ │
│ │ • Messages      │  │ │                                         │ │  │ │ Suggestions │ │ │
│ │ • Bookmarks     │  │ │ Just had an amazing experience at...    │ │  │ │ People you  │ │ │
│ │ • Memories      │  │ │                                         │ │  │ │ may know    │ │ │
│ │ • Saved         │  │ │ [📷 Image/Video Content]                │ │  │ │             │ │ │
│ │                 │  │ │                                         │ │  │ │ [👤] Sarah  │ │ │
│ │ [Communities]   │  │ │ [👍] [💬] [📤] [🔖]                    │ │  │ │ [👤] Mike   │ │ │
│ │ • My Groups     │  │ │ 124 likes • 23 comments                │ │  │ │ [👤] Lisa   │ │ │
│ │ • Discover      │  │ └─────────────────────────────────────────────┘ │  │ └─────────────┘ │ │
│ │                 │  │                                                 │  │                 │ │
│ │                 │  │ ┌─────────────────────────────────────────────┐ │  │ ┌─────────────┐ │ │
│ │                 │  │ │            Post Card                       │ │  │ │ Events      │ │ │
│ │                 │  │ │ [👤] Emma Wilson • 4h ago • 🔒           │ │  │ │ • Music Fest│ │ │
│ │                 │  │ │                                         │ │  │ │ • Tech Conf │ │ │
│ │                 │  │ │ Sharing some thoughts on...             │ │  │ │ • Local     │ │ │
│ │                 │  │ │                                         │ │  │ │   Meetup    │ │ │
│ │                 │  │ │ [💬 Text Content]                       │ │  │ └─────────────┘ │ │
│ │                 │  │ │                                         │ │  │                 │ │
│ │                 │  │ │ [👍] [💬] [📤] [🔖]                    │ │  │                 │ │
│ │                 │  │ │ 45 likes • 12 comments                 │ │  │                 │ │
│ │                 │  │ └─────────────────────────────────────────────┘ │  │                 │ │
│ │                 │  │                                                 │  │                 │ │
│ └─────────────────┘  └─────────────────────────────────────────────────┘  └─────────────────┘ │
│                                                                                               │
└─────────────────────────────────────────────────────────────────────────────────────────────┘
```

### 2. Professional Mode Layout (Desktop)

```
┌─────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    OmniSocial Header                                          │
├─────────────────────────────────────────────────────────────────────────────────────────────┤
│ [🏠] [🎥] [👥] [💼*]    [🔍 Search Professional Content]  [✉️] [🔔] [👤] [⚙️]              │
├─────────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                               │
│ ┌─────────────────┐  ┌─────────────────────────────────────────────────┐  ┌─────────────────┐ │
│ │ Professional    │  │              Professional Feed                  │  │ Career Tools    │ │
│ │ Navigation      │  │                                                 │  │                 │ │
│ │                 │  │ ┌─────────────────────────────────────────────┐ │  │ ┌─────────────┐ │ │
│ │ • Feed          │  │ │        Share Professional Update            │ │  │ │ Job Alerts  │ │ │
│ │ • My Network    │  │ │ [Share your professional insights...]       │ │  │ │ • 3 new     │ │ │
│ │ • Jobs          │  │ │ [📊 Polls] [📝 Article] [🎥 Video]        │ │  │ │   matches   │ │ │
│ │ • Learning      │  │ └─────────────────────────────────────────────┘ │  │ └─────────────┘ │ │
│ │ • Messaging     │  │                                                 │  │                 │ │
│ │                 │  │ ┌─────────────────────────────────────────────┐ │  │ ┌─────────────┐ │ │
│ │ [Quick Actions] │  │ │         Professional Post                  │ │  │ │ Skill       │ │ │
│ │ • Post Article  │  │ │ [👤] David Chen • Senior PM at TechCorp     │ │  │ │ Assessments │ │ │
│ │ • Add Skills    │  │ │                                         │ │  │ │ • JavaScript│ │ │
│ │ • Update CV     │  │ │ Insights on product strategy...         │ │  │ │ • Python    │ │ │
│ │                 │  │ │                                         │ │  │ │ • Design    │ │ │
│ │ [Industries]    │  │ │ [📊 Chart/Infographic]                  │ │  │ └─────────────┘ │ │
│ │ • Technology    │  │ │                                         │ │  │                 │ │
│ │ • Healthcare    │  │ │ [👍] [💬] [🔄] [📤]                    │ │  │ ┌─────────────┐ │ │
│ │ • Finance       │  │ │ 89 reactions • 34 comments              │ │  │ │ Learning    │ │ │
│ │ • Education     │  │ └─────────────────────────────────────────────┘ │  │ │ • Course 1  │ │ │
│ │                 │  │                                                 │  │ │ • Course 2  │ │ │
│ │                 │  │ ┌─────────────────────────────────────────────┐ │  │ │ • Webinar   │ │ │
│ │                 │  │ │            Job Posting                     │ │  │ └─────────────┘ │ │
│ │                 │  │ │ [🏢] TechCorp • Senior Product Manager      │ │  │                 │ │
│ │                 │  │ │                                         │ │  │ ┌─────────────┐ │ │
│ │                 │  │ │ • 5+ years experience                   │ │  │ │ Network     │ │ │
│ │                 │  │ │ • Remote or San Francisco               │ │  │ │ Activity    │ │ │
│ │                 │  │ │ • Competitive salary                    │ │  │ │             │ │ │
│ │                 │  │ │                                         │ │  │ │ [👤] 3 new  │ │ │
│ │                 │  │ │ [📤 Easy Apply] [💾 Save Job]           │ │  │ │ connections │ │ │
│ │                 │  │ └─────────────────────────────────────────────┘ │  │ │ requested   │ │ │
│ │                 │  │                                                 │  │ └─────────────┘ │ │
│ └─────────────────┘  └─────────────────────────────────────────────────┘  └─────────────────┘ │
│                                                                                               │
└─────────────────────────────────────────────────────────────────────────────────────────────┘
```

### 3. Entertainment/Watch Mode Layout (Desktop)

```
┌─────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    OmniSocial Header                                          │
├─────────────────────────────────────────────────────────────────────────────────────────────┤
│ [🏠] [🎥*] [👥] [💼]    [🔍 Search Videos, Creators...]    [✉️] [🔔] [👤] [⚙️]             │
├─────────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                               │
│ ┌─────────────────┐  ┌─────────────────────────────────────────────────┐  ┌─────────────────┐ │
│ │ Watch           │  │               Video Feed                        │  │ Video Info      │ │
│ │ Navigation      │  │                                                 │  │                 │ │
│ │                 │  │ ┌─────────────────────────────────────────────┐ │  │ ┌─────────────┐ │ │
│ │ • For You       │  │ │                                         │ │  │ │ Up Next     │ │ │
│ │ • Following     │  │ │                                         │ │  │ │ ┌─────────┐ │ │ │
│ │ • Trending      │  │ │                                         │ │  │ │ │[📷]     │ │ │ │
│ │ • Live          │  │ │           Main Video Player             │ │  │ │ │Video 1  │ │ │ │
│ │                 │  │ │                                         │ │  │ │ │5:23     │ │ │ │
│ │ [Categories]    │  │ │                                         │ │  │ │ └─────────┘ │ │ │
│ │ • Music         │  │ │                                         │ │  │ │ ┌─────────┐ │ │ │
│ │ • Gaming        │  │ │                                         │ │  │ │ │[📷]     │ │ │ │
│ │ • Comedy        │  │ │                                         │ │  │ │ │Video 2  │ │ │ │
│ │ • Education     │  │ │         ▶️ [Play Button]                │ │  │ │ │3:45     │ │ │ │
│ │ • Sports        │  │ │                                         │ │  │ │ └─────────┘ │ │ │
│ │                 │  │ │                                         │ │  │ │             │ │ │
│ │ [Creator Hub]   │  │ │                                         │ │  │ └─────────────┘ │ │
│ │ • Studio        │  │ └─────────────────────────────────────────────┘ │  │                 │ │
│ │ • Analytics     │  │                                                 │  │ ┌─────────────┐ │ │
│ │ • Monetization  │  │ ┌─────────────────────────────────────────────┐ │  │ │ Creator     │ │ │
│ │                 │  │ │              Video Details                  │ │  │ │ [👤] Avatar │ │ │
│ │ [Playlists]     │  │ │ 🎵 "Amazing Dance Moves" • 1.2M views      │ │  │ │ @username   │ │ │
│ │ • Watch Later   │  │ │                                         │ │  │ │ 125K subs   │ │ │
│ │ • Liked Videos  │  │ │ [👤] CreatorName • 2 days ago              │ │  │ │             │ │ │
│ │ • History       │  │ │                                         │ │  │ │ [Subscribe] │ │ │
│ │                 │  │ │ Amazing choreography tutorial for...    │ │  │ │ [🔔]        │ │ │
│ │                 │  │ │                                         │ │  │ └─────────────┘ │ │
│ │                 │  │ │ [👍] [👎] [🔄] [📤] [💾] [⚠️]          │ │  │                 │ │
│ │                 │  │ │ 15K    234                              │ │  │ ┌─────────────┐ │ │
│ │                 │  │ └─────────────────────────────────────────────┘ │  │ │ Comments    │ │ │
│ │                 │  │                                                 │  │ │ 89 comments │ │ │
│ │                 │  │ ┌─────────────────────────────────────────────┐ │  │ │ ┌─────────┐ │ │ │
│ │                 │  │ │             Comment Section                 │ │  │ │ │[👤] Com │ │ │ │
│ │                 │  │ │ [Add a comment...] [📷] [😊]              │ │  │ │ │ment 1   │ │ │ │
│ │                 │  │ │                                         │ │  │ │ └─────────┘ │ │ │
│ │                 │  │ │ [👤] User1: "Great tutorial!"           │ │  │ │ ┌─────────┐ │ │ │
│ │                 │  │ │ [👤] User2: "Could you do more?"        │ │  │ │ │[👤] Com │ │ │ │
│ │                 │  │ └─────────────────────────────────────────────┘ │  │ │ment 2   │ │ │ │
│ │                 │  │                                                 │  │ └─────────┘ │ │ │
│ └─────────────────┘  └─────────────────────────────────────────────────┘  └─────────────────┘ │
│                                                                                               │
└─────────────────────────────────────────────────────────────────────────────────────────────┘
```

## Mobile Wireframes

### 1. Mobile Home Feed

```
┌─────────────────────────────────┐
│ ┌─────┐    OmniSocial    ┌─────┐ │
│ │ 👤  │                  │ ✉️  │ │ 
│ └─────┘                  └─────┘ │
├─────────────────────────────────┤
│ [For You] [Following] [Live]    │
├─────────────────────────────────┤
│                                 │
│ ┌─────────────────────────────┐ │
│ │  [What's on your mind?]     │ │
│ │  [📷] [🎥] [📍] [😊]      │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │ [👤] John Doe • 2h         │ │
│ │                             │ │
│ │ Just had an amazing...      │ │
│ │                             │ │
│ │ ┌─────────────────────────┐ │ │
│ │ │                         │ │ │
│ │ │    📷 Image Content     │ │ │
│ │ │                         │ │ │
│ │ └─────────────────────────┘ │ │
│ │                             │ │
│ │ [👍 124] [💬 23] [🔄] [📤] │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │ [👤] Emma Wilson • 4h      │ │
│ │                             │ │
│ │ Sharing some thoughts...    │ │
│ │                             │ │
│ │ [👍 45] [💬 12] [🔄] [📤]  │ │
│ └─────────────────────────────┘ │
│                                 │
│ ⋮                               │
│                                 │
├─────────────────────────────────┤
│ [🏠] [🎥] [➕] [👥] [👤]      │
└─────────────────────────────────┘
```

### 2. Mobile Video Feed (TikTok-style)

```
┌─────────────────────────────────┐
│                                 │
│ ┌─────────────────────────────┐ │
│ │                             │ │
│ │                             │ │
│ │                             │ │
│ │                             │ │
│ │         📹 Video            │ │
│ │        Full Screen          │ │
│ │       Vertical Feed         │ │
│ │                             │ │
│ │                             │ │
│ │                             │ │
│ │                             │ │
│ │ ┌─────────────────────────┐ │ │
│ │ │ @username               │ │ │
│ │ │ ♪ Original Sound        │ │ │
│ │ │ Amazing dance moves...  │ │ │
│ │ │ #dance #tutorial        │ │ │
│ │ └─────────────────────────┘ │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─┐ ┌─────────────────────────┐ │
│ │👤│ │[👍]                     │ │
│ │📷│ │15K                      │ │
│ └─┘ └─────────────────────────┘ │
│     ┌─────────────────────────┐ │
│     │[💬]                     │ │
│     │234                      │ │
│     └─────────────────────────┘ │
│     ┌─────────────────────────┐ │
│     │[🔄]                     │ │
│     │Share                    │ │
│     └─────────────────────────┘ │
│     ┌─────────────────────────┐ │
│     │[⋮]                      │ │
│     │More                     │ │
│     └─────────────────────────┘ │
│                                 │
└─────────────────────────────────┘
```

### 3. Mobile Professional Profile

```
┌─────────────────────────────────┐
│ ← Professional Profile          │
├─────────────────────────────────┤
│                                 │
│     ┌─────────────────────┐     │
│     │                     │     │
│     │    [👤] Avatar      │     │
│     │                     │     │
│     └─────────────────────┘     │
│                                 │
│        Sarah Johnson            │
│     Senior UX Designer          │
│        @TechCorp               │
│    📍 San Francisco, CA        │
│                                 │
│ ┌─────────┐ ┌─────────┐        │
│ │ Message │ │ Connect │         │
│ └─────────┘ └─────────┘        │
│                                 │
├─────────────────────────────────┤
│ [About] [Experience] [Skills]   │
├─────────────────────────────────┤
│                                 │
│ About                           │
│ ────────────────────────────    │
│ Passionate UX designer with 5+  │
│ years of experience creating... │
│                                 │
│ Experience                      │
│ ────────────────────────────    │
│ 🏢 Senior UX Designer           │
│    TechCorp • 2021 - Present   │
│                                 │
│ 🏢 UX Designer                  │
│    StartupCo • 2019 - 2021     │
│                                 │
│ Skills                          │
│ ────────────────────────────    │
│ ┌─────────┐ ┌─────────┐        │
│ │ Figma   │ │ Sketch  │         │
│ └─────────┘ └─────────┘        │
│ ┌─────────┐ ┌─────────┐        │
│ │ Prototyp│ │ User    │         │
│ │ ing     │ │ Research│         │
│ └─────────┘ └─────────┘        │
│                                 │
└─────────────────────────────────┘
```

### 4. Mobile Community/Discord-style Interface

```
┌─────────────────────────────────┐
│ ← Design Community              │
├─────────────────────────────────┤
│                                 │
│ # Channels                      │
│                                 │
│ 🔊 VOICE CHANNELS               │
│ 🔊 General Voice                │
│ 🔊 Design Critique              │
│                                 │
│ 💬 TEXT CHANNELS                │
│ 💬 # general                    │
│ 💬 # design-help               │
│ 💬 # showcase                  │
│ 💬 # random                    │
│                                 │
├─────────────────────────────────┤
│ # general                       │
├─────────────────────────────────┤
│                                 │
│ [👤] Designer1 Today at 2:15 PM │
│ Hey everyone! Just finished...  │
│ ┌─────────────────────────────┐ │
│ │ [📷] Design Preview         │ │
│ │                             │ │
│ └─────────────────────────────┘ │
│ [👍 5] [💬 2]                   │
│                                 │
│ [👤] Designer2 Today at 2:18 PM │
│ @Designer1 Looks amazing!       │
│                                 │
│ [👤] Designer3 Today at 2:20 PM │
│ What tools did you use?         │
│                                 │
│ ⋮                               │
│                                 │
├─────────────────────────────────┤
│ [💬 Message #general...]        │
│ [📷] [😊] [🎁] [📁]           │
└─────────────────────────────────┘
```

### 5. Mobile Settings Interface

```
┌─────────────────────────────────┐
│ ← Settings                      │
├─────────────────────────────────┤
│                                 │
│ 👤 Account                      │
│    Personal Information  >      │
│                                 │
│ 🔒 Privacy & Safety             │
│    Privacy Settings      >      │
│    Blocking & Filtering  >      │
│    Data & Privacy       >       │
│                                 │
│ 🔔 Notifications                │
│    Push Notifications   >       │
│    Email Notifications  >       │
│    In-App Notifications >       │
│                                 │
│ 🎨 Appearance                   │
│    Theme                >       │
│    Display Size         >       │
│    Language             >       │
│                                 │
│ ♿ Accessibility                │
│    Screen Reader        >       │
│    High Contrast       >        │
│    Motion Settings     >        │
│                                 │
│ 📊 Activity                     │
│    Your Activity       >        │
│    Download Data       >        │
│    Account Status      >        │
│                                 │
│ ❓ Help & Support               │
│    Help Center         >        │
│    Report Problem      >        │
│    Terms & Policies    >        │
│                                 │
│ 🚪 Sign Out                     │
│                                 │
└─────────────────────────────────┘
```

## Responsive Layout Patterns

### 1. Grid System Breakpoints

```
Mobile:   < 768px  │ Single Column
Tablet:   768-1024 │ Two Column  
Desktop:  > 1024px │ Three Column
Large:    > 1440px │ Four Column (with additional sidebars)
```

### 2. Component Adaptation Patterns

#### Navigation Adaptation
```
Desktop: Horizontal navigation bar with all options visible
Tablet:  Horizontal bar with some items in overflow menu
Mobile:  Bottom tab bar with hamburger menu for overflow
```

#### Content Card Adaptation
```
Desktop: Multi-column grid with detailed card layouts
Tablet:  Two-column grid with medium card layouts
Mobile:  Single column with condensed card layouts
```

#### Sidebar Content Adaptation
```
Desktop: Fixed sidebars with rich content widgets
Tablet:  Collapsible sidebars or overlay panels
Mobile:  Bottom sheet or full-screen overlays
```

## Interaction Patterns

### 1. Content Interaction
- **Like/React**: Single tap/click for basic reaction, long press for reaction options
- **Comment**: Tap/click comment icon to expand inline comment thread
- **Share**: Tap/click share with contextual sharing options
- **Save**: Quick save with bookmark icon, organize into collections

### 2. Navigation Interaction
- **Mode Switching**: Tab selection or mode picker with smooth transitions
- **Deep Navigation**: Breadcrumb navigation with back button support
- **Search**: Universal search with scoped filtering options
- **Notifications**: Badge indicators with expandable notification center

### 3. Content Creation Interaction
- **Media Upload**: Drag-and-drop for desktop, tap selection for mobile
- **Text Formatting**: Rich text editor with toolbar and keyboard shortcuts
- **Preview**: Real-time preview during creation process
- **Publishing**: Step-by-step publishing workflow with audience selection

### 4. Communication Interaction
- **Messaging**: Swipe gestures for quick actions, long press for message options
- **Voice/Video**: One-tap calling with call controls overlay
- **Group Communication**: @ mentions, reply threading, reaction emoji
- **Community Chat**: Channel switching, voice channel joining/leaving

## Accessibility Wireframe Considerations

### 1. Keyboard Navigation
- Tab order follows logical content flow
- All interactive elements accessible via keyboard
- Skip links for main content areas
- Keyboard shortcuts for common actions

### 2. Screen Reader Support
- Semantic heading structure (H1-H6)
- Alt text for all images and media
- ARIA labels for complex interactive elements
- Live regions for dynamic content updates

### 3. Visual Accessibility
- High contrast mode support
- Scalable text and UI elements
- Color-independent information conveyance
- Focus indicators for all interactive elements

### 4. Motor Accessibility
- Large touch targets (minimum 44px)
- Gesture alternatives for all interactions
- Voice command integration
- Customizable UI element sizing

These wireframes provide a comprehensive foundation for the OmniSocial platform, balancing the complex feature requirements from multiple social media paradigms while maintaining usability and accessibility across all device types and user capabilities.