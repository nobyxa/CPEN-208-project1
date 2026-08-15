"use client";
import { useState } from "react";
import ThemeToggle from "@/components/ThemeToggle";
import Link from "next/link";

export default function RegisterPage() {
  // holds data
  const [formData, setFormData] = useState({
    indexNumber: "",
    fullName: "",
    email: "",
  });

  //spreads data and updates formdata
  const handleChange = (e) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  //
  const handleSubmit = async (e) => {
    e.preventDefault();

    const response = await fetch("/api/register", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(formData),
    });

    const data = await response.json();

    if (data.success) {
      alert("Registration Successful!");
    } else {
      alert("There was an error. Error: " + data.error);
    }
  };

  return (
    <div style={{ padding: "2rem", maxWidth: "400px", margin: "0 auto" }}>
      <h1>Student Registration</h1>

      <section
        style={{
          padding: "1rem 1rem",
          border: "1.5px solid var(--border-color)",
          borderRadius: "0.375rem",
        }}
      >
        <form onSubmit={handleSubmit}>
          <div style={{ marginBottom: "1rem" }}>
            <label>Index Number:</label>
            <input
              type="text"
              name="indexNumber"
              value={formData.indexNumber}
              onChange={handleChange}
              required
              style={{
                width: "95%",
                padding: "0.5rem",
                backgroundColor: "var(--bg-secondary)",
                borderRadius: "0.375rem",
                border: "1px solid var(--border-color)",
              }}
            />
          </div>

          <div style={{ marginBottom: "1rem" }}>
            <label>Full Name:</label>
            <input
              type="text"
              name="fullName"
              value={formData.fullName}
              onChange={handleChange}
              required
              style={{
                width: "95%",
                padding: "0.5rem",
                backgroundColor: "var(--bg-secondary)",
                borderRadius: "0.375rem",
                border: "1px solid var(--border-color)",
              }}
            />
          </div>

          <div style={{ marginBottom: "1rem" }}>
            <label>Email Address:</label>
            <input
              type="email"
              name="email"
              value={formData.email}
              onChange={handleChange}
              required
              style={{
                width: "95%",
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
            Register Student
          </button>
          <ThemeToggle />
          <p
            style={{
              marginTop: "1.5rem",
              textAlign: "center",
              fontSize: "0.9rem",
            }}
          >
            Already have an account?{" "}
            <Link
              href="/login"
              style={{
                color: "var(--text-primary)",
                textDecoration: "underline",
              }}
            >
              Log in here
            </Link>
          </p>
        </form>
      </section>
    </div>
  );
}
