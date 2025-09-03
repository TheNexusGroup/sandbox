# OmniSocial Component Library

## Component Library Philosophy

### Design System Goals
- **Consistency**: Unified look and feel across all platform modes
- **Accessibility**: WCAG 2.1 AA compliance for all components
- **Modularity**: Reusable components that can be composed together
- **Scalability**: Components that work across all breakpoints
- **Maintainability**: Clear documentation and implementation guidelines

### Component Hierarchy
```
Design System
├── Design Tokens (colors, typography, spacing)
├── Base Components (buttons, inputs, cards)
├── Composite Components (navigation, forms, feeds)
├── Layout Components (grids, containers, sections)
├── Platform-Specific Components (specialized widgets)
└── Template Components (page layouts, flows)
```

## Base Components

### 1. Button Components

#### Primary Button
```css
.omni-btn-primary {
  /* Base styles */
  background: var(--omni-primary-500);
  color: white;
  border: none;
  border-radius: var(--omni-radius-lg);
  padding: var(--omni-space-3) var(--omni-space-6);
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-base);
  font-weight: var(--omni-font-medium);
  line-height: 1.5;
  cursor: pointer;
  transition: all 0.2s ease;
  
  /* Accessibility */
  min-height: 44px;
  min-width: 44px;
}

.omni-btn-primary:hover {
  background: var(--omni-primary-600);
  transform: translateY(-1px);
  box-shadow: var(--omni-shadow);
}

.omni-btn-primary:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
}

.omni-btn-primary:active {
  transform: translateY(0);
  background: var(--omni-primary-700);
}

.omni-btn-primary:disabled {
  background: var(--omni-neutral-300);
  color: var(--omni-neutral-500);
  cursor: not-allowed;
  transform: none;
  box-shadow: none;
}

/* Size variants */
.omni-btn-primary.omni-btn-sm {
  padding: var(--omni-space-2) var(--omni-space-4);
  font-size: var(--omni-text-sm);
  min-height: 36px;
}

.omni-btn-primary.omni-btn-lg {
  padding: var(--omni-space-4) var(--omni-space-8);
  font-size: var(--omni-text-lg);
  min-height: 52px;
}
```

**Usage Guidelines:**
- Use for primary actions (Sign Up, Post, Send)
- Maximum one primary button per view/section
- Always include accessible button text
- Use loading states for async actions

**HTML Example:**
```html
<button class="omni-btn-primary" type="button">
  Create Account
</button>

<button class="omni-btn-primary" type="button" disabled aria-describedby="btn-help">
  Loading...
</button>
<span id="btn-help" class="omni-sr-only">Creating your account, please wait</span>
```

#### Secondary Button
```css
.omni-btn-secondary {
  background: transparent;
  color: var(--omni-primary-500);
  border: 2px solid var(--omni-primary-500);
  border-radius: var(--omni-radius-lg);
  padding: calc(var(--omni-space-3) - 2px) calc(var(--omni-space-6) - 2px);
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-base);
  font-weight: var(--omni-font-medium);
  cursor: pointer;
  transition: all 0.2s ease;
  min-height: 44px;
  min-width: 44px;
}

.omni-btn-secondary:hover {
  background: var(--omni-primary-50);
  border-color: var(--omni-primary-600);
  color: var(--omni-primary-600);
}

.omni-btn-secondary:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
}

.omni-btn-secondary:disabled {
  border-color: var(--omni-neutral-300);
  color: var(--omni-neutral-400);
  cursor: not-allowed;
}
```

