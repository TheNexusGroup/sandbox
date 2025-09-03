# OmniSocial Design System

## Design Principles

### Brand Identity
- **Unified**: One cohesive experience across all platform modes
- **Adaptive**: Contextual interfaces that adapt to user needs
- **Inclusive**: Accessible design for all users
- **Authentic**: Genuine connections and meaningful interactions
- **Empowering**: Tools that amplify user creativity and productivity

## Color System

### Primary Color Palette
```css
/* Brand Colors */
--omni-primary-500: #6366f1;        /* Indigo - Primary brand */
--omni-primary-400: #818cf8;        /* Lighter primary */
--omni-primary-600: #4f46e5;        /* Darker primary */
--omni-primary-700: #3730a3;        /* Even darker primary */

/* Secondary Colors */
--omni-secondary-500: #ec4899;       /* Pink - Accent/Creative */
--omni-secondary-400: #f472b6;       /* Lighter secondary */
--omni-secondary-600: #db2777;       /* Darker secondary */

/* Tertiary Colors */
--omni-tertiary-500: #10b981;        /* Emerald - Success/Professional */
--omni-tertiary-400: #34d399;        /* Lighter tertiary */
--omni-tertiary-600: #059669;        /* Darker tertiary */
```

### Neutral Color Palette
```css
/* Light Mode */
--omni-neutral-50: #f9fafb;          /* Background light */
--omni-neutral-100: #f3f4f6;         /* Surface light */
--omni-neutral-200: #e5e7eb;         /* Border light */
--omni-neutral-300: #d1d5db;         /* Border medium */
--omni-neutral-400: #9ca3af;         /* Text muted */
--omni-neutral-500: #6b7280;         /* Text secondary */
--omni-neutral-600: #4b5563;         /* Text primary */
--omni-neutral-700: #374151;         /* Text strong */
--omni-neutral-800: #1f2937;         /* Text strongest */
--omni-neutral-900: #111827;         /* Almost black */

/* Dark Mode */
--omni-neutral-dark-50: #111827;     /* Background dark */
--omni-neutral-dark-100: #1f2937;    /* Surface dark */
--omni-neutral-dark-200: #374151;    /* Border dark */
--omni-neutral-dark-300: #4b5563;    /* Border medium dark */
--omni-neutral-dark-400: #6b7280;    /* Text muted dark */
--omni-neutral-dark-500: #9ca3af;    /* Text secondary dark */
--omni-neutral-dark-600: #d1d5db;    /* Text primary dark */
--omni-neutral-dark-700: #e5e7eb;    /* Text strong dark */
--omni-neutral-dark-800: #f3f4f6;    /* Text strongest dark */
--omni-neutral-dark-900: #f9fafb;    /* Almost white */
```

### Semantic Color System
```css
/* Status Colors */
--omni-success: #10b981;             /* Success states */
--omni-success-light: #d1fae5;       /* Success background */
--omni-warning: #f59e0b;             /* Warning states */
--omni-warning-light: #fef3c7;       /* Warning background */
--omni-error: #ef4444;               /* Error states */
--omni-error-light: #fee2e2;         /* Error background */
--omni-info: #3b82f6;                /* Information states */
--omni-info-light: #dbeafe;          /* Information background */
```

### Platform Mode Colors
```css
/* Personal Mode */
--omni-personal: #6366f1;            /* Primary indigo */
--omni-personal-light: #e0e7ff;      /* Light indigo */

/* Professional Mode */
--omni-professional: #0ea5e9;        /* Professional blue */
--omni-professional-light: #e0f2fe;  /* Light blue */

/* Entertainment Mode */
--omni-entertainment: #ec4899;        /* Creative pink */
--omni-entertainment-light: #fdf2f8; /* Light pink */

/* Community Mode */
--omni-community: #10b981;           /* Community green */
--omni-community-light: #d1fae5;     /* Light green */

/* Creator Mode */
--omni-creator: #f59e0b;             /* Creator orange */
--omni-creator-light: #fef3c7;       /* Light orange */
```

## Typography System

### Font Families
```css
/* Primary Font Stack */
--omni-font-primary: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen', 'Ubuntu', 'Cantarell', sans-serif;

/* Secondary Font (Headers/Display) */
--omni-font-secondary: 'Poppins', -apple-system, BlinkMacSystemFont, sans-serif;

/* Monospace Font (Code/Data) */
--omni-font-mono: 'JetBrains Mono', 'Fira Code', 'Monaco', 'Consolas', monospace;
```

