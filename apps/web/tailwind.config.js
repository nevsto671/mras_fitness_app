/** @type {import('tailwindcss').Config} */
export default {
  content: ['./src/**/*.{html,js,svelte,ts}'],
  theme: {
    extend: {
      colors: {
        base: '#0D0D0D',
        movement: '#E5FF3A',
        recovery: '#3AFFEB',
        accountability: '#AB3AFF',
        strength: '#FF6B3A',
      },
    },
  },
  plugins: [],
}
