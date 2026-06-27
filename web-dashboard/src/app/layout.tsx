// Loyiha DevX jamoasi tomonidan tuzildi!!!
import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'MedTwin AI Web Dashboard',
  description: 'Clinical decision support & audit portal for MedTwin AI healthcare platform.',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="antialiased">
        {children}
      </body>
    </html>
  );
}
