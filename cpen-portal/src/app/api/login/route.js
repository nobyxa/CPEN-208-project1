import pool from "@/lib/db";
import { NextResponse } from "next/server";
import { cookies } from 'next/headers';

export async function POST(request) {
  try {
    const { indexNumber } = await request.json();

    // Query the database for a student with this index number
    const result = await pool.query(
      "SELECT * FROM students WHERE index_number = $1",
      [indexNumber],
    );

    // If no matching student is found
    if (result.rows.length === 0) {
      return NextResponse.json(
        { error: "We don't know you. Who are you?" },
        { status: 404 },
      );
    }

    const student = result.rows[0];

    // Get unique identifier regardless of column naming scheme
    const cookieValue =
      student.id ?? student.student_id ?? student.index_number;

    if (!cookieValue) {
      throw new Error(
        "Could not find a valid ID column on the student record.",
      );
    }

    // Set HTTP-only cookie using Next.js 14 cookies API
    const cookieStore = cookies();
    cookieStore.set("studentId", String(cookieValue), {
      httpOnly: true,
      path: "/",
      sameSite: "lax",
    });

    return NextResponse.json({ success: true, student });
  } catch (error) {
    console.error("Login API Error:", error);
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