### Type Scale
```css
/* Font Sizes */
--omni-text-xs: 0.75rem;     /* 12px */
--omni-text-sm: 0.875rem;    /* 14px */
--omni-text-base: 1rem;      /* 16px */
--omni-text-lg: 1.125rem;    /* 18px */
--omni-text-xl: 1.25rem;     /* 20px */
--omni-text-2xl: 1.5rem;     /* 24px */
--omni-text-3xl: 1.875rem;   /* 30px */
--omni-text-4xl: 2.25rem;    /* 36px */
--omni-text-5xl: 3rem;       /* 48px */
--omni-text-6xl: 3.75rem;    /* 60px */

/* Line Heights */
--omni-leading-tight: 1.25;
--omni-leading-normal: 1.5;
--omni-leading-relaxed: 1.625;
--omni-leading-loose: 2;

/* Font Weights */
--omni-font-thin: 100;
--omni-font-light: 300;
--omni-font-normal: 400;
--omni-font-medium: 500;
--omni-font-semibold: 600;
--omni-font-bold: 700;
--omni-font-extrabold: 800;
--omni-font-black: 900;
```

### Typography Hierarchy
```css
/* Display Text */
.omni-display-1 {
  font-family: var(--omni-font-secondary);
  font-size: var(--omni-text-6xl);
  font-weight: var(--omni-font-bold);
  line-height: var(--omni-leading-tight);
}

.omni-display-2 {
  font-family: var(--omni-font-secondary);
  font-size: var(--omni-text-5xl);
  font-weight: var(--omni-font-bold);
  line-height: var(--omni-leading-tight);
}

/* Headings */
.omni-h1 {
  font-family: var(--omni-font-secondary);
  font-size: var(--omni-text-4xl);
  font-weight: var(--omni-font-semibold);
  line-height: var(--omni-leading-tight);
}

.omni-h2 {
  font-family: var(--omni-font-secondary);
  font-size: var(--omni-text-3xl);
  font-weight: var(--omni-font-semibold);
  line-height: var(--omni-leading-tight);
}

.omni-h3 {
  font-family: var(--omni-font-secondary);
  font-size: var(--omni-text-2xl);
  font-weight: var(--omni-font-medium);
  line-height: var(--omni-leading-normal);
}

.omni-h4 {
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-xl);
  font-weight: var(--omni-font-medium);
  line-height: var(--omni-leading-normal);
}

/* Body Text */
.omni-body-lg {
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-lg);
  font-weight: var(--omni-font-normal);
  line-height: var(--omni-leading-relaxed);
}

.omni-body {
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-base);
  font-weight: var(--omni-font-normal);
  line-height: var(--omni-leading-normal);
}

.omni-body-sm {
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-sm);
  font-weight: var(--omni-font-normal);
  line-height: var(--omni-leading-normal);
}

/* Utility Text */
.omni-caption {
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-xs);
  font-weight: var(--omni-font-medium);
  line-height: var(--omni-leading-normal);
}

.omni-label {
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-sm);
  font-weight: var(--omni-font-medium);
  line-height: var(--omni-leading-normal);
}
```

## Spacing System

### Spacing Scale
```css
/* Base unit: 4px */
--omni-space-0: 0;
--omni-space-1: 0.25rem;    /* 4px */
--omni-space-2: 0.5rem;     /* 8px */
--omni-space-3: 0.75rem;    /* 12px */
--omni-space-4: 1rem;       /* 16px */
--omni-space-5: 1.25rem;    /* 20px */
--omni-space-6: 1.5rem;     /* 24px */
--omni-space-8: 2rem;       /* 32px */
--omni-space-10: 2.5rem;    /* 40px */
--omni-space-12: 3rem;      /* 48px */
--omni-space-16: 4rem;      /* 64px */
--omni-space-20: 5rem;      /* 80px */
--omni-space-24: 6rem;      /* 96px */
--omni-space-32: 8rem;      /* 128px */
--omni-space-40: 10rem;     /* 160px */
--omni-space-48: 12rem;     /* 192px */
--omni-space-56: 14rem;     /* 224px */
--omni-space-64: 16rem;     /* 256px */
```

### Component Spacing Guidelines
```css
/* Content Spacing */
--omni-content-gap-xs: var(--omni-space-2);    /* 8px */
--omni-content-gap-sm: var(--omni-space-3);    /* 12px */
--omni-content-gap: var(--omni-space-4);       /* 16px */
--omni-content-gap-lg: var(--omni-space-6);    /* 24px */
--omni-content-gap-xl: var(--omni-space-8);    /* 32px */

/* Section Spacing */
--omni-section-gap: var(--omni-space-12);      /* 48px */
--omni-section-gap-lg: var(--omni-space-16);   /* 64px */
--omni-section-gap-xl: var(--omni-space-24);   /* 96px */

/* Component Padding */
--omni-padding-xs: var(--omni-space-2);        /* 8px */
--omni-padding-sm: var(--omni-space-3);        /* 12px */
--omni-padding: var(--omni-space-4);           /* 16px */
--omni-padding-lg: var(--omni-space-6);        /* 24px */
--omni-padding-xl: var(--omni-space-8);        /* 32px */
```

