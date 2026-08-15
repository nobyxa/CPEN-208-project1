import Link from "next/link";
import ThemeToggle from "@/components/ThemeToggle";

export default function HomePage() {
  const buttonStyle = {
    display: "inline-flex",
    alignItems: "center",
    justifyContent: "center",
    height: "var(--btn-height)",
    padding: "0 1.25rem",
    borderRadius: "0.375rem",
    border: "1px solid var(--border-color)",
    textDecoration: "none",
    fontWeight: "600",
    fontSize: "0.9rem",
    boxSizing: "border-box",
    cursor: "pointer",
  };

  return (
    <main
      style={{
        height: "100dvh",
        boxSizing: "border-box",
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
        textAlign: "center",
        padding: "2rem",
      }}
    >
      <div
        style={{
          padding: "2rem",
          maxWidth: "500px",
          width: "100%",
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          border: "1.5px solid var(--border-color)",
          borderRadius: "0.5rem",
          boxSizing: "border-box",
        }}
      >
        <h1 style={{ fontSize: "2.5rem", marginBottom: "1rem" }}>
          Welcome to CPEN Portal
        </h1>
        <p style={{ marginBottom: "2rem", opacity: 0.9 }}>
          Manage your academic schedule, view course enrollments, and check fee
          balances all in one place.
        </p>

        {/* Added justifyContent: "center" to center the row inside the container */}
        <div
          style={{
            display: "flex",
            gap: "1rem",
            alignItems: "center",
            justifyContent: "center",
            flexWrap: "wrap",
          }}
        >
          <Link
            href="/login"
            style={{
              ...buttonStyle,
              backgroundColor: "var(--text-primary)",
              color: "var(--bg-primary)",
            }}
          >
            Sign In
          </Link>

          <Link
            href="/register"
            style={{
              ...buttonStyle,
              backgroundColor: "var(--color-4)",
              color: "var(--text-primary)",
            }}
          >
            Register
          </Link>

          <ThemeToggle />
        </div>
      </div>
    </main>
  );
}