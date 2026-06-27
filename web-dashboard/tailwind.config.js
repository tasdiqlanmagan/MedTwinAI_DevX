/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        medical: {
          blue: "#2563EB",       // Primary medical blue
          blueLight: "#3B82F6",  // Accent blue
          blueDark: "#1D4ED8",   // Dark medical blue
          cyan: "#06B6D4",       // Secondary soft cyan
          cyanBg: "#ECFEFF",     // Soft cyan light background
          success: "#10B981",    // Soft success green
          successBg: "#D1FAE5",  // Success background
          warning: "#F59E0B",    // Orange warning
          warningBg: "#FEF3C7",  // Warning background
          danger: "#EF4444",     // Soft danger red
          dangerBg: "#FEE2E2",   // Danger background
          navy: "#0F172A",       // Dark navy text
          slate: "#475569",      // Secondary gray text
          bgLight: "#F8FAFC",    // Main layout light bg
          border: "#E2E8F0",      // Default border color
        }
      },
      boxShadow: {
        premium: "0 10px 25px -5px rgba(37, 99, 235, 0.04), 0 8px 10px -6px rgba(37, 99, 235, 0.04)",
        active: "0 20px 25px -5px rgba(37, 99, 235, 0.1), 0 8px 10px -6px rgba(37, 99, 235, 0.1)",
      }
    },
  },
  plugins: [],
}
