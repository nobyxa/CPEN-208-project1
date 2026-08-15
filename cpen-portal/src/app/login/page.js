"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import ThemeToggle from "@/components/ThemeToggle";
import Link from 'next/link'

export default function LoginPage() {
  const [indexNumber, setIndexNumber] = useState("");
  const router = useRouter();

  const handleSubmit = async (e) => {
    e.preventDefault();

    // 1. Send the index number to our login API route
    const response = await fetch("/api/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ indexNumber }),
    });

    const data = await response.json();

    if (data.success) {
      alert(`Welcome back, ${data.student.full_name}! `);
      // 2. Redirect the student to their dashboard
      router.push("/dashboard");
    } else {
      alert("Error: " + data.error);
    }
  };

  return (
    <div style={{ padding: "2rem", maxWidth: "400px", margin: "0 auto" }}>
      <h1>Student Login</h1>
      <form onSubmit={handleSubmit}>
        <div style={{ marginBottom: "1rem" }}>
          <label>Index Number:</label>
          <input
            type="text"
            value={indexNumber}
            onChange={(e) => setIndexNumber(e.target.value)}
            required
            style={{
              width: "100%",
              padding: "0.5rem",
              backgroundColor: "var(--bg-secondary)",
              borderRadius: "0.375rem",
              border: "1px solid var(--border-color)",
            }}
          />
        </div>
        <button
          type="submit"
          style={{
            padding: "0.5rem 1rem",
            cursor: "pointer",
            backgroundColor: "var(--color-4)",
            borderRadius: "0.375rem",
            border: "1px solid var(--border-color)",
          }}
        >
          Log In
        </button>
        <ThemeToggle />
        <p
          style={{
            marginTop: "1.5rem",
            textAlign: "center",
            fontSize: "0.9rem",
          }}
        >
          Don't have an account?{" "}
          <Link
            href="/register"
            style={{
              color: "var(--text-primary)",
              textDecoration: "underline",
            }}
          >
            Register here
          </Link>
        </p>
      </form>
    </div>
  );
}
