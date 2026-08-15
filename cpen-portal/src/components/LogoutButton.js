'use client'; 

import { useRouter } from 'next/navigation';

export default function LogoutButton() {
  const router = useRouter();

  const handleLogout = async () => {
    // 1. Call our logout API endpoint
    const response = await fetch('/api/logout', { method: 'POST' });

    if (response.ok) {
      // 2. Redirect back to login page
      router.push('/');
    }
  };

  return (
    <button 
      onClick={handleLogout}
      style={{
        padding: '0.5rem 1rem',
        backgroundColor: 'var(--color-4)',
        // color: 'white',
        border: 'none',
        borderRadius: '4px',
        cursor: 'pointer',
        margin: '0.25rem 0.25rem 0.25rem 0',
        height: "var(--btn-height)",
      }}
    >
      Log Out 
    </button>
  );
}