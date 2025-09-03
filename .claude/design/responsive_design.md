# OmniSocial Responsive Design System

## Responsive Design Philosophy

### Mobile-First Approach
- Design starts with mobile constraints and scales up
- Progressive enhancement for larger screens
- Touch-first interaction patterns
- Performance optimization for mobile networks

### Adaptive vs Responsive
- **Responsive**: Fluid layouts that adapt continuously
- **Adaptive**: Discrete breakpoints with optimized layouts
- **Hybrid Approach**: Responsive within breakpoint ranges, adaptive between them

## Breakpoint System

### Core Breakpoints
```css
/* Mobile Devices */
--omni-breakpoint-xs: 0px;        /* Extra small devices */
--omni-breakpoint-sm: 480px;      /* Small devices */

/* Tablet Devices */  
--omni-breakpoint-md: 768px;      /* Medium devices */
--omni-breakpoint-lg: 1024px;     /* Large devices */

/* Desktop Devices */
--omni-breakpoint-xl: 1280px;     /* Extra large devices */
--omni-breakpoint-2xl: 1536px;    /* 2X large devices */
--omni-breakpoint-3xl: 1920px;    /* Ultra-wide displays */
```

### Device-Specific Considerations
```css
/* iPhone SE and smaller */
@media (max-width: 374px) {
  /* Ultra-compact mobile layout */
}

/* Standard mobile phones */
@media (min-width: 375px) and (max-width: 767px) {
  /* Standard mobile layout */
}

/* Tablets and large phones */
@media (min-width: 768px) and (max-width: 1023px) {
  /* Tablet layout */
}

/* Small laptops and desktops */
@media (min-width: 1024px) and (max-width: 1279px) {
  /* Small desktop layout */
}

/* Large desktops */
@media (min-width: 1280px) and (max-width: 1535px) {
  /* Large desktop layout */
}

/* Ultra-wide displays */
@media (min-width: 1536px) {
  /* Ultra-wide layout */
}
```

## Layout Grid System

### Flexible Grid Framework
```css
.omni-container {
  width: 100%;
  max-width: var(--omni-max-width);
  margin: 0 auto;
  padding: 0 var(--omni-container-padding);
}

.omni-grid {
  display: grid;
  gap: var(--omni-grid-gap);
  grid-template-columns: repeat(var(--omni-grid-cols), 1fr);
}

/* Responsive grid columns */
:root {
  --omni-grid-cols: 1; /* Mobile default */
  --omni-grid-gap: 1rem;
  --omni-container-padding: 1rem;
  --omni-max-width: 100%;
}

@media (min-width: 768px) {
  :root {
    --omni-grid-cols: 8; /* Tablet: 8 columns */
    --omni-grid-gap: 1.5rem;
    --omni-container-padding: 2rem;
    --omni-max-width: 1200px;
  }
}

@media (min-width: 1024px) {
  :root {
    --omni-grid-cols: 12; /* Desktop: 12 columns */
    --omni-grid-gap: 2rem;
    --omni-container-padding: 2rem;
    --omni-max-width: 1400px;
  }
}

@media (min-width: 1536px) {
  :root {
    --omni-grid-cols: 16; /* Ultra-wide: 16 columns */
    --omni-grid-gap: 2.5rem;
    --omni-container-padding: 3rem;
    --omni-max-width: 1800px;
  }
}
```

### Grid Column Classes
```css
/* Mobile-first column system */
.omni-col-1 { grid-column: span 1; }
.omni-col-2 { grid-column: span 2; }
.omni-col-full { grid-column: 1 / -1; }

/* Tablet columns */
@media (min-width: 768px) {
  .omni-col-md-1 { grid-column: span 1; }
  .omni-col-md-2 { grid-column: span 2; }
  .omni-col-md-3 { grid-column: span 3; }
  .omni-col-md-4 { grid-column: span 4; }
  .omni-col-md-6 { grid-column: span 6; }
  .omni-col-md-8 { grid-column: span 8; }
}

/* Desktop columns */
@media (min-width: 1024px) {
  .omni-col-lg-1 { grid-column: span 1; }
  .omni-col-lg-2 { grid-column: span 2; }
  .omni-col-lg-3 { grid-column: span 3; }
  .omni-col-lg-4 { grid-column: span 4; }
  .omni-col-lg-6 { grid-column: span 6; }
  .omni-col-lg-8 { grid-column: span 8; }
  .omni-col-lg-9 { grid-column: span 9; }
  .omni-col-lg-12 { grid-column: span 12; }
}
```