## Border Radius System

```css
--omni-radius-none: 0;
--omni-radius-sm: 0.125rem;     /* 2px */
--omni-radius: 0.25rem;         /* 4px */
--omni-radius-md: 0.375rem;     /* 6px */
--omni-radius-lg: 0.5rem;       /* 8px */
--omni-radius-xl: 0.75rem;      /* 12px */
--omni-radius-2xl: 1rem;        /* 16px */
--omni-radius-3xl: 1.5rem;      /* 24px */
--omni-radius-full: 9999px;     /* Fully rounded */
```

## Shadow System

```css
/* Elevation Shadows */
--omni-shadow-xs: 0 1px 2px 0 rgb(0 0 0 / 0.05);
--omni-shadow-sm: 0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1);
--omni-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
--omni-shadow-md: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);
--omni-shadow-lg: 0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1);
--omni-shadow-xl: 0 25px 50px -12px rgb(0 0 0 / 0.25);
--omni-shadow-2xl: 0 25px 50px -12px rgb(0 0 0 / 0.25);

/* Inner Shadow */
--omni-shadow-inner: inset 0 2px 4px 0 rgb(0 0 0 / 0.05);

/* Focus Shadow */
--omni-shadow-focus: 0 0 0 3px var(--omni-primary-500) / 0.1;

/* Colored Shadows for Platform Modes */
--omni-shadow-personal: 0 4px 14px 0 var(--omni-personal) / 0.15;
--omni-shadow-professional: 0 4px 14px 0 var(--omni-professional) / 0.15;
--omni-shadow-entertainment: 0 4px 14px 0 var(--omni-entertainment) / 0.15;
--omni-shadow-community: 0 4px 14px 0 var(--omni-community) / 0.15;
```

## Component System

### Button Components

#### Primary Buttons
```css
.omni-btn-primary {
  background: var(--omni-primary-500);
  color: white;
  border: none;
  padding: var(--omni-space-3) var(--omni-space-6);
  border-radius: var(--omni-radius-lg);
  font-family: var(--omni-font-primary);
  font-weight: var(--omni-font-medium);
  font-size: var(--omni-text-base);
  transition: all 0.2s ease;
  cursor: pointer;
}

.omni-btn-primary:hover {
  background: var(--omni-primary-600);
  box-shadow: var(--omni-shadow);
}

.omni-btn-primary:focus {
  outline: none;
  box-shadow: var(--omni-shadow-focus);
}

.omni-btn-primary:disabled {
  background: var(--omni-neutral-300);
  cursor: not-allowed;
}
```

#### Secondary Buttons
```css
.omni-btn-secondary {
  background: transparent;
  color: var(--omni-primary-500);
  border: 2px solid var(--omni-primary-500);
  padding: calc(var(--omni-space-3) - 2px) calc(var(--omni-space-6) - 2px);
  border-radius: var(--omni-radius-lg);
  font-family: var(--omni-font-primary);
  font-weight: var(--omni-font-medium);
  font-size: var(--omni-text-base);
  transition: all 0.2s ease;
  cursor: pointer;
}

.omni-btn-secondary:hover {
  background: var(--omni-primary-50);
  border-color: var(--omni-primary-600);
}
```

#### Ghost Buttons
```css
.omni-btn-ghost {
  background: transparent;
  color: var(--omni-neutral-600);
  border: none;
  padding: var(--omni-space-3) var(--omni-space-6);
  border-radius: var(--omni-radius-lg);
  font-family: var(--omni-font-primary);
  font-weight: var(--omni-font-medium);
  font-size: var(--omni-text-base);
  transition: all 0.2s ease;
  cursor: pointer;
}

.omni-btn-ghost:hover {
  background: var(--omni-neutral-100);
  color: var(--omni-neutral-700);
}
```

### Input Components

#### Text Input
```css
.omni-input {
  width: 100%;
  padding: var(--omni-space-3) var(--omni-space-4);
  border: 2px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-lg);
  font-family: var(--omni-font-primary);
  font-size: var(--omni-text-base);
  transition: all 0.2s ease;
}

.omni-input:focus {
  outline: none;
  border-color: var(--omni-primary-500);
  box-shadow: var(--omni-shadow-focus);
}

.omni-input::placeholder {
  color: var(--omni-neutral-400);
}

.omni-input:disabled {
  background: var(--omni-neutral-50);
  color: var(--omni-neutral-400);
  cursor: not-allowed;
}
```

