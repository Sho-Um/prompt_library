const defaultTheme = require('tailwindcss/defaultTheme')

module.exports = {
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}'
  ],
  theme: {
    extend: {
      colors: {
        'dark-bg': '#0B0B0C',
        'dark-surface': '#121216',
        'dark-surface-2': '#17171C',
        'dark-text': '#F5F5F5',
        'dark-text-muted': '#A9A9A9',
        'dark-border': '#24242A',
        'dark-accent': '#E6E6E6',
        'dark-danger': '#B33A3A',
        'dark-surface-hover': '#1A1A20',
        'dark-accent-hover': '#D0D0D0',
      },
      borderRadius: {
        'xl': '12px',
        '2xl': '16px',
      },
      maxWidth: {
        'content': '1152px',
      },
      fontFamily: {
        sans: ['Inter var', ...defaultTheme.fontFamily.sans],
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
    require('@tailwindcss/container-queries'),
  ]
}