#### Icon Button
```css
.omni-btn-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 44px;
  height: 44px;
  border: none;
  border-radius: var(--omni-radius-full);
  background: transparent;
  color: var(--omni-neutral-600);
  cursor: pointer;
  transition: all 0.2s ease;
  position: relative;
}

.omni-btn-icon:hover {
  background: var(--omni-neutral-100);
  color: var(--omni-neutral-700);
}

.omni-btn-icon:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
}

.omni-btn-icon .omni-icon {
  width: 20px;
  height: 20px;
}

/* Tooltip for icon buttons */
.omni-btn-icon::after {
  content: attr(aria-label);
  position: absolute;
  bottom: calc(100% + 8px);
  left: 50%;
  transform: translateX(-50%);
  background: var(--omni-neutral-800);
  color: white;
  padding: var(--omni-space-1) var(--omni-space-2);
  border-radius: var(--omni-radius);
  font-size: var(--omni-text-xs);
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
  transition: opacity 0.2s ease;
  z-index: 100;
}

.omni-btn-icon:hover::after,
.omni-btn-icon:focus::after {
  opacity: 1;
}
```

### 2. Input Components

#### Text Input
```css
.omni-input {
  width: 100%;
  padding: var(--omni-space-3) var(--omni-space-4);
  border: 2px solid var(--omni-neutral-300);
  border-radius: var(--omni-radius-lg);
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-base);
  line-height: 1.5;
  background: white;
  transition: all 0.2s ease;
  min-height: 44px;
}

.omni-input:focus {
  outline: none;
  border-color: var(--omni-primary-500);
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.1;
}

.omni-input::placeholder {
  color: var(--omni-neutral-400);
}

.omni-input:disabled {
  background: var(--omni-neutral-50);
  color: var(--omni-neutral-500);
  cursor: not-allowed;
}

.omni-input[aria-invalid="true"] {
  border-color: var(--omni-error);
}

.omni-input[aria-invalid="true"]:focus {
  box-shadow: 0 0 0 3px var(--omni-error) / 0.1;
}

/* Input with icon */
.omni-input-group {
  position: relative;
  display: flex;
  align-items: center;
}

.omni-input-icon {
  position: absolute;
  left: var(--omni-space-3);
  color: var(--omni-neutral-400);
  pointer-events: none;
}

.omni-input-group .omni-input {
  padding-left: calc(var(--omni-space-4) + 20px + var(--omni-space-2));
}

.omni-input-action {
  position: absolute;
  right: var(--omni-space-2);
  padding: var(--omni-space-1);
  border: none;
  background: transparent;
  color: var(--omni-neutral-400);
  cursor: pointer;
  border-radius: var(--omni-radius);
}

.omni-input-action:hover {
  color: var(--omni-neutral-600);
  background: var(--omni-neutral-100);
}
```

**Usage Guidelines:**
- Always include proper labels
- Use placeholder text sparingly
- Provide clear error messages
- Support keyboard navigation

**HTML Example:**
```html
<div class="omni-form-field">
  <label for="email" class="omni-form-label">Email Address</label>
  <div class="omni-input-group">
    <span class="omni-input-icon">📧</span>
    <input 
      type="email" 
      id="email" 
      class="omni-input" 
      placeholder="your@email.com"
      aria-describedby="email-error"
      aria-invalid="false"
    >
  </div>
  <div id="email-error" class="omni-form-error" aria-live="polite"></div>
</div>
```

#### Textarea
```css
.omni-textarea {
  width: 100%;
  padding: var(--omni-space-3) var(--omni-space-4);
  border: 2px solid var(--omni-neutral-300);
  border-radius: var(--omni-radius-lg);
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-base);
  line-height: 1.5;
  background: white;
  transition: all 0.2s ease;
  resize: vertical;
  min-height: 120px;
}

.omni-textarea:focus {
  outline: none;
  border-color: var(--omni-primary-500);
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.1;
}

/* Auto-expanding textarea */
.omni-textarea-auto {
  min-height: 44px;
  resize: none;
  overflow: hidden;
}
```

### 3. Card Components