## Component Responsive Patterns

### 1. Navigation Responsive Design

#### Desktop Navigation
```css
.omni-nav-desktop {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: var(--omni-space-4) var(--omni-space-6);
  background: white;
  border-bottom: 1px solid var(--omni-neutral-200);
}

.omni-nav-links {
  display: flex;
  gap: var(--omni-space-8);
}

.omni-nav-actions {
  display: flex;
  align-items: center;
  gap: var(--omni-space-4);
}

/* Hide mobile navigation on desktop */
.omni-nav-mobile {
  display: none;
}
```

#### Mobile Navigation
```css
@media (max-width: 1023px) {
  .omni-nav-desktop .omni-nav-links {
    display: none; /* Hide desktop nav links */
  }
  
  .omni-nav-mobile {
    display: flex;
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    background: white;
    border-top: 1px solid var(--omni-neutral-200);
    padding: var(--omni-space-2) 0;
    z-index: 1000;
  }
  
  .omni-nav-mobile-item {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: var(--omni-space-2);
    color: var(--omni-neutral-500);
  }
  
  .omni-nav-mobile-item.active {
    color: var(--omni-primary-500);
  }
  
  /* Adjust main content for mobile nav */
  .omni-main-content {
    padding-bottom: 80px; /* Account for mobile nav height */
  }
}
```

### 2. Content Feed Responsive Design

#### Multi-Column Desktop Feed
```css
.omni-feed-layout {
  display: grid;
  grid-template-columns: 280px 1fr 320px;
  gap: var(--omni-space-8);
  max-width: 1400px;
  margin: 0 auto;
  padding: var(--omni-space-6);
}

.omni-sidebar-left {
  position: sticky;
  top: var(--omni-space-6);
  height: fit-content;
}

.omni-feed-main {
  min-width: 0; /* Prevent grid overflow */
}

.omni-sidebar-right {
  position: sticky;
  top: var(--omni-space-6);
  height: fit-content;
}
```

#### Tablet Feed Layout
```css
@media (min-width: 768px) and (max-width: 1023px) {
  .omni-feed-layout {
    grid-template-columns: 240px 1fr;
    padding: var(--omni-space-4);
  }
  
  .omni-sidebar-right {
    display: none; /* Hide secondary sidebar */
  }
  
  /* Collapsible sidebar */
  .omni-sidebar-left {
    transform: translateX(-100%);
    position: fixed;
    top: 0;
    left: 0;
    height: 100vh;
    background: white;
    z-index: 100;
    transition: transform 0.3s ease;
  }
  
  .omni-sidebar-left.open {
    transform: translateX(0);
  }
  
  .omni-feed-main {
    grid-column: 1 / -1;
  }
}
```

#### Mobile Feed Layout
```css
@media (max-width: 767px) {
  .omni-feed-layout {
    grid-template-columns: 1fr;
    gap: 0;
    padding: var(--omni-space-2);
  }
  
  .omni-sidebar-left,
  .omni-sidebar-right {
    display: none; /* Hide sidebars */
  }
  
  .omni-feed-main {
    padding: 0;
  }
  
  /* Mobile-specific feed styling */
  .omni-post-card {
    border-radius: var(--omni-radius);
    margin-bottom: var(--omni-space-2);
    box-shadow: none;
    border: 1px solid var(--omni-neutral-200);
  }
}
```

### 3. Content Cards Responsive Design

#### Responsive Content Cards
```css
.omni-content-card {
  background: white;
  border-radius: var(--omni-radius-xl);
  padding: var(--omni-space-6);
  margin-bottom: var(--omni-space-4);
  box-shadow: var(--omni-shadow-sm);
}

/* Tablet adjustments */
@media (min-width: 768px) and (max-width: 1023px) {
  .omni-content-card {
    padding: var(--omni-space-5);
    margin-bottom: var(--omni-space-3);
  }
}

/* Mobile adjustments */
@media (max-width: 767px) {
  .omni-content-card {
    padding: var(--omni-space-4);
    margin-bottom: var(--omni-space-2);
    border-radius: var(--omni-radius-lg);
  }
  
  .omni-content-card-actions {
    flex-wrap: wrap;
    gap: var(--omni-space-2);
  }
}
```

### 4. Video Player Responsive Design

