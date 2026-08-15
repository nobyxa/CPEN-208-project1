import { cookies } from 'next/headers';
import pool from '@/lib/db';
import LogoutButton from '@/components/LogoutButton';
import { redirect } from 'next/navigation'; 
import ThemeToggle from '@/components/ThemeToggle';

export default async function DashboardPage() {
  // 1. Get student ID from cookies
  const cookieStore = cookies();
  const sessionStudentId = cookieStore.get('studentId')?.value;

  if (!sessionStudentId) {
    redirect('/login');
  }

  // 2. Query student profile using primary key (id or student_id)
  const studentResult = await pool.query(
    'SELECT * FROM students WHERE student_id = $1',
    [sessionStudentId]
  );
  
  const student = studentResult.rows[0];

  // Redirect if cookie holds an ID that doesn't exist in DB
  if (!student) {
    redirect('/login');
  }

  // 3. Query enrolled courses for the logged-in student
  const coursesResult = await pool.query(
    `SELECT c.course_title, c.course_code 
     FROM courses c
     JOIN enrollments e ON c.course_id = e.course_id
     WHERE e.student_id = $1`,
    [student.id]
  );

  const courses = coursesResult.rows;

  return (
    <div style={{ padding: '2rem', maxWidth: '800px', margin: '0 auto' }}>
      <h1>Student Dashboard</h1>
      <LogoutButton />
      <ThemeToggle/>

      {/* Profile Details */}
      <section style={{ marginBottom: '2rem', padding: '1rem', border: '1.5px solid var(--border-color)' }}>
        <h2>Profile Details</h2>
        <p><strong>Full Name:</strong> {student?.full_name}</p>
        <p><strong>Index Number:</strong> {student?.index_number}</p>
        <p><strong>Email:</strong> {student?.email}</p>
      </section>

      {/* Enrolled Courses */}
      <section style={{ marginBottom: '2rem', padding: '1rem', border: '1.5px solid var(--border-color)' }}>
        <h2>Enrolled Courses</h2>
        {courses.length === 0 ? (
          <p>No enrolled courses found.</p>
        ) : (
          <ul>
            {courses.map((course, index) => (
              <li key={index}>
                <strong>{course.course_code}:</strong> {course.course_title}
              </li>
            ))}
          </ul>
        )}
      </section>

      {/* Fee Status */}
      <section style={{ padding: '1rem', border: '1.5px solid var(--border-color)' }}>
        <h2>Fee Status</h2>
        <p><strong>Outstanding Balance:</strong> ${student?.balance || '0.00'}</p>
      </section>
    </div>
  );
}