#### Base Card
```css
.omni-card {
  background: white;
  border: 1px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-xl);
  box-shadow: var(--omni-shadow-sm);
  overflow: hidden;
  transition: all 0.2s ease;
}

.omni-card:hover {
  box-shadow: var(--omni-shadow-md);
  transform: translateY(-2px);
}

.omni-card-header {
  padding: var(--omni-space-4) var(--omni-space-6);
  border-bottom: 1px solid var(--omni-neutral-100);
  background: var(--omni-neutral-25);
}

.omni-card-body {
  padding: var(--omni-space-6);
}

.omni-card-footer {
  padding: var(--omni-space-4) var(--omni-space-6);
  border-top: 1px solid var(--omni-neutral-100);
  background: var(--omni-neutral-50);
  display: flex;
  align-items: center;
  justify-content: space-between;
}

/* Interactive card */
.omni-card-interactive {
  cursor: pointer;
  transition: all 0.2s ease;
}

.omni-card-interactive:hover {
  box-shadow: var(--omni-shadow-lg);
  transform: translateY(-4px);
}

.omni-card-interactive:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
}

/* Content card */
.omni-content-card {
  background: white;
  border: 1px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-xl);
  margin-bottom: var(--omni-space-4);
  overflow: hidden;
}

.omni-content-card-header {
  display: flex;
  align-items: center;
  gap: var(--omni-space-3);
  padding: var(--omni-space-4) var(--omni-space-6);
}

.omni-content-card-avatar {
  width: 48px;
  height: 48px;
  border-radius: var(--omni-radius-full);
  object-fit: cover;
}

.omni-content-card-meta {
  flex: 1;
  min-width: 0;
}

.omni-content-card-name {
  font-weight: var(--omni-font-semibold);
  color: var(--omni-neutral-800);
  margin-bottom: var(--omni-space-1);
}

.omni-content-card-time {
  font-size: var(--omni-text-sm);
  color: var(--omni-neutral-500);
}

.omni-content-card-body {
  padding: 0 var(--omni-space-6) var(--omni-space-4);
}

.omni-content-card-actions {
  display: flex;
  align-items: center;
  gap: var(--omni-space-4);
  padding: var(--omni-space-3) var(--omni-space-6);
  border-top: 1px solid var(--omni-neutral-100);
}

.omni-content-action {
  display: flex;
  align-items: center;
  gap: var(--omni-space-2);
  padding: var(--omni-space-2) var(--omni-space-3);
  border: none;
  background: transparent;
  color: var(--omni-neutral-600);
  border-radius: var(--omni-radius);
  cursor: pointer;
  transition: all 0.2s ease;
  font-size: var(--omni-text-sm);
}

.omni-content-action:hover {
  background: var(--omni-neutral-100);
  color: var(--omni-neutral-700);
}

.omni-content-action.active {
  color: var(--omni-primary-500);
}
```

### 4. Navigation Components

#### Tab Navigation
```css
.omni-tabs {
  display: flex;
  border-bottom: 2px solid var(--omni-neutral-200);
  background: white;
  overflow-x: auto;
  scrollbar-width: none;
  -ms-overflow-style: none;
}

.omni-tabs::-webkit-scrollbar {
  display: none;
}

.omni-tab {
  padding: var(--omni-space-4) var(--omni-space-6);
  background: none;
  border: none;
  border-bottom: 2px solid transparent;
  font-family: var(--omni-font-primary);
  font-weight: var(--omni-font-medium);
  font-size: var(--omni-text-base);
  color: var(--omni-neutral-600);
  cursor: pointer;
  transition: all 0.2s ease;
  white-space: nowrap;
  min-height: 44px;
  position: relative;
}

.omni-tab:hover {
  color: var(--omni-primary-500);
  background: var(--omni-primary-25);
}

.omni-tab:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
  border-radius: var(--omni-radius);
}

.omni-tab[aria-selected="true"] {
  color: var(--omni-primary-500);
  border-bottom-color: var(--omni-primary-500);
  background: var(--omni-primary-25);
}

.omni-tab-content {
  padding: var(--omni-space-6) 0;
}

/* Mobile tab adaptation */
@media (max-width: 767px) {
  .omni-tabs {
    padding: 0 var(--omni-space-4);
    gap: var(--omni-space-2);
  }
  
  .omni-tab {
    padding: var(--omni-space-3) var(--omni-space-4);
    font-size: var(--omni-text-sm);
  }
}
```

