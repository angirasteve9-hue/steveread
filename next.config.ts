import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  // Enable experimental features
  experimental: {
    // Use new build system for faster builds
    turbopack: false, // Set to true if using turbopack (faster, but less stable)
  },

  // Image optimization
  images: {
    domains: [
      'supabase-cdn',
      'your-domain.com',
    ],
    formats: ['image/avif', 'image/webp'],
  },

  // Redirect HTTP to HTTPS in production
  async redirects() {
    return process.env.NODE_ENV === 'production'
      ? [
          {
            source: '/:path*',
            destination: 'https://:host/:path*',
            permanent: true,
          },
        ]
      : [];
  },

  // Security headers
  async headers() {
    return [
      {
        source: '/:path*',
        headers: [
          {
            key: 'X-Content-Type-Options',
            value: 'nosniff',
          },
          {
            key: 'X-Frame-Options',
            value: 'SAMEORIGIN',
          },
          {
            key: 'X-XSS-Protection',
            value: '1; mode=block',
          },
          {
            key: 'Referrer-Policy',
            value: 'strict-origin-when-cross-origin',
          },
          {
            key: 'Permissions-Policy',
            value: 'camera=(), microphone=(), geolocation=()',
          },
        ],
      },
      // Cache PDFs for 7 days
      {
        source: '/api/storage/:path*',
        headers: [
          {
            key: 'Cache-Control',
            value: 'public, max-age=604800, immutable',
          },
        ],
      },
    ];
  },

  // Optimize bundle
  swcMinify: true,

  // Enable strict mode for better error detection
  reactStrictMode: true,

  // Environment variables
  env: {
    // These are accessible in browser
    // Sensitive vars should use NEXT_PUBLIC_ prefix or come from .env
  },

  // Webpack optimization
  webpack: (config, { isServer }) => {
    // Optimize PDF.js worker
    config.resolve.alias = {
      ...config.resolve.alias,
      'pdfjs-dist/legacy/build/pdf.worker': 'pdfjs-dist/build/pdf.worker',
    };

    return config;
  },

  // Enable SWR for API route caching
  onDemandEntries: {
    maxInactiveAge: 60 * 60 * 1000, // 1 hour
    pagesBufferLength: 5,
  },

  // Optimize production builds
  productionBrowserSourceMaps: false, // Disable source maps in production for security

  // API route configuration
  api: {
    bodyParser: {
      sizeLimit: '50mb', // Allow large PDF uploads
    },
    responseLimit: '50mb',
  },
};

export default nextConfig;