#### Desktop Video Player
```css
.omni-video-layout {
  display: grid;
  grid-template-columns: 1fr 400px;
  gap: var(--omni-space-8);
  padding: var(--omni-space-6);
}

.omni-video-main {
  display: flex;
  flex-direction: column;
  gap: var(--omni-space-4);
}

.omni-video-player {
  aspect-ratio: 16/9;
  border-radius: var(--omni-radius-xl);
  overflow: hidden;
  background: black;
}

.omni-video-sidebar {
  display: flex;
  flex-direction: column;
  gap: var(--omni-space-4);
}
```

#### Mobile Video Player
```css
@media (max-width: 1023px) {
  .omni-video-layout {
    grid-template-columns: 1fr;
    padding: 0;
    gap: var(--omni-space-4);
  }
  
  .omni-video-player {
    border-radius: 0; /* Full width on mobile */
    aspect-ratio: 16/9;
  }
  
  .omni-video-main {
    padding: 0 var(--omni-space-4);
  }
  
  .omni-video-sidebar {
    padding: 0 var(--omni-space-4);
  }
}

/* Vertical/TikTok-style video */
@media (max-width: 767px) {
  .omni-video-vertical {
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: black;
    z-index: 1000;
  }
  
  .omni-video-vertical .omni-video-player {
    width: 100%;
    height: 100vh;
    aspect-ratio: unset;
  }
}
```

### 5. Profile Page Responsive Design

#### Desktop Profile Layout
```css
.omni-profile-layout {
  display: grid;
  grid-template-columns: 300px 1fr 280px;
  gap: var(--omni-space-8);
  max-width: 1400px;
  margin: 0 auto;
  padding: var(--omni-space-6);
}

.omni-profile-sidebar {
  position: sticky;
  top: var(--omni-space-6);
  height: fit-content;
}

.omni-profile-content {
  min-width: 0;
}

.omni-profile-actions {
  position: sticky;
  top: var(--omni-space-6);
  height: fit-content;
}
```

#### Mobile Profile Layout
```css
@media (max-width: 1023px) {
  .omni-profile-layout {
    grid-template-columns: 1fr;
    padding: var(--omni-space-4);
  }
  
  .omni-profile-header {
    text-align: center;
    padding: var(--omni-space-6) 0;
    border-bottom: 1px solid var(--omni-neutral-200);
    margin-bottom: var(--omni-space-6);
  }
  
  .omni-profile-sidebar,
  .omni-profile-actions {
    position: static;
  }
  
  .omni-profile-tabs {
    position: sticky;
    top: 0;
    background: white;
    z-index: 10;
    padding: var(--omni-space-2) 0;
    margin: 0 calc(-1 * var(--omni-space-4));
    padding-left: var(--omni-space-4);
    border-bottom: 1px solid var(--omni-neutral-200);
  }
}
```

## Touch and Interaction Responsive Design

### Touch Target Sizing
```css
/* Minimum touch target size */
.omni-touch-target {
  min-height: 44px;
  min-width: 44px;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* Mobile-specific touch enhancements */
@media (max-width: 1023px) {
  .omni-button {
    min-height: 48px;
    padding: var(--omni-space-3) var(--omni-space-6);
  }
  
  .omni-input {
    min-height: 48px;
    padding: var(--omni-space-3) var(--omni-space-4);
  }
  
  .omni-card-action {
    min-height: 44px;
    min-width: 44px;
  }
}
```

### Gesture Support
```css
/* Swipe gesture areas */
.omni-swipeable {
  touch-action: pan-y; /* Allow vertical scrolling but enable horizontal swipes */
}

.omni-feed-card {
  touch-action: manipulation; /* Optimize for common gestures */
}

/* Pull-to-refresh area */
.omni-pull-refresh {
  touch-action: pan-down; /* Enable pull-down gesture */
}
```

## Typography Responsive Scaling

### Fluid Typography
```css
/* Base font size scaling */
:root {
  --omni-font-scale: 1rem;
}

@media (min-width: 768px) {
  :root {
    --omni-font-scale: 1.125rem;
  }
}

@media (min-width: 1024px) {
  :root {
    --omni-font-scale: 1.25rem;
  }
}

/* Responsive headings */
.omni-heading-1 {
  font-size: clamp(2rem, 4vw + 1rem, 4rem);
  line-height: 1.2;
}

.omni-heading-2 {
  font-size: clamp(1.5rem, 3vw + 1rem, 3rem);
  line-height: 1.3;
}

.omni-heading-3 {
  font-size: clamp(1.25rem, 2vw + 1rem, 2.5rem);
  line-height: 1.4;
}

/* Body text scaling */
.omni-body-text {
  font-size: calc(var(--omni-font-scale) * 0.875);
  line-height: 1.6;
}

/* Mobile text adjustments */
@media (max-width: 767px) {
  .omni-body-text {
    font-size: 16px; /* Prevent zoom on iOS */
    line-height: 1.5;
  }
}
```