#### Breadcrumb Navigation
```css
.omni-breadcrumb {
  display: flex;
  align-items: center;
  gap: var(--omni-space-2);
  margin-bottom: var(--omni-space-4);
  font-size: var(--omni-text-sm);
  color: var(--omni-neutral-600);
  flex-wrap: wrap;
}

.omni-breadcrumb-item {
  display: flex;
  align-items: center;
  gap: var(--omni-space-2);
}

.omni-breadcrumb-link {
  color: var(--omni-primary-500);
  text-decoration: none;
  padding: var(--omni-space-1) var(--omni-space-2);
  border-radius: var(--omni-radius);
  transition: all 0.2s ease;
}

.omni-breadcrumb-link:hover {
  background: var(--omni-primary-50);
  text-decoration: underline;
}

.omni-breadcrumb-link:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
}

.omni-breadcrumb-separator {
  color: var(--omni-neutral-400);
}

.omni-breadcrumb-current {
  color: var(--omni-neutral-700);
  font-weight: var(--omni-font-medium);
}
```

### 5. Avatar Components

#### User Avatar
```css
.omni-avatar {
  border-radius: var(--omni-radius-full);
  object-fit: cover;
  border: 2px solid var(--omni-neutral-200);
  background: var(--omni-neutral-100);
  position: relative;
  flex-shrink: 0;
}

/* Size variants */
.omni-avatar-xs { width: 24px; height: 24px; }
.omni-avatar-sm { width: 32px; height: 32px; }
.omni-avatar { width: 40px; height: 40px; }
.omni-avatar-lg { width: 56px; height: 56px; }
.omni-avatar-xl { width: 80px; height: 80px; }
.omni-avatar-2xl { width: 120px; height: 120px; }

/* Status indicator */
.omni-avatar-with-status {
  position: relative;
}

.omni-avatar-status {
  position: absolute;
  bottom: 0;
  right: 0;
  width: 12px;
  height: 12px;
  border-radius: var(--omni-radius-full);
  border: 2px solid white;
}

.omni-avatar-status.online { background: var(--omni-success); }
.omni-avatar-status.away { background: var(--omni-warning); }
.omni-avatar-status.busy { background: var(--omni-error); }
.omni-avatar-status.offline { background: var(--omni-neutral-400); }

/* Avatar group */
.omni-avatar-group {
  display: flex;
  align-items: center;
}

.omni-avatar-group .omni-avatar {
  margin-left: calc(var(--omni-space-2) * -1);
  border: 3px solid white;
  z-index: 1;
}

.omni-avatar-group .omni-avatar:first-child {
  margin-left: 0;
  z-index: 3;
}

.omni-avatar-group .omni-avatar:nth-child(2) {
  z-index: 2;
}

/* Initials fallback */
.omni-avatar-initials {
  display: flex;
  align-items: center;
  justify-content: center;
  background: var(--omni-primary-500);
  color: white;
  font-weight: var(--omni-font-semibold);
  text-transform: uppercase;
}
```

### 6. Badge Components

#### Status Badges
```css
.omni-badge {
  display: inline-flex;
  align-items: center;
  gap: var(--omni-space-1);
  padding: var(--omni-space-1) var(--omni-space-2);
  border-radius: var(--omni-radius-full);
  font-size: var(--omni-text-xs);
  font-weight: var(--omni-font-medium);
  line-height: 1;
  white-space: nowrap;
}

/* Variant colors */
.omni-badge-primary {
  background: var(--omni-primary-100);
  color: var(--omni-primary-700);
}

.omni-badge-secondary {
  background: var(--omni-secondary-100);
  color: var(--omni-secondary-700);
}

.omni-badge-success {
  background: var(--omni-success-light);
  color: var(--omni-success);
}

.omni-badge-warning {
  background: var(--omni-warning-light);
  color: var(--omni-warning);
}

.omni-badge-error {
  background: var(--omni-error-light);
  color: var(--omni-error);
}

.omni-badge-neutral {
  background: var(--omni-neutral-100);
  color: var(--omni-neutral-700);
}

/* Size variants */
.omni-badge-sm {
  padding: calc(var(--omni-space-1) / 2) var(--omni-space-1);
  font-size: 10px;
}

.omni-badge-lg {
  padding: var(--omni-space-2) var(--omni-space-3);
  font-size: var(--omni-text-sm);
}

/* Notification badge */
.omni-badge-notification {
  position: absolute;
  top: -4px;
  right: -4px;
  min-width: 20px;
  height: 20px;
  background: var(--omni-error);
  color: white;
  border: 2px solid white;
  font-size: 10px;
  font-weight: var(--omni-font-bold);
}
```

