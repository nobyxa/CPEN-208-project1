"use client";

import { useTheme } from "next-themes";
import { useEffect, useState } from "react";

export default function ThemeToggle() {
  const { theme, setTheme, resolvedTheme } = useTheme();
  const [mounted, setMounted] = useState(false);

  // Prevent hydration mismatch by waiting until client mount
  useEffect(() => {
    setMounted(true);
  }, []);

  if (!mounted) {
    return (
      <button
        style={{
          display: "inline-flex",
          alignItems: "center",
          justifyContent: "center",
          padding: "0.5rem 1rem",
          borderRadius: "0.375rem",
          border: "1px solid var(--border-color)",
          backgroundColor: "transparent",
          color: "var(--text-primary)",
          cursor: "pointer",
          height: "var(--btn-height)",
        }}
      >
        ...
      </button>
    );
  }

  const isDark = resolvedTheme === "dark";

  return (
    <button
      onClick={() => setTheme(isDark ? "light" : "dark")}
      style={{
        display: "inline-flex",
        alignItems: "center",
        justifyContent: "center",
        padding: "0.5rem 1rem",
        borderRadius: "0.375rem",
        border: "1px solid var(--border-color)",
        backgroundColor: isDark ? "#cbaf88" : "#3a316b",
        color: isDark ? "#211a44" : "#f9ead6",
        cursor: "pointer",
        margin: "0.25rem 0 0.25rem 0.25rem",
        height: "var(--btn-height)",
      }}
    >
      {isDark ? "Light Mode" : "Dark Mode"}
    </button>
  );
}

/* return (
    <button 
      onClick={handleLogout}
      style={{
        padding: '0.5rem 1rem',
        backgroundColor: '#dc3545',
        color: 'white',
        border: 'none',
        borderRadius: '4px',
        cursor: 'pointer',
      }}
    >
      Log Out 
    </button>
  ); */
