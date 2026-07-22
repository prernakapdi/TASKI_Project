/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        // Unique Oceanic Palette
        brand: {
          50: '#f0f9ff',
          100: '#e0f2fe',
          200: '#bae6fd',
          300: '#7dd3fc',
          400: '#38bdf8',
          500: '#0ea5e9',
          600: '#0284c7',
          700: '#0369a1',
          800: '#075985',
          900: '#0c4a6e',
        },
        accent: {
          primary: '#2563eb',   // Cobalt Blue
          secondary: '#3b82f6', // Azure Blue
          glow: '#60a5fa',
        },
        priority: {
          high: '#1d4ed8',      // Deep Blue
          medium: '#3b82f6',    // Mid Blue
          low: '#93c5fd',       // Light Blue
        },
        status: {
          completed: '#0ea5e9',
          pending: '#94a3b8',
          overdue: '#ef4444',
        },
      },
      boxShadow: {
        'premium': '0 4px 25px -4px rgba(37, 99, 235, 0.1), 0 2px 12px -4px rgba(37, 99, 235, 0.08)',
        'premium-hover': '0 12px 35px -5px rgba(37, 99, 235, 0.15), 0 6px 18px -5px rgba(37, 99, 235, 0.12)',
        'glass': '0 8px 32px 0 rgba(31, 38, 135, 0.07)',
      },
      keyframes: {
        'shimmer': {
          '0%': { backgroundPosition: '-200% 0' },
          '100%': { backgroundPosition: '200% 0' },
        },
        'float': {
          '0%, 100%': { transform: 'translateY(0)' },
          '50%': { transform: 'translateY(-10px)' },
        },
        'fade-in-up': {
          '0%': { opacity: '0', transform: 'translateY(10px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        }
      },
      animation: {
        'shimmer': 'shimmer 3s infinite linear',
        'float': 'float 5s ease-in-out infinite',
        'fade-in-up': 'fade-in-up 0.5s ease-out forwards',
      },
      borderRadius: {
        'professional': '0.625rem', // Slightly more rounded for a modern look
      }
    },
  },
  plugins: [],
}
