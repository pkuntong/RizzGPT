# RizzGPT Monorepo 🚀

A comprehensive AI dating coach application with native iOS app and web platform.

## 📁 Project Structure

```
RizzGPT/
├── apps/
│   ├── ios/                    # Native iOS App (Swift/SwiftUI)
│   │   ├── RizzGPT/            # iOS source code
│   │   └── RizzGPT.xcodeproj   # Xcode project
│   └── web/                     # Next.js Web App
│       ├── src/                 # React source code
│       ├── package.json        # Web dependencies
│       └── next.config.js      # Next.js config
├── packages/
│   ├── shared-types/           # Shared TypeScript types
│   ├── shared-utils/           # Shared utility functions
│   └── shared-api/              # Shared API client
├── supabase/                   # Backend database & auth
└── package.json                # Root workspace config
```

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- Xcode (for iOS development)
- iOS Simulator

### Installation
```bash
# Install all dependencies
npm install

# Build all packages
npm run build
```

### Development

#### iOS App
```bash
# Open in Xcode
open apps/ios/RizzGPT.xcodeproj

# Or build from command line
npm run ios:dev
```

#### Web App
```bash
# Start development server
npm run web:dev

# Build for production
npm run web:build
```

#### All Apps
```bash
# Start all development servers
npm run dev

# Build all projects
npm run build
```

## 📱 Apps

### iOS App (Native)
- **Technology**: Swift, SwiftUI
- **Features**: Native camera, Face ID, push notifications
- **Target**: App Store distribution
- **Location**: `apps/ios/`

### Web App (Next.js)
- **Technology**: React, Next.js, TypeScript, Tailwind CSS
- **Features**: Responsive design, SEO optimized
- **Target**: Web browsers, PWA
- **Location**: `apps/web/`

## 📦 Shared Packages

### @rizzgpt/shared-types
- TypeScript type definitions
- Shared interfaces and enums
- Used by both iOS and web apps

### @rizzgpt/shared-utils
- Utility functions
- Business logic
- Validation helpers
- Date/time utilities

### @rizzgpt/shared-api
- Supabase client configuration
- API wrapper functions
- Authentication helpers
- Database operations

## 🗄️ Backend (Supabase)

- **Database**: PostgreSQL
- **Authentication**: Supabase Auth
- **Real-time**: Supabase Realtime
- **Storage**: Supabase Storage
- **Location**: `supabase/`

## 🛠️ Development Workflow

### Adding New Features
1. **Define types** in `packages/shared-types`
2. **Add utilities** in `packages/shared-utils`
3. **Update API** in `packages/shared-api`
4. **Implement in iOS** app
5. **Implement in web** app
6. **Test across platforms**

### Building Packages
```bash
# Build specific package
cd packages/shared-types && npm run build

# Build all packages
npm run build
```

### Testing
```bash
# Run all tests
npm run test

# Run specific app tests
cd apps/web && npm run test
```

## 📋 Available Scripts

| Script | Description |
|--------|-------------|
| `npm run dev` | Start all development servers |
| `npm run build` | Build all projects |
| `npm run lint` | Lint all projects |
| `npm run test` | Run all tests |
| `npm run clean` | Clean all build artifacts |
| `npm run ios:dev` | Build iOS app |
| `npm run ios:run` | Run iOS app in simulator |
| `npm run web:dev` | Start web development server |
| `npm run web:build` | Build web app for production |

## 🔧 Configuration

### Environment Variables

Create `.env.local` files in each app:

#### Web App (`apps/web/.env.local`)
```
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
```

#### iOS App
Configure in Xcode project settings or `apps/ios/RizzGPT/Config.swift`

## 🚀 Deployment

### iOS App
1. Build in Xcode
2. Archive for App Store
3. Submit to App Store Connect

### Web App
1. Build: `npm run web:build`
2. Deploy to Vercel, Netlify, or your preferred platform

## 🤝 Contributing

1. Create feature branch
2. Make changes across relevant apps/packages
3. Test on both iOS and web
4. Submit pull request

## 📄 License

MIT License - see LICENSE file for details