## Composite Components

### 1. Post/Content Card
```css
.omni-post-card {
  background: white;
  border: 1px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-xl);
  margin-bottom: var(--omni-space-4);
  overflow: hidden;
  transition: all 0.2s ease;
}

.omni-post-card:hover {
  box-shadow: var(--omni-shadow);
}

.omni-post-header {
  display: flex;
  align-items: center;
  gap: var(--omni-space-3);
  padding: var(--omni-space-4) var(--omni-space-6);
}

.omni-post-author {
  flex: 1;
  min-width: 0;
}

.omni-post-author-name {
  font-weight: var(--omni-font-semibold);
  color: var(--omni-neutral-800);
  text-decoration: none;
  margin-bottom: var(--omni-space-1);
  display: block;
}

.omni-post-author-name:hover {
  color: var(--omni-primary-500);
  text-decoration: underline;
}

.omni-post-meta {
  display: flex;
  align-items: center;
  gap: var(--omni-space-2);
  font-size: var(--omni-text-sm);
  color: var(--omni-neutral-500);
}

.omni-post-time {
  text-decoration: none;
  color: inherit;
}

.omni-post-time:hover {
  text-decoration: underline;
}

.omni-post-privacy {
  display: flex;
  align-items: center;
  gap: var(--omni-space-1);
}

.omni-post-content {
  padding: 0 var(--omni-space-6) var(--omni-space-4);
}

.omni-post-text {
  margin-bottom: var(--omni-space-4);
  line-height: 1.6;
  color: var(--omni-neutral-700);
}

.omni-post-text:last-child {
  margin-bottom: 0;
}

.omni-post-media {
  margin-top: var(--omni-space-4);
  border-radius: var(--omni-radius-lg);
  overflow: hidden;
}

.omni-post-image {
  width: 100%;
  height: auto;
  display: block;
}

.omni-post-actions {
  display: flex;
  align-items: center;
  gap: var(--omni-space-1);
  padding: var(--omni-space-3) var(--omni-space-6);
  border-top: 1px solid var(--omni-neutral-100);
}

.omni-post-action {
  display: flex;
  align-items: center;
  gap: var(--omni-space-2);
  padding: var(--omni-space-2) var(--omni-space-3);
  border: none;
  background: transparent;
  color: var(--omni-neutral-600);
  border-radius: var(--omni-radius);
  cursor: pointer;
  transition: all 0.2s ease;
  font-size: var(--omni-text-sm);
  min-height: 36px;
}

.omni-post-action:hover {
  background: var(--omni-neutral-100);
  color: var(--omni-neutral-700);
}

.omni-post-action:focus {
  outline: none;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.3;
}

.omni-post-action.active {
  color: var(--omni-primary-500);
  background: var(--omni-primary-25);
}

.omni-post-action-count {
  font-weight: var(--omni-font-medium);
  min-width: 20px;
  text-align: left;
}
```