## Image and Media Responsive Design

### Responsive Images
```css
.omni-responsive-image {
  width: 100%;
  height: auto;
  max-width: 100%;
  border-radius: var(--omni-radius-lg);
}

/* Image containers */
.omni-image-container {
  position: relative;
  overflow: hidden;
  border-radius: var(--omni-radius-lg);
}

.omni-image-container img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

/* Gallery responsive grid */
.omni-image-gallery {
  display: grid;
  gap: var(--omni-space-2);
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
}

@media (min-width: 768px) {
  .omni-image-gallery {
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: var(--omni-space-3);
  }
}

@media (min-width: 1024px) {
  .omni-image-gallery {
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: var(--omni-space-4);
  }
}
```

### Video Responsive Design
```css
.omni-responsive-video {
  position: relative;
  width: 100%;
  padding-bottom: 56.25%; /* 16:9 aspect ratio */
  overflow: hidden;
  border-radius: var(--omni-radius-xl);
}

.omni-responsive-video video,
.omni-responsive-video iframe {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

/* Short-form vertical videos */
.omni-vertical-video {
  aspect-ratio: 9/16;
  max-height: 80vh;
  border-radius: var(--omni-radius-xl);
  overflow: hidden;
}

@media (max-width: 767px) {
  .omni-vertical-video {
    aspect-ratio: 9/16;
    height: 100vh;
    border-radius: 0;
  }
}
```

## Performance Optimizations

### Progressive Loading
```css
/* Skeleton loaders */
.omni-skeleton {
  background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
  background-size: 200% 100%;
  animation: omni-skeleton-loading 1.5s infinite;
}

@keyframes omni-skeleton-loading {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* Lazy loading placeholders */
.omni-lazy-placeholder {
  background: var(--omni-neutral-100);
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 200px;
  border-radius: var(--omni-radius-lg);
}

/* Content prioritization */
.omni-above-fold {
  /* Critical styles for above-the-fold content */
}

.omni-below-fold {
  /* Deferred styles for below-the-fold content */
}
```

### Reduced Motion Support
```css
@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}
```

## Dark Mode Responsive Considerations

### Theme-Aware Responsive Design
```css
/* Light mode responsive */
@media (prefers-color-scheme: light) {
  .omni-content-card {
    background: white;
    border: 1px solid var(--omni-neutral-200);
  }
}

/* Dark mode responsive */
@media (prefers-color-scheme: dark) {
  .omni-content-card {
    background: var(--omni-neutral-dark-100);
    border: 1px solid var(--omni-neutral-dark-300);
  }
}

/* Combined responsive and theme queries */
@media (max-width: 767px) and (prefers-color-scheme: dark) {
  .omni-mobile-nav {
    background: var(--omni-neutral-dark-50);
    border-top: 1px solid var(--omni-neutral-dark-300);
  }
}
```

## Testing and Validation

### Responsive Testing Checklist
- ✅ Test on actual devices, not just browser dev tools
- ✅ Verify touch targets meet 44px minimum
- ✅ Check text readability at all breakpoints
- ✅ Validate image loading and performance
- ✅ Test orientation changes
- ✅ Verify accessibility across all screen sizes
- ✅ Check form usability on mobile
- ✅ Validate navigation patterns
- ✅ Test performance on slower networks
- ✅ Verify dark mode responsiveness

### Device Testing Matrix
```
Mobile Phones:
- iPhone SE (375px)
- iPhone 12/13/14 (390px)
- iPhone 12/13/14 Plus (428px)
- Samsung Galaxy S22 (360px)
- Google Pixel 6 (393px)

Tablets:
- iPad (768px)
- iPad Air (820px)
- iPad Pro (1024px)
- Android Tablets (various)

Desktop:
- 13" MacBook (1280px)
- 15" MacBook (1440px)
- 1080p Monitor (1920px)
- 4K Monitor (3840px)
```

This comprehensive responsive design system ensures OmniSocial provides an optimal user experience across all devices while maintaining design consistency and performance.