### Card Components

#### Base Card
```css
.omni-card {
  background: white;
  border: 1px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-xl);
  padding: var(--omni-space-6);
  box-shadow: var(--omni-shadow-sm);
  transition: all 0.2s ease;
}

.omni-card:hover {
  box-shadow: var(--omni-shadow-md);
  transform: translateY(-2px);
}
```

#### Content Card
```css
.omni-content-card {
  background: white;
  border: 1px solid var(--omni-neutral-200);
  border-radius: var(--omni-radius-xl);
  overflow: hidden;
  transition: all 0.2s ease;
}

.omni-content-card-header {
  padding: var(--omni-space-4) var(--omni-space-6);
  border-bottom: 1px solid var(--omni-neutral-100);
}

.omni-content-card-body {
  padding: var(--omni-space-6);
}

.omni-content-card-footer {
  padding: var(--omni-space-4) var(--omni-space-6);
  border-top: 1px solid var(--omni-neutral-100);
  background: var(--omni-neutral-50);
}
```

### Navigation Components

#### Tab Navigation
```css
.omni-tabs {
  display: flex;
  border-bottom: 2px solid var(--omni-neutral-200);
}

.omni-tab {
  padding: var(--omni-space-4) var(--omni-space-6);
  background: none;
  border: none;
  border-bottom: 2px solid transparent;
  font-family: var(--omni-font-primary);
  font-weight: var(--omni-font-medium);
  color: var(--omni-neutral-600);
  cursor: pointer;
  transition: all 0.2s ease;
}

.omni-tab:hover {
  color: var(--omni-primary-500);
}

.omni-tab.active {
  color: var(--omni-primary-500);
  border-bottom-color: var(--omni-primary-500);
}
```

### Avatar Components

```css
.omni-avatar {
  border-radius: var(--omni-radius-full);
  object-fit: cover;
  border: 2px solid var(--omni-neutral-200);
}

.omni-avatar-xs { width: 24px; height: 24px; }
.omni-avatar-sm { width: 32px; height: 32px; }
.omni-avatar { width: 40px; height: 40px; }
.omni-avatar-lg { width: 56px; height: 56px; }
.omni-avatar-xl { width: 80px; height: 80px; }
.omni-avatar-2xl { width: 120px; height: 120px; }
```

### Badge Components

```css
.omni-badge {
  display: inline-flex;
  align-items: center;
  padding: var(--omni-space-1) var(--omni-space-2);
  border-radius: var(--omni-radius-full);
  font-size: var(--omni-text-xs);
  font-weight: var(--omni-font-medium);
  line-height: 1;
}

.omni-badge-primary {
  background: var(--omni-primary-100);
  color: var(--omni-primary-700);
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
```

## Animation System

### Transition Durations
```css
--omni-duration-fast: 150ms;
--omni-duration: 250ms;
--omni-duration-slow: 350ms;
--omni-duration-slower: 500ms;
```

### Easing Functions
```css
--omni-ease: cubic-bezier(0.4, 0, 0.2, 1);
--omni-ease-in: cubic-bezier(0.4, 0, 1, 1);
--omni-ease-out: cubic-bezier(0, 0, 0.2, 1);
--omni-ease-in-out: cubic-bezier(0.4, 0, 0.2, 1);
```

### Common Animations
```css
@keyframes omni-fade-in {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes omni-slide-up {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes omni-scale-in {
  from {
    opacity: 0;
    transform: scale(0.95);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}

.omni-animate-fade-in {
  animation: omni-fade-in var(--omni-duration) var(--omni-ease);
}

.omni-animate-slide-up {
  animation: omni-slide-up var(--omni-duration) var(--omni-ease);
}

.omni-animate-scale-in {
  animation: omni-scale-in var(--omni-duration) var(--omni-ease);
}
```

## Dark Mode Support

### CSS Custom Property Strategy
```css
/* Automatic theme switching */
@media (prefers-color-scheme: dark) {
  :root {
    --omni-bg-primary: var(--omni-neutral-dark-50);
    --omni-bg-secondary: var(--omni-neutral-dark-100);
    --omni-text-primary: var(--omni-neutral-dark-800);
    --omni-text-secondary: var(--omni-neutral-dark-600);
    --omni-border: var(--omni-neutral-dark-200);
  }
}

/* Manual theme toggle */
[data-theme="dark"] {
  --omni-bg-primary: var(--omni-neutral-dark-50);
  --omni-bg-secondary: var(--omni-neutral-dark-100);
  --omni-text-primary: var(--omni-neutral-dark-800);
  --omni-text-secondary: var(--omni-neutral-dark-600);
  --omni-border: var(--omni-neutral-dark-200);
}
```