### 2. Search Component
```css
.omni-search {
  position: relative;
  width: 100%;
  max-width: 600px;
}

.omni-search-input {
  width: 100%;
  padding: var(--omni-space-3) var(--omni-space-4);
  padding-left: calc(var(--omni-space-4) + 24px + var(--omni-space-2));
  border: 2px solid var(--omni-neutral-300);
  border-radius: var(--omni-radius-full);
  font-size: var(--omni-text-base);
  background: var(--omni-neutral-50);
  transition: all 0.2s ease;
}

.omni-search-input:focus {
  outline: none;
  border-color: var(--omni-primary-500);
  background: white;
  box-shadow: 0 0 0 3px var(--omni-primary-500) / 0.1;
}

.omni-search-icon {
  position: absolute;
  left: var(--omni-space-4);
  top: 50%;
  transform: translateY(-50%);
  color: var(--omni-neutral-400);
  pointer-events: none;
}

.omni-search-clear {
  position: absolute;
  right: var(--omni-space-2);
  top: 50%;
  transform: translateY(-50%);
  width: 32px;
  height: 32px;
  border: none;
  background: transparent;
  color: var(--omni-neutral-400);
  border-radius: var(--omni-radius-full);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  transition: all 0.2s ease;
}

.omni-search:focus-within .omni-search-clear,
.omni-search.has-value .omni-search-clear {
  opacity: 1;
}

.omni-search-clear:hover {
  background: var(--omni-neutral-100);
  color: var(--omni-neutral-600);
}

/* Search results dropdown */
.omni-search-results {
  position: absolute;
  top: calc(100% + 4px);
  left: 0;
  right: 0;
  background: white;
  border: 1px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-xl);
  box-shadow: var(--omni-shadow-lg);
  max-height: 400px;
  overflow-y: auto;
  z-index: 100;
}

.omni-search-result {
  display: flex;
  align-items: center;
  gap: var(--omni-space-3);
  padding: var(--omni-space-3) var(--omni-space-4);
  border: none;
  background: none;
  width: 100%;
  text-align: left;
  cursor: pointer;
  transition: background 0.2s ease;
}

.omni-search-result:hover,
.omni-search-result:focus {
  background: var(--omni-neutral-50);
  outline: none;
}

.omni-search-result:first-child {
  border-radius: var(--omni-radius-xl) var(--omni-radius-xl) 0 0;
}

.omni-search-result:last-child {
  border-radius: 0 0 var(--omni-radius-xl) var(--omni-radius-xl);
}

.omni-search-result-text {
  flex: 1;
  min-width: 0;
}

.omni-search-result-title {
  font-weight: var(--omni-font-medium);
  color: var(--omni-neutral-800);
  margin-bottom: var(--omni-space-1);
}

.omni-search-result-subtitle {
  font-size: var(--omni-text-sm);
  color: var(--omni-neutral-600);
}

.omni-search-result-type {
  font-size: var(--omni-text-xs);
  color: var(--omni-neutral-500);
  text-transform: uppercase;
  letter-spacing: 0.05em;
}
```

## Usage Guidelines

### Component Documentation Template
```markdown
## Component Name

### Purpose
Brief description of what the component does and when to use it.

### Accessibility Features
- Keyboard navigation support
- Screen reader compatibility
- ARIA attributes
- Color contrast compliance
- Touch target requirements

### Props/Classes
| Class | Purpose | Required |
|-------|---------|----------|
| .omni-component | Base component class | Yes |
| .omni-component-modifier | Variant modifier | No |

### HTML Structure
```html
<div class="omni-component">
  <!-- Component markup -->
</div>
```

### CSS Variables
- `--omni-component-color`: Component color
- `--omni-component-size`: Component size

### Examples
Basic usage, variants, and responsive behavior examples.

### Do's and Don'ts
- ✅ Do: Best practices
- ❌ Don't: What to avoid
```

### Component Testing Guidelines
```css
/* Each component should be tested for: */
.omni-component {
  /* 1. Keyboard navigation */
  /* 2. Screen reader compatibility */
  /* 3. High contrast mode */
  /* 4. Reduced motion */
  /* 5. Touch accessibility */
  /* 6. Responsive behavior */
  /* 7. Dark mode compatibility */
}
```

### Implementation Checklist
- [ ] Component follows design tokens
- [ ] Accessibility requirements met
- [ ] Responsive design implemented
- [ ] Dark mode support added
- [ ] Documentation created
- [ ] Examples provided
- [ ] Testing completed
- [ ] Code review passed

This comprehensive component library ensures consistency, accessibility, and maintainability across the entire OmniSocial platform while providing clear guidance for implementation and usage.